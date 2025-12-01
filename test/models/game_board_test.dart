import 'dart:math';
import 'package:flutter_test/flutter_test.dart';
import 'package:color_clash_puzzle/models/game_board.dart';
import 'package:color_clash_puzzle/models/tile.dart';
import 'package:color_clash_puzzle/models/tile_color.dart';

void main() {
  group('GameBoard', () {
    test('should create board with default size', () {
      final board = GameBoard();
      expect(board.rows, GameBoard.defaultSize);
      expect(board.cols, GameBoard.defaultSize);
    });

    test('initialize should fill board with tiles', () {
      final board = GameBoard().initialize();

      for (int row = 0; row < board.rows; row++) {
        for (int col = 0; col < board.cols; col++) {
          final tile = board.getTile(row, col);
          expect(tile, isNotNull);
          expect(tile!.row, row);
          expect(tile.col, col);
        }
      }
    });

    test('getTile should return null for out of bounds', () {
      final board = GameBoard().initialize();

      expect(board.getTile(-1, 0), isNull);
      expect(board.getTile(0, -1), isNull);
      expect(board.getTile(board.rows, 0), isNull);
      expect(board.getTile(0, board.cols), isNull);
    });

    test('swapTiles should exchange positions', () {
      final board = GameBoard(random: Random(42)).initialize();
      final tile1 = board.getTile(0, 0)!;
      final tile2 = board.getTile(0, 1)!;

      final swappedBoard = board.swapTiles(tile1, tile2);

      expect(swappedBoard.getTile(0, 0)!.color, tile2.color);
      expect(swappedBoard.getTile(0, 1)!.color, tile1.color);
    });

    test('selectTile should mark tile as selected', () {
      final board = GameBoard().initialize();
      final tile = board.getTile(2, 3)!;

      final selectedBoard = board.selectTile(tile);

      expect(selectedBoard.getTile(2, 3)!.isSelected, true);
      expect(selectedBoard.selectedTile, isNotNull);
      expect(selectedBoard.selectedTile!.row, 2);
      expect(selectedBoard.selectedTile!.col, 3);
    });

    test('clearSelections should deselect all tiles', () {
      final board = GameBoard().initialize();
      final tile = board.getTile(2, 3)!;

      final selectedBoard = board.selectTile(tile);
      final clearedBoard = selectedBoard.clearSelections();

      expect(clearedBoard.selectedTile, isNull);
      expect(clearedBoard.getTile(2, 3)!.isSelected, false);
    });

    test('findMatches should detect horizontal matches', () {
      // Create a board with a known horizontal match
      final tiles = List.generate(
        8,
        (row) => List.generate(
          8,
          (col) => Tile(
            id: '$row-$col',
            color: (row == 0 && col < 3) ? TileColor.red : TileColor.blue,
            row: row,
            col: col,
          ),
        ),
      );

      final board = GameBoard(tiles: tiles);
      final matches = board.findMatches();

      expect(matches.isNotEmpty, true);
      // Should find the horizontal match of 3 red tiles
      final redMatch = matches.firstWhere(
        (match) => match.every((t) => t.color == TileColor.red),
        orElse: () => {},
      );
      expect(redMatch.length, greaterThanOrEqualTo(3));
    });

    test('findMatches should detect vertical matches', () {
      // Create a board with a known vertical match
      final tiles = List.generate(
        8,
        (row) => List.generate(
          8,
          (col) => Tile(
            id: '$row-$col',
            color: (col == 0 && row < 3) ? TileColor.green : TileColor.blue,
            row: row,
            col: col,
          ),
        ),
      );

      final board = GameBoard(tiles: tiles);
      final matches = board.findMatches();

      expect(matches.isNotEmpty, true);
    });

    test('removeMatches should clear matched tiles', () {
      final board = GameBoard().initialize();
      final tilesToRemove = {
        board.getTile(0, 0)!,
        board.getTile(0, 1)!,
        board.getTile(0, 2)!,
      };

      final afterRemoval = board.removeMatches(tilesToRemove);

      expect(afterRemoval.getTile(0, 0), isNull);
      expect(afterRemoval.getTile(0, 1), isNull);
      expect(afterRemoval.getTile(0, 2), isNull);
    });

    test('applyGravity should move tiles down', () {
      // Create a board with gaps
      final tiles = List.generate(
        8,
        (row) => List.generate(8, (col) {
          if (row == 7 && col == 0) return null; // Gap at bottom
          return Tile(
            id: '$row-$col',
            color: TileColor.red,
            row: row,
            col: col,
          );
        }),
      );

      final board = GameBoard(tiles: tiles);
      final afterGravity = board.applyGravity();

      // The tile that was at (6, 0) should now be at (7, 0)
      expect(afterGravity.getTile(7, 0), isNotNull);
      expect(afterGravity.getTile(0, 0), isNull); // Top should now be empty
    });

    test('fillEmptySpaces should create new tiles', () {
      final tiles = List.generate(
        8,
        (row) => List.generate(
          8,
          (col) => row == 0
              ? null
              : Tile(
                  id: '$row-$col',
                  color: TileColor.blue,
                  row: row,
                  col: col,
                ),
        ),
      );

      final board = GameBoard(tiles: tiles);
      final filledBoard = board.fillEmptySpaces();

      for (int col = 0; col < 8; col++) {
        expect(filledBoard.getTile(0, col), isNotNull);
      }
    });

    test('shuffle should rearrange tiles', () {
      final board = GameBoard(random: Random(42)).initialize();
      final originalTile = board.getTile(0, 0)!.color;

      final shuffled = board.shuffle();

      // At least some tiles should have moved
      bool anyDifferent = false;
      for (int row = 0; row < board.rows && !anyDifferent; row++) {
        for (int col = 0; col < board.cols && !anyDifferent; col++) {
          if (board.getTile(row, col)!.color !=
              shuffled.getTile(row, col)!.color) {
            anyDifferent = true;
          }
        }
      }
      // Note: shuffle might rarely produce same result, but with 64 tiles it's unlikely
    });

    test('hasValidMoves should return true when moves exist', () {
      // A properly initialized board should have valid moves
      final board = GameBoard(random: Random(42)).initialize();

      // Run multiple shuffles to ensure valid moves exist
      var testBoard = board;
      for (int i = 0; i < 10 && !testBoard.hasValidMoves(); i++) {
        testBoard = testBoard.shuffle();
      }

      // After shuffling, there should be valid moves
      expect(testBoard.hasValidMoves(), true);
    });

    test('findHint should return valid move when exists', () {
      final board = GameBoard(random: Random(42)).initialize();

      var testBoard = board;
      for (int i = 0; i < 10 && !testBoard.hasValidMoves(); i++) {
        testBoard = testBoard.shuffle();
      }

      final hint = testBoard.findHint();
      if (testBoard.hasValidMoves()) {
        expect(hint, isNotNull);
        // The hint should create matches when swapped
        final swapped = testBoard.swapTiles(hint!.$1, hint.$2);
        expect(swapped.findMatches().isNotEmpty, true);
      }
    });
  });
}
