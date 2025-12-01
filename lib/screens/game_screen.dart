import 'package:confetti/confetti.dart';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:provider/provider.dart';
import '../models/models.dart';
import '../services/services.dart';
import '../theme/app_theme.dart';
import '../widgets/widgets.dart';

/// The main game screen.
class GameScreen extends StatefulWidget {
  final GameMode mode;
  final Difficulty difficulty;

  const GameScreen({super.key, required this.mode, required this.difficulty});

  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen> {
  late ConfettiController _confettiController;

  @override
  void initState() {
    super.initState();
    _confettiController = ConfettiController(
      duration: const Duration(seconds: 3),
    );

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _startGame();
    });
  }

  void _startGame() {
    final engine = context.read<GameEngine>();
    if (widget.mode == GameMode.singlePlayer) {
      engine.startSinglePlayer(widget.difficulty);
    } else {
      engine.startVsComputer(widget.difficulty);
    }
  }

  @override
  void dispose() {
    _confettiController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<GameEngine>(
      builder: (context, engine, child) {
        // Check for game end
        if (engine.state.status == GameStatus.victory) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (_confettiController.state != ConfettiControllerState.playing) {
              _confettiController.play();
            }
          });
        }

        return Scaffold(
          body: Container(
            decoration: const BoxDecoration(
              gradient: AppColors.gameBackgroundGradient,
            ),
            child: SafeArea(
              child: Stack(
                children: [
                  Column(
                    children: [
                      // Header
                      _buildHeader(engine),

                      // VS score bar (for vs computer mode)
                      if (engine.state.isVsComputer)
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          child: VsScoreBar(
                            playerScore: engine.state.player.score,
                            opponentScore: engine.state.opponent?.score ?? 0,
                          ),
                        ),

                      const SizedBox(height: 8),

                      // Combo indicator
                      ComboIndicator(combo: engine.state.currentCombo),

                      const Spacer(),

                      // Game board
                      GameBoardWidget(
                        maxSize: MediaQuery.of(context).size.width - 32,
                      ),

                      const Spacer(),

                      // Power-ups
                      _buildPowerUps(engine),

                      const SizedBox(height: 16),
                    ],
                  ),

                  // Confetti
                  Align(
                    alignment: Alignment.topCenter,
                    child: ConfettiWidget(
                      confettiController: _confettiController,
                      blastDirectionality: BlastDirectionality.explosive,
                      maxBlastForce: 50,
                      minBlastForce: 20,
                      emissionFrequency: 0.05,
                      numberOfParticles: 20,
                      gravity: 0.2,
                      colors: const [
                        Colors.red,
                        Colors.blue,
                        Colors.green,
                        Colors.yellow,
                        Colors.purple,
                        Colors.orange,
                      ],
                    ),
                  ),

                  // Game over overlay
                  if (engine.state.isGameOver) _buildGameOverOverlay(engine),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildHeader(GameEngine engine) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          // Pause button
          AnimatedIconButton(
            icon: Icons.pause,
            onPressed: () => _showPauseDialog(engine),
          ),

          // Timer
          TimerDisplay(
            seconds: engine.state.remainingTime,
            isPaused: engine.state.status == GameStatus.paused,
          ),

          // Score
          ScoreDisplay(score: engine.state.player.score),
        ],
      ),
    );
  }

  Widget _buildPowerUps(GameEngine engine) {
    final iapService = context.watch<IAPService>();

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          PowerUpButton(
            type: PowerUpType.hint,
            count: iapService.hintCount,
            onPressed: () {
              if (iapService.usePowerUp(ProductIds.hint)) {
                engine.usePowerUp(PowerUpType.hint);
              }
            },
          ),
          PowerUpButton(
            type: PowerUpType.shuffle,
            count: iapService.shuffleCount,
            onPressed: () {
              if (iapService.usePowerUp(ProductIds.shuffle)) {
                engine.usePowerUp(PowerUpType.shuffle);
              }
            },
          ),
          PowerUpButton(
            type: PowerUpType.extraTime,
            count: iapService.extraTimeCount,
            onPressed: () {
              if (iapService.usePowerUp(ProductIds.extraTime)) {
                engine.usePowerUp(PowerUpType.extraTime);
              }
            },
          ),
          PowerUpButton(
            type: PowerUpType.freezeTime,
            count: iapService.freezeTimeCount,
            onPressed: () {
              if (iapService.usePowerUp(ProductIds.freezeTime)) {
                engine.usePowerUp(PowerUpType.freezeTime);
              }
            },
          ),
          PowerUpButton(
            type: PowerUpType.colorBomb,
            count: iapService.colorBombCount,
            onPressed: () {
              if (iapService.usePowerUp(ProductIds.colorBomb)) {
                engine.usePowerUp(PowerUpType.colorBomb);
              }
            },
          ),
        ],
      ),
    );
  }

  void _showPauseDialog(GameEngine engine) {
    engine.pauseGame();

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        backgroundColor: AppColors.surfaceDark,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text(
          'Game Paused',
          textAlign: TextAlign.center,
          style: TextStyle(color: Colors.white),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            GradientButton(
              text: 'Resume',
              icon: Icons.play_arrow,
              width: double.infinity,
              gradient: AppColors.primaryGradient,
              onPressed: () {
                Navigator.pop(context);
                engine.resumeGame();
              },
            ),
            const SizedBox(height: 12),
            GradientButton(
              text: 'Quit',
              icon: Icons.exit_to_app,
              width: double.infinity,
              gradient: AppColors.secondaryGradient,
              onPressed: () {
                Navigator.pop(context);
                engine.quitGame();
                Navigator.pop(context);
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildGameOverOverlay(GameEngine engine) {
    final isVictory = engine.state.status == GameStatus.victory;
    final storage = context.read<StorageService>();

    // Save stats
    WidgetsBinding.instance.addPostFrameCallback((_) {
      storage.updateHighScore(engine.state.player.score);
      storage.incrementTotalGames();
      if (isVictory) {
        storage.incrementGamesWon();
      }
    });

    return Container(
      color: Colors.black.withOpacity(0.8),
      child: Center(
        child:
            Container(
              margin: const EdgeInsets.all(32),
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                gradient: isVictory
                    ? AppColors.goldGradient
                    : AppColors.silverGradient,
                borderRadius: BorderRadius.circular(24),
                boxShadow: [
                  BoxShadow(
                    color: (isVictory ? Colors.orange : Colors.grey)
                        .withOpacity(0.5),
                    blurRadius: 30,
                    spreadRadius: 5,
                  ),
                ],
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    isVictory
                        ? Icons.emoji_events
                        : Icons.sentiment_dissatisfied,
                    size: 64,
                    color: Colors.white,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    isVictory ? 'VICTORY!' : 'GAME OVER',
                    style: const TextStyle(
                      fontSize: 32,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Score: ${engine.state.player.score}',
                    style: const TextStyle(fontSize: 24, color: Colors.white),
                  ),
                  if (engine.state.isVsComputer) ...[
                    const SizedBox(height: 8),
                    Text(
                      'AI Score: ${engine.state.opponent?.score ?? 0}',
                      style: TextStyle(
                        fontSize: 18,
                        color: Colors.white.withOpacity(0.8),
                      ),
                    ),
                  ],
                  const SizedBox(height: 24),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      GradientButton(
                        text: 'Play Again',
                        icon: Icons.refresh,
                        gradient: AppColors.primaryGradient,
                        onPressed: () {
                          _startGame();
                        },
                      ),
                      const SizedBox(width: 16),
                      AnimatedIconButton(
                        icon: Icons.home,
                        size: 56,
                        backgroundColor: Colors.white.withOpacity(0.3),
                        onPressed: () {
                          engine.quitGame();
                          Navigator.pop(context);
                        },
                      ),
                    ],
                  ),
                ],
              ),
            ).animate().scale(
              begin: const Offset(0.5, 0.5),
              end: const Offset(1, 1),
              duration: const Duration(milliseconds: 400),
              curve: Curves.elasticOut,
            ),
      ),
    );
  }
}
