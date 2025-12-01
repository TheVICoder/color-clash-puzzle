import 'package:uuid/uuid.dart';
import 'tile_color.dart';

/// Represents a single tile on the game board.
class Tile {
  final String id;
  final TileColor color;
  final int row;
  final int col;
  final bool isSelected;
  final bool isMatched;
  final bool isAnimating;

  const Tile({
    required this.id,
    required this.color,
    required this.row,
    required this.col,
    this.isSelected = false,
    this.isMatched = false,
    this.isAnimating = false,
  });

  /// Creates a new tile with a random color.
  factory Tile.random({required int row, required int col}) {
    return Tile(
      id: const Uuid().v4(),
      color:
          TileColor.values[DateTime.now().microsecondsSinceEpoch %
              TileColor.values.length],
      row: row,
      col: col,
    );
  }

  /// Creates a copy of this tile with optional new values.
  Tile copyWith({
    String? id,
    TileColor? color,
    int? row,
    int? col,
    bool? isSelected,
    bool? isMatched,
    bool? isAnimating,
  }) {
    return Tile(
      id: id ?? this.id,
      color: color ?? this.color,
      row: row ?? this.row,
      col: col ?? this.col,
      isSelected: isSelected ?? this.isSelected,
      isMatched: isMatched ?? this.isMatched,
      isAnimating: isAnimating ?? this.isAnimating,
    );
  }

  /// Checks if this tile can be swapped with another tile (must be adjacent).
  bool canSwapWith(Tile other) {
    final rowDiff = (row - other.row).abs();
    final colDiff = (col - other.col).abs();
    return (rowDiff == 1 && colDiff == 0) || (rowDiff == 0 && colDiff == 1);
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is Tile && other.id == id;
  }

  @override
  int get hashCode => id.hashCode;

  @override
  String toString() {
    return 'Tile(id: $id, color: $color, row: $row, col: $col, isSelected: $isSelected, isMatched: $isMatched)';
  }
}
