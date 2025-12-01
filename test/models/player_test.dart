import 'package:flutter_test/flutter_test.dart';
import 'package:color_clash_puzzle/models/player.dart';

void main() {
  group('Player', () {
    test('should create player with default values', () {
      const player = Player(name: 'Test Player');

      expect(player.name, 'Test Player');
      expect(player.score, 0);
      expect(player.highScore, 0);
      expect(player.totalMatches, 0);
      expect(player.longestCombo, 0);
      expect(player.gamesPlayed, 0);
      expect(player.gamesWon, 0);
    });

    test('addScore should increase score', () {
      const player = Player(name: 'Test', score: 100);
      final updated = player.addScore(50);

      expect(updated.score, 150);
    });

    test('addScore should update highScore when exceeded', () {
      const player = Player(name: 'Test', highScore: 100);
      final updated = player.addScore(150);

      expect(updated.score, 150);
      expect(updated.highScore, 150);
    });

    test('addScore should not lower highScore', () {
      const player = Player(name: 'Test', score: 0, highScore: 200);
      final updated = player.addScore(50);

      expect(updated.score, 50);
      expect(updated.highScore, 200);
    });

    test('resetScore should set score to zero', () {
      const player = Player(name: 'Test', score: 500, highScore: 500);
      final reset = player.resetScore();

      expect(reset.score, 0);
      expect(reset.highScore, 500); // High score preserved
    });

    test('updateLongestCombo should update when combo is longer', () {
      const player = Player(name: 'Test', longestCombo: 5);

      final updated = player.updateLongestCombo(7);
      expect(updated.longestCombo, 7);

      final notUpdated = player.updateLongestCombo(3);
      expect(notUpdated.longestCombo, 5);
    });

    test('addMatch should increment total matches', () {
      const player = Player(name: 'Test', totalMatches: 10);
      final updated = player.addMatch();

      expect(updated.totalMatches, 11);
    });

    test('incrementGamesPlayed should increment count', () {
      const player = Player(name: 'Test', gamesPlayed: 5);
      final updated = player.incrementGamesPlayed();

      expect(updated.gamesPlayed, 6);
    });

    test('incrementGamesWon should increment count', () {
      const player = Player(name: 'Test', gamesWon: 3);
      final updated = player.incrementGamesWon();

      expect(updated.gamesWon, 4);
    });

    test('winRate should calculate correctly', () {
      const playerNoGames = Player(name: 'Test', gamesPlayed: 0, gamesWon: 0);
      expect(playerNoGames.winRate, 0.0);

      const player = Player(name: 'Test', gamesPlayed: 10, gamesWon: 5);
      expect(player.winRate, 50.0);

      const perfectPlayer = Player(name: 'Test', gamesPlayed: 10, gamesWon: 10);
      expect(perfectPlayer.winRate, 100.0);
    });

    test('copyWith should create new player with updated values', () {
      const original = Player(name: 'Original', score: 100);
      final copied = original.copyWith(
        name: 'Copied',
        score: 200,
        highScore: 500,
      );

      expect(copied.name, 'Copied');
      expect(copied.score, 200);
      expect(copied.highScore, 500);
    });

    test('equality should compare name, score, and highScore', () {
      const player1 = Player(name: 'Test', score: 100, highScore: 200);
      const player2 = Player(name: 'Test', score: 100, highScore: 200);
      const player3 = Player(name: 'Test', score: 100, highScore: 300);

      expect(player1 == player2, true);
      expect(player1 == player3, false);
    });
  });
}
