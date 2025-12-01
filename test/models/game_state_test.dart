import 'package:flutter_test/flutter_test.dart';
import 'package:color_clash_puzzle/models/game_state.dart';
import 'package:color_clash_puzzle/models/game_board.dart';
import 'package:color_clash_puzzle/models/player.dart';

void main() {
  group('Difficulty', () {
    test('should have 3 difficulty levels', () {
      expect(Difficulty.values.length, 3);
    });

    test('timeLimit should return correct values', () {
      expect(Difficulty.easy.timeLimit, 300);
      expect(Difficulty.medium.timeLimit, 180);
      expect(Difficulty.hard.timeLimit, 120);
    });

    test('scoreMultiplier should increase with difficulty', () {
      expect(Difficulty.easy.scoreMultiplier, 1.0);
      expect(Difficulty.medium.scoreMultiplier, 1.5);
      expect(Difficulty.hard.scoreMultiplier, 2.0);
    });

    test('aiThinkTime should decrease with difficulty', () {
      expect(
        Difficulty.easy.aiThinkTime,
        greaterThan(Difficulty.medium.aiThinkTime),
      );
      expect(
        Difficulty.medium.aiThinkTime,
        greaterThan(Difficulty.hard.aiThinkTime),
      );
    });

    test('displayName should return readable name', () {
      expect(Difficulty.easy.displayName, 'Easy');
      expect(Difficulty.medium.displayName, 'Medium');
      expect(Difficulty.hard.displayName, 'Hard');
    });
  });

  group('GameState', () {
    test('singlePlayer factory should create correct state', () {
      final state = GameState.singlePlayer(difficulty: Difficulty.easy);

      expect(state.mode, GameMode.singlePlayer);
      expect(state.difficulty, Difficulty.easy);
      expect(state.remainingTime, 300);
      expect(state.player, isNotNull);
      expect(state.opponent, isNull);
      expect(state.status, GameStatus.idle);
    });

    test('vsComputer factory should create correct state', () {
      final state = GameState.vsComputer(difficulty: Difficulty.medium);

      expect(state.mode, GameMode.vsComputer);
      expect(state.difficulty, Difficulty.medium);
      expect(state.remainingTime, 180);
      expect(state.player, isNotNull);
      expect(state.opponent, isNotNull);
      expect(state.opponent!.name, 'AI');
      expect(state.isPlayerTurn, true);
    });

    test('isPlaying should return true only when playing', () {
      final playing = GameState.singlePlayer(
        difficulty: Difficulty.easy,
      ).copyWith(status: GameStatus.playing);
      final paused = GameState.singlePlayer(
        difficulty: Difficulty.easy,
      ).copyWith(status: GameStatus.paused);
      final idle = GameState.singlePlayer(difficulty: Difficulty.easy);

      expect(playing.isPlaying, true);
      expect(paused.isPlaying, false);
      expect(idle.isPlaying, false);
    });

    test('isGameOver should return true for gameOver and victory', () {
      final gameOver = GameState.singlePlayer(
        difficulty: Difficulty.easy,
      ).copyWith(status: GameStatus.gameOver);
      final victory = GameState.singlePlayer(
        difficulty: Difficulty.easy,
      ).copyWith(status: GameStatus.victory);
      final playing = GameState.singlePlayer(
        difficulty: Difficulty.easy,
      ).copyWith(status: GameStatus.playing);

      expect(gameOver.isGameOver, true);
      expect(victory.isGameOver, true);
      expect(playing.isGameOver, false);
    });

    test('isVsComputer should return true only for vsComputer mode', () {
      final vs = GameState.vsComputer(difficulty: Difficulty.easy);
      final single = GameState.singlePlayer(difficulty: Difficulty.easy);

      expect(vs.isVsComputer, true);
      expect(single.isVsComputer, false);
    });

    test('winner should return correct winner in vs mode', () {
      final playerWins = GameState.vsComputer(difficulty: Difficulty.easy)
          .copyWith(
            status: GameStatus.victory,
            player: const Player(name: 'Player', score: 100),
            opponent: const Player(name: 'AI', score: 50),
          );

      expect(playerWins.winner?.name, 'Player');

      final aiWins = GameState.vsComputer(difficulty: Difficulty.easy).copyWith(
        status: GameStatus.gameOver,
        player: const Player(name: 'Player', score: 50),
        opponent: const Player(name: 'AI', score: 100),
      );

      expect(aiWins.winner?.name, 'AI');
    });

    test('playerWon should return correct value', () {
      final singlePlayerVictory = GameState.singlePlayer(
        difficulty: Difficulty.easy,
      ).copyWith(status: GameStatus.victory);
      expect(singlePlayerVictory.playerWon, true);

      final singlePlayerLoss = GameState.singlePlayer(
        difficulty: Difficulty.easy,
      ).copyWith(status: GameStatus.gameOver);
      expect(singlePlayerLoss.playerWon, false);

      final vsPlayerWins = GameState.vsComputer(difficulty: Difficulty.easy)
          .copyWith(
            status: GameStatus.victory,
            player: const Player(name: 'Player', score: 100),
            opponent: const Player(name: 'AI', score: 50),
          );
      expect(vsPlayerWins.playerWon, true);
    });

    test('copyWith should create new state with updated values', () {
      final original = GameState.singlePlayer(difficulty: Difficulty.easy);
      final copied = original.copyWith(
        status: GameStatus.playing,
        remainingTime: 200,
        currentCombo: 3,
      );

      expect(copied.status, GameStatus.playing);
      expect(copied.remainingTime, 200);
      expect(copied.currentCombo, 3);
      expect(copied.difficulty, Difficulty.easy);
    });
  });
}
