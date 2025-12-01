import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Service for storing and retrieving persistent data.
class StorageService extends ChangeNotifier {
  static const String _keyHighScore = 'high_score';
  static const String _keyTotalGames = 'total_games';
  static const String _keyGamesWon = 'games_won';
  static const String _keyLongestCombo = 'longest_combo';
  static const String _keyTotalMatches = 'total_matches';
  static const String _keySoundEnabled = 'sound_enabled';
  static const String _keyMusicEnabled = 'music_enabled';
  static const String _keyHapticsEnabled = 'haptics_enabled';
  static const String _keyDarkMode = 'dark_mode';

  SharedPreferences? _prefs;

  // Cached values
  int _highScore = 0;
  int _totalGames = 0;
  int _gamesWon = 0;
  int _longestCombo = 0;
  int _totalMatches = 0;
  bool _soundEnabled = true;
  bool _musicEnabled = true;
  bool _hapticsEnabled = true;
  bool _darkMode = false;

  /// High score.
  int get highScore => _highScore;

  /// Total games played.
  int get totalGames => _totalGames;

  /// Games won.
  int get gamesWon => _gamesWon;

  /// Longest combo achieved.
  int get longestCombo => _longestCombo;

  /// Total matches made.
  int get totalMatches => _totalMatches;

  /// Whether sound effects are enabled.
  bool get soundEnabled => _soundEnabled;

  /// Whether music is enabled.
  bool get musicEnabled => _musicEnabled;

  /// Whether haptics are enabled.
  bool get hapticsEnabled => _hapticsEnabled;

  /// Whether dark mode is enabled.
  bool get darkMode => _darkMode;

  /// Win rate as a percentage.
  double get winRate {
    if (_totalGames == 0) return 0.0;
    return (_gamesWon / _totalGames) * 100;
  }

  /// Initializes the storage service.
  Future<void> initialize() async {
    _prefs = await SharedPreferences.getInstance();
    _loadAll();
    notifyListeners();
  }

  /// Loads all values from storage.
  void _loadAll() {
    _highScore = _prefs?.getInt(_keyHighScore) ?? 0;
    _totalGames = _prefs?.getInt(_keyTotalGames) ?? 0;
    _gamesWon = _prefs?.getInt(_keyGamesWon) ?? 0;
    _longestCombo = _prefs?.getInt(_keyLongestCombo) ?? 0;
    _totalMatches = _prefs?.getInt(_keyTotalMatches) ?? 0;
    _soundEnabled = _prefs?.getBool(_keySoundEnabled) ?? true;
    _musicEnabled = _prefs?.getBool(_keyMusicEnabled) ?? true;
    _hapticsEnabled = _prefs?.getBool(_keyHapticsEnabled) ?? true;
    _darkMode = _prefs?.getBool(_keyDarkMode) ?? false;
  }

  /// Updates the high score if the new score is higher.
  Future<void> updateHighScore(int score) async {
    if (score > _highScore) {
      _highScore = score;
      await _prefs?.setInt(_keyHighScore, score);
      notifyListeners();
    }
  }

  /// Increments the total games counter.
  Future<void> incrementTotalGames() async {
    _totalGames++;
    await _prefs?.setInt(_keyTotalGames, _totalGames);
    notifyListeners();
  }

  /// Increments the games won counter.
  Future<void> incrementGamesWon() async {
    _gamesWon++;
    await _prefs?.setInt(_keyGamesWon, _gamesWon);
    notifyListeners();
  }

  /// Updates the longest combo if the new combo is longer.
  Future<void> updateLongestCombo(int combo) async {
    if (combo > _longestCombo) {
      _longestCombo = combo;
      await _prefs?.setInt(_keyLongestCombo, combo);
      notifyListeners();
    }
  }

  /// Adds to the total matches count.
  Future<void> addMatches(int count) async {
    _totalMatches += count;
    await _prefs?.setInt(_keyTotalMatches, _totalMatches);
    notifyListeners();
  }

  /// Sets whether sound effects are enabled.
  Future<void> setSoundEnabled(bool enabled) async {
    _soundEnabled = enabled;
    await _prefs?.setBool(_keySoundEnabled, enabled);
    notifyListeners();
  }

  /// Sets whether music is enabled.
  Future<void> setMusicEnabled(bool enabled) async {
    _musicEnabled = enabled;
    await _prefs?.setBool(_keyMusicEnabled, enabled);
    notifyListeners();
  }

  /// Sets whether haptics are enabled.
  Future<void> setHapticsEnabled(bool enabled) async {
    _hapticsEnabled = enabled;
    await _prefs?.setBool(_keyHapticsEnabled, enabled);
    notifyListeners();
  }

  /// Sets whether dark mode is enabled.
  Future<void> setDarkMode(bool enabled) async {
    _darkMode = enabled;
    await _prefs?.setBool(_keyDarkMode, enabled);
    notifyListeners();
  }

  /// Resets all statistics.
  Future<void> resetStats() async {
    _highScore = 0;
    _totalGames = 0;
    _gamesWon = 0;
    _longestCombo = 0;
    _totalMatches = 0;

    await _prefs?.setInt(_keyHighScore, 0);
    await _prefs?.setInt(_keyTotalGames, 0);
    await _prefs?.setInt(_keyGamesWon, 0);
    await _prefs?.setInt(_keyLongestCombo, 0);
    await _prefs?.setInt(_keyTotalMatches, 0);

    notifyListeners();
  }
}
