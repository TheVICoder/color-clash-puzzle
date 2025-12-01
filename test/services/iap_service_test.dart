import 'package:flutter_test/flutter_test.dart';
import 'package:color_clash_puzzle/services/iap_service.dart';

void main() {
  // Note: IAPService itself cannot be tested in unit tests because it
  // requires the in_app_purchase platform plugin. We only test the ProductIds class.

  group('ProductIds Tests', () {
    test('ProductIds.removeAds has correct value', () {
      expect(ProductIds.removeAds, equals('remove_ads'));
    });

    test('ProductIds.premiumBundle has correct value', () {
      expect(ProductIds.premiumBundle, equals('premium_bundle'));
    });

    test('ProductIds.extraTime has correct value', () {
      expect(ProductIds.extraTime, equals('extra_time'));
    });

    test('ProductIds.shuffle has correct value', () {
      expect(ProductIds.shuffle, equals('shuffle_pack'));
    });

    test('ProductIds.hint has correct value', () {
      expect(ProductIds.hint, equals('hint_pack'));
    });

    test('ProductIds.colorBomb has correct value', () {
      expect(ProductIds.colorBomb, equals('color_bomb'));
    });

    test('ProductIds.freezeTime has correct value', () {
      expect(ProductIds.freezeTime, equals('freeze_time'));
    });

    test('ProductIds.coins500 has correct value', () {
      expect(ProductIds.coins500, equals('coins_500'));
    });

    test('ProductIds.coins1500 has correct value', () {
      expect(ProductIds.coins1500, equals('coins_1500'));
    });

    test('ProductIds.coins5000 has correct value', () {
      expect(ProductIds.coins5000, equals('coins_5000'));
    });

    test('consumables set contains power-ups', () {
      expect(ProductIds.consumables.contains(ProductIds.extraTime), isTrue);
      expect(ProductIds.consumables.contains(ProductIds.shuffle), isTrue);
      expect(ProductIds.consumables.contains(ProductIds.hint), isTrue);
      expect(ProductIds.consumables.contains(ProductIds.colorBomb), isTrue);
      expect(ProductIds.consumables.contains(ProductIds.freezeTime), isTrue);
    });

    test('consumables set contains coin packs', () {
      expect(ProductIds.consumables.contains(ProductIds.coins500), isTrue);
      expect(ProductIds.consumables.contains(ProductIds.coins1500), isTrue);
      expect(ProductIds.consumables.contains(ProductIds.coins5000), isTrue);
    });

    test('nonConsumables set contains permanent unlocks', () {
      expect(ProductIds.nonConsumables.contains(ProductIds.removeAds), isTrue);
      expect(
        ProductIds.nonConsumables.contains(ProductIds.premiumBundle),
        isTrue,
      );
    });

    test('consumables and nonConsumables are disjoint', () {
      final intersection = ProductIds.consumables.intersection(
        ProductIds.nonConsumables,
      );
      expect(intersection, isEmpty);
    });

    test('all products is union of consumables and nonConsumables', () {
      expect(
        ProductIds.all.length,
        equals(
          ProductIds.consumables.length + ProductIds.nonConsumables.length,
        ),
      );

      for (final id in ProductIds.consumables) {
        expect(ProductIds.all.contains(id), isTrue);
      }
      for (final id in ProductIds.nonConsumables) {
        expect(ProductIds.all.contains(id), isTrue);
      }
    });

    test('consumables set has 8 items', () {
      expect(ProductIds.consumables.length, equals(8));
    });

    test('nonConsumables set has 2 items', () {
      expect(ProductIds.nonConsumables.length, equals(2));
    });

    test('all set has 10 items', () {
      expect(ProductIds.all.length, equals(10));
    });

    test('all product IDs are non-empty strings', () {
      for (final id in ProductIds.all) {
        expect(id.isNotEmpty, isTrue);
      }
    });

    test(
      'all product IDs follow naming convention (lowercase with underscores/numbers)',
      () {
        final regex = RegExp(r'^[a-z_0-9]+$');
        for (final id in ProductIds.all) {
          expect(
            regex.hasMatch(id),
            isTrue,
            reason: '$id does not match pattern',
          );
        }
      },
    );

    test('all product IDs are unique', () {
      final allIds = ProductIds.all.toList();
      expect(allIds.toSet().length, equals(allIds.length));
    });
  });
}
