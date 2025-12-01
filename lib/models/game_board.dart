import 'dart:math';
import 'package:uuid/uuid.dart';
import 'tile.dart';
import 'tile_color.dart';

/// Represents the game board containing all tiles.
class GameBoard {
  static const int defaultSize = 8;

  final int rows;
  final int cols;
  final List<List<Tile?>> _tiles;
  final Random _random;

  GameBoard({
    this.rows = defaultSize,
    this.cols = defaultSize,
    List<List<Tile?>>? tiles,
    Random? random,
  }) : _tiles =
           tiles ??
           List.generate(
             defaultSize,
             (row) => List.generate(defaultSize, (col) => null),
           ),
       _random = random ?? Random();

  /// Gets a copy of the tiles grid.
  List<List<Tile?>> get tiles =>
      List.generate(rows, (row) => List.from(_tiles[row]));

  /// Gets a tile at the specified position.
  Tile? getTile(int row, int col) {
    if (row < 0 || row >= rows || col < 0 || col >= cols) {
      return null;
    }
    return _tiles[row][col];
  }

  /// Creates a new board with the specified tile set.
  GameBoard copyWith({List<List<Tile?>>? tiles}) {
    return GameBoard(
      rows: rows,
      cols: cols,
      tiles: tiles ?? this.tiles,
      random: _random,
    );
  }

  /// Initializes the board with random tiles, ensuring no initial matches.
  GameBoard initialize() {
    final newTiles = List.generate(
      rows,
      (row) => List<Tile?>.filled(cols, null),
    );

    for (int row = 0; row < rows; row++) {
      for (int col = 0; col < cols; col++) {
        TileColor color;
        int attempts = 0;
        const maxAttempts = 100;

        do {
          color = TileColor.values[_random.nextInt(TileColor.values.length)];
          attempts++;
        } while (attempts < maxAttempts &&
            _wouldCreateMatch(newTiles, row, col, color));

        newTiles[row][col] = Tile(
          id: const Uuid().v4(),
          color: color,
          row: row,
          col: col,
        );
      }
    }

    return copyWith(tiles: newTiles);
  }

  /// Checks if placing a color at the position would create a match.
  bool _wouldCreateMatch(
    List<List<Tile?>> tiles,
    int row,
    int col,
    TileColor color,
  ) {
    // Check horizontal
    int horizontalCount = 1;
    // Check left
    for (int c = col - 1; c >= 0 && tiles[row][c]?.color == color; c--) {
      horizontalCount++;
    }
    // Check right
    for (int c = col + 1; c < cols && tiles[row][c]?.color == color; c++) {
      horizontalCount++;
    }
    if (horizontalCount >= 3) return true;

    // Check vertical
    int verticalCount = 1;
    // Check up
    for (int r = row - 1; r >= 0 && tiles[r][col]?.color == color; r--) {
      verticalCount++;
    }
    // Check down
    for (int r = row + 1; r < rows && tiles[r][col]?.color == color; r++) {
      verticalCount++;
    }
    if (verticalCount >= 3) return true;

    return false;
  }

  /// Swaps two tiles on the board.
  GameBoard swapTiles(Tile tile1, Tile tile2) {
    final newTiles = tiles;

    final newTile1 = tile1.copyWith(row: tile2.row, col: tile2.col);
    final newTile2 = tile2.copyWith(row: tile1.row, col: tile1.col);

    newTiles[newTile1.row][newTile1.col] = newTile1;
    newTiles[newTile2.row][newTile2.col] = newTile2;

    return copyWith(tiles: newTiles);
  }

  /// Finds all matches on the board (3 or more in a row/column).
  List<Set<Tile>> findMatches() {
    final allMatches = <Set<Tile>>[];
    final visited = <String>{};

    // Check horizontal matches
    for (int row = 0; row < rows; row++) {
      int col = 0;
      while (col < cols) {
        final tile = _tiles[row][col];
        if (tile == null) {
          col++;
          continue;
        }

        final match = <Tile>{tile};
        int nextCol = col + 1;
        while (nextCol < cols && _tiles[row][nextCol]?.color == tile.color) {
          match.add(_tiles[row][nextCol]!);
          nextCol++;
        }

        if (match.length >= 3) {
          final matchKey = match.map((t) => t.id).toList()..sort();
          final key = matchKey.join(',');
          if (!visited.contains(key)) {
            allMatches.add(match);
            visited.add(key);
          }
        }
        col = nextCol;
      }
    }

    // Check vertical matches
    for (int col = 0; col < cols; col++) {
      int row = 0;
      while (row < rows) {
        final tile = _tiles[row][col];
        if (tile == null) {
          row++;
          continue;
        }

        final match = <Tile>{tile};
        int nextRow = row + 1;
        while (nextRow < rows && _tiles[nextRow][col]?.color == tile.color) {
          match.add(_tiles[nextRow][col]!);
          nextRow++;
        }

        if (match.length >= 3) {
          final matchKey = match.map((t) => t.id).toList()..sort();
          final key = matchKey.join(',');
          if (!visited.contains(key)) {
            allMatches.add(match);
            visited.add(key);
          }
        }
        row = nextRow;
      }
    }

    return allMatches;
  }

  /// Removes matched tiles from the board.
  GameBoard removeMatches(Set<Tile> matches) {
    final newTiles = tiles;
    for (final tile in matches) {
      newTiles[tile.row][tile.col] = null;
    }
    return copyWith(tiles: newTiles);
  }

  /// Applies gravity to make tiles fall into empty spaces.
  GameBoard applyGravity() {
    final newTiles = tiles;

    for (int col = 0; col < cols; col++) {
      int writeRow = rows - 1;
      for (int readRow = rows - 1; readRow >= 0; readRow--) {
        if (newTiles[readRow][col] != null) {
          if (writeRow != readRow) {
            newTiles[writeRow][col] = newTiles[readRow][col]!.copyWith(
              row: writeRow,
            );
            newTiles[readRow][col] = null;
          }
          writeRow--;
        }
      }
    }

    return copyWith(tiles: newTiles);
  }

  /// Fills empty spaces with new random tiles.
  GameBoard fillEmptySpaces() {
    final newTiles = tiles;

    for (int col = 0; col < cols; col++) {
      for (int row = 0; row < rows; row++) {
        if (newTiles[row][col] == null) {
          newTiles[row][col] = Tile(
            id: const Uuid().v4(),
            color: TileColor.values[_random.nextInt(TileColor.values.length)],
            row: row,
            col: col,
          );
        }
      }
    }

    return copyWith(tiles: newTiles);
  }

  /// Checks if there are any valid moves available.
  bool hasValidMoves() {
    for (int row = 0; row < rows; row++) {
      for (int col = 0; col < cols; col++) {
        final tile = _tiles[row][col];
        if (tile == null) continue;

        // Check swap right
        if (col < cols - 1) {
          final rightTile = _tiles[row][col + 1];
          if (rightTile != null) {
            final swapped = swapTiles(tile, rightTile);
            if (swapped.findMatches().isNotEmpty) {
              return true;
            }
          }
        }

        // Check swap down
        if (row < rows - 1) {
          final downTile = _tiles[row + 1][col];
          if (downTile != null) {
            final swapped = swapTiles(tile, downTile);
            if (swapped.findMatches().isNotEmpty) {
              return true;
            }
          }
        }
      }
    }
    return false;
  }

  /// Shuffles all tiles on the board.
  GameBoard shuffle() {
    final allTiles = <Tile>[];
    for (int row = 0; row < rows; row++) {
      for (int col = 0; col < cols; col++) {
        if (_tiles[row][col] != null) {
          allTiles.add(_tiles[row][col]!);
        }
      }
    }

    allTiles.shuffle(_random);

    final newTiles = List.generate(
      rows,
      (row) => List<Tile?>.filled(cols, null),
    );

    int index = 0;
    for (int row = 0; row < rows; row++) {
      for (int col = 0; col < cols; col++) {
        newTiles[row][col] = allTiles[index].copyWith(row: row, col: col);
        index++;
      }
    }

    return copyWith(tiles: newTiles);
  }

  /// Finds a hint (a valid move) on the board.
  (Tile, Tile)? findHint() {
    for (int row = 0; row < rows; row++) {
      for (int col = 0; col < cols; col++) {
        final tile = _tiles[row][col];
        if (tile == null) continue;

        // Check swap right
        if (col < cols - 1) {
          final rightTile = _tiles[row][col + 1];
          if (rightTile != null) {
            final swapped = swapTiles(tile, rightTile);
            if (swapped.findMatches().isNotEmpty) {
              return (tile, rightTile);
            }
          }
        }

        // Check swap down
        if (row < rows - 1) {
          final downTile = _tiles[row + 1][col];
          if (downTile != null) {
            final swapped = swapTiles(tile, downTile);
            if (swapped.findMatches().isNotEmpty) {
              return (tile, downTile);
            }
          }
        }
      }
    }
    return null;
  }

  /// Selects a tile on the board.
  GameBoard selectTile(Tile tile) {
    final newTiles = tiles;
    // Clear all selections first
    for (int row = 0; row < rows; row++) {
      for (int col = 0; col < cols; col++) {
        if (newTiles[row][col]?.isSelected == true) {
          newTiles[row][col] = newTiles[row][col]!.copyWith(isSelected: false);
        }
      }
    }
    // Select the new tile
    newTiles[tile.row][tile.col] = tile.copyWith(isSelected: true);
    return copyWith(tiles: newTiles);
  }

  /// Clears all selections on the board.
  GameBoard clearSelections() {
    final newTiles = tiles;
    for (int row = 0; row < rows; row++) {
      for (int col = 0; col < cols; col++) {
        if (newTiles[row][col]?.isSelected == true) {
          newTiles[row][col] = newTiles[row][col]!.copyWith(isSelected: false);
        }
      }
    }
    return copyWith(tiles: newTiles);
  }

  /// Gets the currently selected tile, if any.
  Tile? get selectedTile {
    for (int row = 0; row < rows; row++) {
      for (int col = 0; col < cols; col++) {
        if (_tiles[row][col]?.isSelected == true) {
          return _tiles[row][col];
        }
      }
    }
    return null;
  }
}
