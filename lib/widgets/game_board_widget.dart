import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/models.dart';
import '../services/services.dart';
import 'game_tile_widget.dart';

/// Widget for displaying the game board.
class GameBoardWidget extends StatelessWidget {
  final double? maxSize;
  final Set<String>? hintTileIds;

  const GameBoardWidget({super.key, this.maxSize, this.hintTileIds});

  @override
  Widget build(BuildContext context) {
    return Consumer<GameEngine>(
      builder: (context, engine, child) {
        final board = engine.board;
        final screenSize = MediaQuery.of(context).size;
        final availableSize = maxSize ?? (screenSize.width - 32);
        final tileSize = (availableSize - 16) / board.cols;

        return Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: Colors.black.withOpacity(0.2),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: Colors.white.withOpacity(0.1), width: 2),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: List.generate(board.rows, (row) {
              return Row(
                mainAxisSize: MainAxisSize.min,
                children: List.generate(board.cols, (col) {
                  final tile = board.getTile(row, col);
                  if (tile == null) {
                    return SizedBox(width: tileSize, height: tileSize);
                  }

                  final isHint = hintTileIds?.contains(tile.id) ?? false;

                  return AnimatedTileEntry(
                    row: row,
                    col: col,
                    child: GameTileWidget(
                      tile: tile,
                      size: tileSize - 4,
                      showHint: isHint,
                      onTap: engine.isPlaying
                          ? () => engine.selectTile(tile)
                          : null,
                    ),
                  );
                }),
              );
            }),
          ),
        );
      },
    );
  }
}

/// Compact game board for previews.
class MiniGameBoard extends StatelessWidget {
  final GameBoard board;
  final double size;

  const MiniGameBoard({super.key, required this.board, this.size = 100});

  @override
  Widget build(BuildContext context) {
    final tileSize = size / board.cols;

    return SizedBox(
      width: size,
      height: size,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: List.generate(board.rows, (row) {
          return Row(
            mainAxisSize: MainAxisSize.min,
            children: List.generate(board.cols, (col) {
              final tile = board.getTile(row, col);
              if (tile == null) {
                return SizedBox(width: tileSize, height: tileSize);
              }

              return Container(
                width: tileSize - 1,
                height: tileSize - 1,
                margin: const EdgeInsets.all(0.5),
                decoration: BoxDecoration(
                  color: tile.color.color,
                  borderRadius: BorderRadius.circular(2),
                ),
              );
            }),
          );
        }),
      ),
    );
  }
}
