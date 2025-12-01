/// Represents a player in the game.
class Player {
  final String name;
  final int score;
  final int highScore;
  final int totalMatches;
  final int longestCombo;
  final int gamesPlayed;
  final int gamesWon;

  const Player({
    required this.name,
    this.score = 0,
    this.highScore = 0,
    this.totalMatches = 0,
    this.longestCombo = 0,
    this.gamesPlayed = 0,
    this.gamesWon = 0,
  });

  /// Creates a copy of this player with optional new values.
  Player copyWith({
    String? name,
    int? score,
    int? highScore,
    int? totalMatches,
    int? longestCombo,
    int? gamesPlayed,
    int? gamesWon,
  }) {
    return Player(
      name: name ?? this.name,
      score: score ?? this.score,
      highScore: highScore ?? this.highScore,
      totalMatches: totalMatches ?? this.totalMatches,
      longestCombo: longestCombo ?? this.longestCombo,
      gamesPlayed: gamesPlayed ?? this.gamesPlayed,
      gamesWon: gamesWon ?? this.gamesWon,
    );
  }

  /// Adds points to the player's score.
  Player addScore(int points) {
    final newScore = score + points;
    return copyWith(
      score: newScore,
      highScore: newScore > highScore ? newScore : highScore,
    );
  }

  /// Resets the player's score for a new game.
  Player resetScore() {
    return copyWith(score: 0);
  }

  /// Updates the longest combo if the new combo is longer.
  Player updateLongestCombo(int combo) {
    if (combo > longestCombo) {
      return copyWith(longestCombo: combo);
    }
    return this;
  }

  /// Increments the total matches count.
  Player addMatch() {
    return copyWith(totalMatches: totalMatches + 1);
  }

  /// Increments games played.
  Player incrementGamesPlayed() {
    return copyWith(gamesPlayed: gamesPlayed + 1);
  }

  /// Increments games won.
  Player incrementGamesWon() {
    return copyWith(gamesWon: gamesWon + 1);
  }

  /// Win rate as a percentage.
  double get winRate {
    if (gamesPlayed == 0) return 0.0;
    return (gamesWon / gamesPlayed) * 100;
  }

  @override
  String toString() {
    return 'Player(name: $name, score: $score, highScore: $highScore)';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is Player &&
        other.name == name &&
        other.score == score &&
        other.highScore == highScore;
  }

  @override
  int get hashCode => Object.hash(name, score, highScore);
}
