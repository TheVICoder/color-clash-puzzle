import 'package:flutter_test/flutter_test.dart';
import 'package:color_clash_puzzle/models/tile.dart';
import 'package:color_clash_puzzle/models/tile_color.dart';

void main() {
  group('Tile', () {
    test('should create a tile with correct properties', () {
      const tile = Tile(id: 'test-id', color: TileColor.red, row: 2, col: 3);

      expect(tile.id, 'test-id');
      expect(tile.color, TileColor.red);
      expect(tile.row, 2);
      expect(tile.col, 3);
      expect(tile.isSelected, false);
      expect(tile.isMatched, false);
      expect(tile.isAnimating, false);
    });

    test('random factory should create tile at specified position', () {
      final tile = Tile.random(row: 1, col: 2);

      expect(tile.id, isNotEmpty);
      expect(tile.row, 1);
      expect(tile.col, 2);
      expect(TileColor.values.contains(tile.color), true);
    });

    test('copyWith should create new tile with updated values', () {
      const original = Tile(
        id: 'test-id',
        color: TileColor.red,
        row: 0,
        col: 0,
      );

      final copied = original.copyWith(
        color: TileColor.blue,
        row: 1,
        isSelected: true,
      );

      expect(copied.id, original.id);
      expect(copied.color, TileColor.blue);
      expect(copied.row, 1);
      expect(copied.col, 0);
      expect(copied.isSelected, true);
    });

    test('canSwapWith should return true for adjacent tiles', () {
      const tile1 = Tile(id: '1', color: TileColor.red, row: 0, col: 0);
      const tileRight = Tile(id: '2', color: TileColor.blue, row: 0, col: 1);
      const tileDown = Tile(id: '3', color: TileColor.green, row: 1, col: 0);
      const tileDiagonal = Tile(
        id: '4',
        color: TileColor.yellow,
        row: 1,
        col: 1,
      );
      const tileFar = Tile(id: '5', color: TileColor.purple, row: 2, col: 2);

      expect(tile1.canSwapWith(tileRight), true);
      expect(tile1.canSwapWith(tileDown), true);
      expect(tile1.canSwapWith(tileDiagonal), false);
      expect(tile1.canSwapWith(tileFar), false);
    });

    test('equality should be based on id', () {
      const tile1 = Tile(id: 'same-id', color: TileColor.red, row: 0, col: 0);
      const tile2 = Tile(id: 'same-id', color: TileColor.blue, row: 1, col: 1);
      const tile3 = Tile(
        id: 'different-id',
        color: TileColor.red,
        row: 0,
        col: 0,
      );

      expect(tile1 == tile2, true);
      expect(tile1 == tile3, false);
    });

    test('hashCode should be based on id', () {
      const tile1 = Tile(id: 'same-id', color: TileColor.red, row: 0, col: 0);
      const tile2 = Tile(id: 'same-id', color: TileColor.blue, row: 1, col: 1);

      expect(tile1.hashCode, tile2.hashCode);
    });
  });
}
