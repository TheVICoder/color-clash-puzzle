import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:color_clash_puzzle/services/storage_service.dart';

void main() {
  group('StorageService', () {
    late StorageService service;

    setUp(() async {
      SharedPreferences.setMockInitialValues({});
      service = StorageService();
      await service.initialize();
    });

    test('initial values should be defaults', () {
      expect(service.highScore, 0);
      expect(service.totalGames, 0);
      expect(service.gamesWon, 0);
      expect(service.longestCombo, 0);
      expect(service.totalMatches, 0);
      expect(service.soundEnabled, true);
      expect(service.musicEnabled, true);
      expect(service.hapticsEnabled, true);
      expect(service.darkMode, false);
    });

    test('updateHighScore should update when higher', () async {
      await service.updateHighScore(100);
      expect(service.highScore, 100);

      await service.updateHighScore(200);
      expect(service.highScore, 200);
    });

    test('updateHighScore should not update when lower', () async {
      await service.updateHighScore(200);
      await service.updateHighScore(100);

      expect(service.highScore, 200);
    });

    test('incrementTotalGames should increase count', () async {
      await service.incrementTotalGames();
      expect(service.totalGames, 1);

      await service.incrementTotalGames();
      expect(service.totalGames, 2);
    });

    test('incrementGamesWon should increase count', () async {
      await service.incrementGamesWon();
      expect(service.gamesWon, 1);
    });

    test('updateLongestCombo should update when longer', () async {
      await service.updateLongestCombo(5);
      expect(service.longestCombo, 5);

      await service.updateLongestCombo(3);
      expect(service.longestCombo, 5); // Should not decrease

      await service.updateLongestCombo(7);
      expect(service.longestCombo, 7);
    });

    test('addMatches should accumulate', () async {
      await service.addMatches(10);
      expect(service.totalMatches, 10);

      await service.addMatches(5);
      expect(service.totalMatches, 15);
    });

    test('setSoundEnabled should update value', () async {
      await service.setSoundEnabled(false);
      expect(service.soundEnabled, false);

      await service.setSoundEnabled(true);
      expect(service.soundEnabled, true);
    });

    test('setMusicEnabled should update value', () async {
      await service.setMusicEnabled(false);
      expect(service.musicEnabled, false);
    });

    test('setHapticsEnabled should update value', () async {
      await service.setHapticsEnabled(false);
      expect(service.hapticsEnabled, false);
    });

    test('setDarkMode should update value', () async {
      await service.setDarkMode(true);
      expect(service.darkMode, true);
    });

    test('winRate should calculate correctly', () async {
      expect(service.winRate, 0.0);

      await service.incrementTotalGames();
      await service.incrementTotalGames();
      await service.incrementGamesWon();

      expect(service.winRate, 50.0);
    });

    test('resetStats should clear statistics', () async {
      await service.updateHighScore(100);
      await service.incrementTotalGames();
      await service.incrementGamesWon();
      await service.updateLongestCombo(5);
      await service.addMatches(10);

      await service.resetStats();

      expect(service.highScore, 0);
      expect(service.totalGames, 0);
      expect(service.gamesWon, 0);
      expect(service.longestCombo, 0);
      expect(service.totalMatches, 0);
    });

    test('values should persist after reinitialization', () async {
      await service.updateHighScore(500);
      await service.setSoundEnabled(false);

      // Create new service with same SharedPreferences
      final newService = StorageService();
      await newService.initialize();

      expect(newService.highScore, 500);
      expect(newService.soundEnabled, false);
    });
  });
}
