import 'package:flutter_test/flutter_test.dart';
import 'package:color_clash_puzzle/models/power_up.dart';

void main() {
  group('PowerUpType', () {
    test('should have 5 power-up types', () {
      expect(PowerUpType.values.length, 5);
    });

    test('displayName should return readable name', () {
      expect(PowerUpType.extraTime.displayName, 'Extra Time');
      expect(PowerUpType.shuffle.displayName, 'Shuffle');
      expect(PowerUpType.hint.displayName, 'Hint');
      expect(PowerUpType.colorBomb.displayName, 'Color Bomb');
      expect(PowerUpType.freezeTime.displayName, 'Freeze Time');
    });

    test('description should return valid description', () {
      for (final type in PowerUpType.values) {
        expect(type.description, isNotEmpty);
      }
    });

    test('iconName should return valid icon name', () {
      for (final type in PowerUpType.values) {
        expect(type.iconName, isNotEmpty);
      }
    });

    test('cost should return positive value', () {
      for (final type in PowerUpType.values) {
        expect(type.cost, greaterThan(0));
      }
    });
  });

  group('PowerUp', () {
    test('should create power-up with correct properties', () {
      const powerUp = PowerUp(type: PowerUpType.hint, quantity: 5);

      expect(powerUp.type, PowerUpType.hint);
      expect(powerUp.quantity, 5);
    });

    test('isAvailable should return true when quantity > 0', () {
      const available = PowerUp(type: PowerUpType.hint, quantity: 1);
      const notAvailable = PowerUp(type: PowerUpType.hint, quantity: 0);

      expect(available.isAvailable, true);
      expect(notAvailable.isAvailable, false);
    });

    test('add should increase quantity', () {
      const powerUp = PowerUp(type: PowerUpType.shuffle, quantity: 2);
      final added = powerUp.add(3);

      expect(added.quantity, 5);
    });

    test('use should decrease quantity by 1', () {
      const powerUp = PowerUp(type: PowerUpType.extraTime, quantity: 3);
      final used = powerUp.use();

      expect(used.quantity, 2);
    });

    test('use should not go below 0', () {
      const powerUp = PowerUp(type: PowerUpType.colorBomb, quantity: 0);
      final used = powerUp.use();

      expect(used.quantity, 0);
    });

    test('copyWith should create new power-up with updated values', () {
      const original = PowerUp(type: PowerUpType.hint, quantity: 5);
      final copied = original.copyWith(quantity: 10);

      expect(copied.type, PowerUpType.hint);
      expect(copied.quantity, 10);
    });
  });
}
