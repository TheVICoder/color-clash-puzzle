import 'package:flutter/material.dart';

/// Represents the different colors of tiles in the game.
enum TileColor {
  red,
  blue,
  green,
  yellow,
  purple,
  orange,
  pink,
  cyan;

  /// Returns the Material color associated with this tile color.
  Color get color {
    switch (this) {
      case TileColor.red:
        return Colors.red;
      case TileColor.blue:
        return Colors.blue;
      case TileColor.green:
        return Colors.green;
      case TileColor.yellow:
        return Colors.amber;
      case TileColor.purple:
        return Colors.purple;
      case TileColor.orange:
        return Colors.orange;
      case TileColor.pink:
        return Colors.pink;
      case TileColor.cyan:
        return Colors.cyan;
    }
  }

  /// Returns a lighter shade of the tile color for gradients.
  Color get lightColor {
    switch (this) {
      case TileColor.red:
        return Colors.red.shade300;
      case TileColor.blue:
        return Colors.blue.shade300;
      case TileColor.green:
        return Colors.green.shade300;
      case TileColor.yellow:
        return Colors.amber.shade300;
      case TileColor.purple:
        return Colors.purple.shade300;
      case TileColor.orange:
        return Colors.orange.shade300;
      case TileColor.pink:
        return Colors.pink.shade300;
      case TileColor.cyan:
        return Colors.cyan.shade300;
    }
  }

  /// Returns a darker shade of the tile color for gradients.
  Color get darkColor {
    switch (this) {
      case TileColor.red:
        return Colors.red.shade700;
      case TileColor.blue:
        return Colors.blue.shade700;
      case TileColor.green:
        return Colors.green.shade700;
      case TileColor.yellow:
        return Colors.amber.shade700;
      case TileColor.purple:
        return Colors.purple.shade700;
      case TileColor.orange:
        return Colors.orange.shade700;
      case TileColor.pink:
        return Colors.pink.shade700;
      case TileColor.cyan:
        return Colors.cyan.shade700;
    }
  }

  /// Returns a random tile color.
  static TileColor random() {
    return TileColor.values[DateTime.now().microsecondsSinceEpoch %
        TileColor.values.length];
  }
}
