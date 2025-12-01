/// Types of power-ups available in the game.
enum PowerUpType {
  extraTime,
  shuffle,
  hint,
  colorBomb,
  freezeTime;

  /// Display name for the power-up.
  String get displayName {
    switch (this) {
      case PowerUpType.extraTime:
        return 'Extra Time';
      case PowerUpType.shuffle:
        return 'Shuffle';
      case PowerUpType.hint:
        return 'Hint';
      case PowerUpType.colorBomb:
        return 'Color Bomb';
      case PowerUpType.freezeTime:
        return 'Freeze Time';
    }
  }

  /// Description of what the power-up does.
  String get description {
    switch (this) {
      case PowerUpType.extraTime:
        return 'Adds 30 seconds to the timer';
      case PowerUpType.shuffle:
        return 'Shuffles all tiles on the board';
      case PowerUpType.hint:
        return 'Shows a valid move';
      case PowerUpType.colorBomb:
        return 'Removes all tiles of one color';
      case PowerUpType.freezeTime:
        return 'Freezes the timer for 10 seconds';
    }
  }

  /// Icon name for the power-up.
  String get iconName {
    switch (this) {
      case PowerUpType.extraTime:
        return 'timer';
      case PowerUpType.shuffle:
        return 'shuffle';
      case PowerUpType.hint:
        return 'lightbulb';
      case PowerUpType.colorBomb:
        return 'bomb';
      case PowerUpType.freezeTime:
        return 'ac_unit';
    }
  }

  /// Cost of the power-up in coins.
  int get cost {
    switch (this) {
      case PowerUpType.extraTime:
        return 50;
      case PowerUpType.shuffle:
        return 30;
      case PowerUpType.hint:
        return 20;
      case PowerUpType.colorBomb:
        return 100;
      case PowerUpType.freezeTime:
        return 75;
    }
  }
}

/// Represents a power-up that can be used in the game.
class PowerUp {
  final PowerUpType type;
  final int quantity;

  const PowerUp({required this.type, this.quantity = 0});

  /// Creates a copy of this power-up with optional new values.
  PowerUp copyWith({PowerUpType? type, int? quantity}) {
    return PowerUp(
      type: type ?? this.type,
      quantity: quantity ?? this.quantity,
    );
  }

  /// Adds quantity to this power-up.
  PowerUp add(int amount) {
    return copyWith(quantity: quantity + amount);
  }

  /// Uses one of this power-up.
  PowerUp use() {
    if (quantity <= 0) return this;
    return copyWith(quantity: quantity - 1);
  }

  /// Checks if the power-up is available to use.
  bool get isAvailable => quantity > 0;

  @override
  String toString() {
    return 'PowerUp(type: ${type.displayName}, quantity: $quantity)';
  }
}
