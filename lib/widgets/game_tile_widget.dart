import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../models/models.dart';

/// Widget for displaying a single game tile.
class GameTileWidget extends StatelessWidget {
  final Tile tile;
  final double size;
  final VoidCallback? onTap;
  final bool showHint;

  const GameTileWidget({
    super.key,
    required this.tile,
    required this.size,
    this.onTap,
    this.showHint = false,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child:
          AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                width: size,
                height: size,
                margin: const EdgeInsets.all(2),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      tile.color.lightColor,
                      tile.color.color,
                      tile.color.darkColor,
                    ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(size * 0.2),
                  border: tile.isSelected
                      ? Border.all(color: Colors.white, width: 3)
                      : null,
                  boxShadow: [
                    BoxShadow(
                      color: tile.color.color.withOpacity(0.5),
                      blurRadius: tile.isSelected ? 12 : 4,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: Center(
                  child: Container(
                    width: size * 0.6,
                    height: size * 0.6,
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.3),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      _getIcon(),
                      color: Colors.white.withOpacity(0.8),
                      size: size * 0.4,
                    ),
                  ),
                ),
              )
              .animate(target: tile.isSelected ? 1 : 0)
              .scale(
                begin: const Offset(1, 1),
                end: const Offset(1.1, 1.1),
                duration: const Duration(milliseconds: 150),
              )
              .animate(
                target: showHint ? 1 : 0,
                onComplete: (controller) {
                  if (showHint) controller.repeat(reverse: true);
                },
              )
              .shimmer(
                duration: const Duration(milliseconds: 600),
                color: Colors.white.withOpacity(0.5),
              ),
    );
  }

  IconData _getIcon() {
    switch (tile.color) {
      case TileColor.red:
        return Icons.favorite;
      case TileColor.blue:
        return Icons.water_drop;
      case TileColor.green:
        return Icons.eco;
      case TileColor.yellow:
        return Icons.star;
      case TileColor.purple:
        return Icons.diamond;
      case TileColor.orange:
        return Icons.local_fire_department;
      case TileColor.pink:
        return Icons.cake;
      case TileColor.cyan:
        return Icons.bolt;
    }
  }
}

/// Animated tile that falls into place.
class AnimatedTileEntry extends StatelessWidget {
  final Widget child;
  final int row;
  final int col;

  const AnimatedTileEntry({
    super.key,
    required this.child,
    required this.row,
    required this.col,
  });

  @override
  Widget build(BuildContext context) {
    return child
        .animate()
        .fadeIn(
          duration: const Duration(milliseconds: 300),
          delay: Duration(milliseconds: (row * 50) + (col * 20)),
        )
        .slideY(
          begin: -1,
          end: 0,
          duration: const Duration(milliseconds: 400),
          delay: Duration(milliseconds: (row * 50) + (col * 20)),
          curve: Curves.bounceOut,
        );
  }
}

/// Tile removal animation.
class TileRemovalAnimation extends StatelessWidget {
  final Widget child;

  const TileRemovalAnimation({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return child
        .animate()
        .scale(
          begin: const Offset(1, 1),
          end: const Offset(0, 0),
          duration: const Duration(milliseconds: 200),
        )
        .fadeOut(duration: const Duration(milliseconds: 200));
  }
}
