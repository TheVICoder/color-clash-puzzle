import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart';

/// Service for handling audio playback.
class AudioService extends ChangeNotifier {
  final AudioPlayer _musicPlayer = AudioPlayer();
  final AudioPlayer _sfxPlayer = AudioPlayer();

  bool _soundEnabled = true;
  bool _musicEnabled = true;
  double _soundVolume = 1.0;
  double _musicVolume = 0.5;

  /// Whether sound effects are enabled.
  bool get soundEnabled => _soundEnabled;

  /// Whether music is enabled.
  bool get musicEnabled => _musicEnabled;

  /// Sound effects volume (0.0 - 1.0).
  double get soundVolume => _soundVolume;

  /// Music volume (0.0 - 1.0).
  double get musicVolume => _musicVolume;

  /// Initializes the audio service.
  Future<void> initialize() async {
    await _musicPlayer.setReleaseMode(ReleaseMode.loop);
    await _musicPlayer.setVolume(_musicVolume);
    await _sfxPlayer.setVolume(_soundVolume);
  }

  /// Sets whether sound effects are enabled.
  void setSoundEnabled(bool enabled) {
    _soundEnabled = enabled;
    notifyListeners();
  }

  /// Sets whether music is enabled.
  void setMusicEnabled(bool enabled) {
    _musicEnabled = enabled;
    if (!enabled) {
      _musicPlayer.stop();
    }
    notifyListeners();
  }

  /// Sets the sound effects volume.
  Future<void> setSoundVolume(double volume) async {
    _soundVolume = volume.clamp(0.0, 1.0);
    await _sfxPlayer.setVolume(_soundVolume);
    notifyListeners();
  }

  /// Sets the music volume.
  Future<void> setMusicVolume(double volume) async {
    _musicVolume = volume.clamp(0.0, 1.0);
    await _musicPlayer.setVolume(_musicVolume);
    notifyListeners();
  }

  /// Plays a sound effect.
  Future<void> playSound(SoundEffect effect) async {
    if (!_soundEnabled) return;

    try {
      // In a real app, you would have actual sound files
      // For now, we use a placeholder approach
      final assetPath = _getSoundPath(effect);
      await _sfxPlayer.play(AssetSource(assetPath));
    } catch (e) {
      debugPrint('Error playing sound: $e');
    }
  }

  /// Gets the asset path for a sound effect.
  String _getSoundPath(SoundEffect effect) {
    switch (effect) {
      case SoundEffect.match:
        return 'sounds/match.mp3';
      case SoundEffect.swap:
        return 'sounds/swap.mp3';
      case SoundEffect.cascade:
        return 'sounds/cascade.mp3';
      case SoundEffect.combo:
        return 'sounds/combo.mp3';
      case SoundEffect.powerUp:
        return 'sounds/powerup.mp3';
      case SoundEffect.gameOver:
        return 'sounds/gameover.mp3';
      case SoundEffect.victory:
        return 'sounds/victory.mp3';
      case SoundEffect.buttonTap:
        return 'sounds/button.mp3';
      case SoundEffect.countdown:
        return 'sounds/countdown.mp3';
    }
  }

  /// Starts playing background music.
  Future<void> playMusic() async {
    if (!_musicEnabled) return;

    try {
      await _musicPlayer.play(AssetSource('music/background.mp3'));
    } catch (e) {
      debugPrint('Error playing music: $e');
    }
  }

  /// Stops the background music.
  Future<void> stopMusic() async {
    await _musicPlayer.stop();
  }

  /// Pauses the background music.
  Future<void> pauseMusic() async {
    await _musicPlayer.pause();
  }

  /// Resumes the background music.
  Future<void> resumeMusic() async {
    if (_musicEnabled) {
      await _musicPlayer.resume();
    }
  }

  @override
  void dispose() {
    _musicPlayer.dispose();
    _sfxPlayer.dispose();
    super.dispose();
  }
}

/// Available sound effects.
enum SoundEffect {
  match,
  swap,
  cascade,
  combo,
  powerUp,
  gameOver,
  victory,
  buttonTap,
  countdown,
}
