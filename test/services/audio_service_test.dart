import 'package:flutter_test/flutter_test.dart';
import 'package:color_clash_puzzle/services/audio_service.dart';

void main() {
  // Note: AudioService itself cannot be tested in unit tests because it
  // requires the audioplayers platform plugin. We only test the SoundEffect enum.

  group('SoundEffect Tests', () {
    test('SoundEffect enum has expected number of values', () {
      expect(SoundEffect.values.length, equals(9));
    });

    test('SoundEffect.match exists', () {
      expect(SoundEffect.match.name, equals('match'));
    });

    test('SoundEffect.swap exists', () {
      expect(SoundEffect.swap.name, equals('swap'));
    });

    test('SoundEffect.cascade exists', () {
      expect(SoundEffect.cascade.name, equals('cascade'));
    });

    test('SoundEffect.combo exists', () {
      expect(SoundEffect.combo.name, equals('combo'));
    });

    test('SoundEffect.powerUp exists', () {
      expect(SoundEffect.powerUp.name, equals('powerUp'));
    });

    test('SoundEffect.gameOver exists', () {
      expect(SoundEffect.gameOver.name, equals('gameOver'));
    });

    test('SoundEffect.victory exists', () {
      expect(SoundEffect.victory.name, equals('victory'));
    });

    test('SoundEffect.buttonTap exists', () {
      expect(SoundEffect.buttonTap.name, equals('buttonTap'));
    });

    test('SoundEffect.countdown exists', () {
      expect(SoundEffect.countdown.name, equals('countdown'));
    });

    test('all SoundEffect values have unique names', () {
      final names = SoundEffect.values.map((e) => e.name).toSet();
      expect(names.length, equals(SoundEffect.values.length));
    });

    test('SoundEffect values can be iterated', () {
      int count = 0;
      for (final effect in SoundEffect.values) {
        expect(effect, isNotNull);
        count++;
      }
      expect(count, equals(9));
    });
  });
}
