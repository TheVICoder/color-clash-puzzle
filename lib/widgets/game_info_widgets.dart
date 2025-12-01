import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../models/models.dart';
import '../theme/app_theme.dart';

/// Widget for displaying the current score.
class ScoreDisplay extends StatelessWidget {
  final int score;
  final String label;
  final bool animate;

  const ScoreDisplay({
    super.key,
    required this.score,
    this.label = 'SCORE',
    this.animate = true,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.black.withOpacity(0.3),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.primary.withOpacity(0.5), width: 2),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            label,
            style: TextStyle(
              color: Colors.white.withOpacity(0.7),
              fontSize: 10,
              fontWeight: FontWeight.bold,
              letterSpacing: 2,
            ),
          ),
          const SizedBox(height: 2),
          animate
              ? TweenAnimationBuilder<int>(
                  tween: IntTween(begin: 0, end: score),
                  duration: const Duration(milliseconds: 500),
                  builder: (context, value, child) {
                    return Text(
                      value.toString(),
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                      ),
                    );
                  },
                )
              : Text(
                  score.toString(),
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                  ),
                ),
        ],
      ),
    );
  }
}

/// Widget for displaying the remaining time.
class TimerDisplay extends StatelessWidget {
  final int seconds;
  final bool isPaused;
  final bool isFrozen;

  const TimerDisplay({
    super.key,
    required this.seconds,
    this.isPaused = false,
    this.isFrozen = false,
  });

  @override
  Widget build(BuildContext context) {
    final minutes = seconds ~/ 60;
    final remainingSeconds = seconds % 60;
    final isLowTime = seconds <= 30;

    return Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          decoration: BoxDecoration(
            color: isLowTime
                ? AppColors.error.withOpacity(0.3)
                : (isFrozen
                      ? AppColors.accent.withOpacity(0.3)
                      : Colors.black.withOpacity(0.3)),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: isLowTime
                  ? AppColors.error
                  : (isFrozen
                        ? AppColors.accent
                        : Colors.white.withOpacity(0.3)),
              width: 2,
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                isFrozen ? Icons.ac_unit : Icons.timer,
                color: isLowTime ? AppColors.error : Colors.white,
                size: 20,
              ),
              const SizedBox(width: 8),
              Text(
                '${minutes.toString().padLeft(2, '0')}:${remainingSeconds.toString().padLeft(2, '0')}',
                style: TextStyle(
                  color: isLowTime ? AppColors.error : Colors.white,
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  fontFamily: 'monospace',
                ),
              ),
            ],
          ),
        )
        .animate(
          target: isLowTime && !isPaused ? 1 : 0,
          onComplete: (controller) {
            if (isLowTime && !isPaused) controller.repeat(reverse: true);
          },
        )
        .scale(
          begin: const Offset(1, 1),
          end: const Offset(1.05, 1.05),
          duration: const Duration(milliseconds: 500),
        );
  }
}

/// Widget for displaying the current combo.
class ComboIndicator extends StatelessWidget {
  final int combo;

  const ComboIndicator({super.key, required this.combo});

  @override
  Widget build(BuildContext context) {
    if (combo <= 1) return const SizedBox.shrink();

    return Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          decoration: BoxDecoration(
            gradient: AppColors.goldGradient,
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(
                color: Colors.orange.withOpacity(0.5),
                blurRadius: 12,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.whatshot, color: Colors.white, size: 20),
              const SizedBox(width: 4),
              Text(
                'x$combo COMBO!',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        )
        .animate()
        .scale(
          begin: const Offset(0.5, 0.5),
          end: const Offset(1, 1),
          duration: const Duration(milliseconds: 300),
          curve: Curves.elasticOut,
        )
        .fadeIn(duration: const Duration(milliseconds: 200));
  }
}

/// Widget for displaying a power-up button.
class PowerUpButton extends StatelessWidget {
  final PowerUpType type;
  final int count;
  final VoidCallback? onPressed;
  final bool isDisabled;

  const PowerUpButton({
    super.key,
    required this.type,
    required this.count,
    this.onPressed,
    this.isDisabled = false,
  });

  @override
  Widget build(BuildContext context) {
    final isAvailable = count > 0 && !isDisabled;

    return GestureDetector(
      onTap: isAvailable ? onPressed : null,
      child: Container(
        width: 56,
        height: 70,
        decoration: BoxDecoration(
          color: isAvailable
              ? AppColors.primary.withOpacity(0.8)
              : Colors.grey.withOpacity(0.5),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isAvailable
                ? AppColors.primaryLight
                : Colors.grey.withOpacity(0.3),
            width: 2,
          ),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              _getIcon(),
              color: isAvailable ? Colors.white : Colors.grey,
              size: 24,
            ),
            const SizedBox(height: 4),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
              decoration: BoxDecoration(
                color: isAvailable ? AppColors.secondary : Colors.grey,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                count.toString(),
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  IconData _getIcon() {
    switch (type) {
      case PowerUpType.extraTime:
        return Icons.timer_outlined;
      case PowerUpType.shuffle:
        return Icons.shuffle;
      case PowerUpType.hint:
        return Icons.lightbulb_outline;
      case PowerUpType.colorBomb:
        return Icons.flash_on;
      case PowerUpType.freezeTime:
        return Icons.ac_unit;
    }
  }
}

/// Widget for displaying VS mode scores.
class VsScoreBar extends StatelessWidget {
  final int playerScore;
  final int opponentScore;
  final String playerName;
  final String opponentName;

  const VsScoreBar({
    super.key,
    required this.playerScore,
    required this.opponentScore,
    this.playerName = 'You',
    this.opponentName = 'AI',
  });

  @override
  Widget build(BuildContext context) {
    final total = playerScore + opponentScore;
    final playerPercent = total > 0 ? playerScore / total : 0.5;

    return Container(
      height: 40,
      padding: const EdgeInsets.symmetric(horizontal: 8),
      child: Row(
        children: [
          // Player side
          Expanded(
            flex: (playerPercent * 100).round().clamp(10, 90),
            child: Container(
              decoration: BoxDecoration(
                gradient: AppColors.primaryGradient,
                borderRadius: const BorderRadius.horizontal(
                  left: Radius.circular(20),
                ),
              ),
              alignment: Alignment.centerLeft,
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: Text(
                '$playerName: $playerScore',
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 12,
                ),
              ),
            ),
          ),
          // Divider
          Container(width: 4, color: Colors.white),
          // Opponent side
          Expanded(
            flex: ((1 - playerPercent) * 100).round().clamp(10, 90),
            child: Container(
              decoration: BoxDecoration(
                gradient: AppColors.secondaryGradient,
                borderRadius: const BorderRadius.horizontal(
                  right: Radius.circular(20),
                ),
              ),
              alignment: Alignment.centerRight,
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: Text(
                '$opponentName: $opponentScore',
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 12,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
