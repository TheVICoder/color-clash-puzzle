import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:color_clash_puzzle/models/tile_color.dart';

void main() {
  group('TileColor', () {
    test('should have 8 colors', () {
      expect(TileColor.values.length, 8);
    });

    test('each color should return a valid Material color', () {
      for (final tileColor in TileColor.values) {
        expect(tileColor.color, isA<Color>());
        expect(tileColor.lightColor, isA<Color>());
        expect(tileColor.darkColor, isA<Color>());
      }
    });

    test('red should return red colors', () {
      expect(TileColor.red.color, Colors.red);
      expect(TileColor.red.lightColor, Colors.red.shade300);
      expect(TileColor.red.darkColor, Colors.red.shade700);
    });

    test('blue should return blue colors', () {
      expect(TileColor.blue.color, Colors.blue);
      expect(TileColor.blue.lightColor, Colors.blue.shade300);
      expect(TileColor.blue.darkColor, Colors.blue.shade700);
    });

    test('random should return a valid TileColor', () {
      final color = TileColor.random();
      expect(TileColor.values.contains(color), true);
    });
  });
}
