import 'game_board.dart';
import 'player.dart';

/// Represents the current status of the game.
enum GameStatus { idle, playing, paused, gameOver, victory }

/// Represents the game mode.
enum GameMode { singlePlayer, vsComputer }

/// Represents difficulty levels.
enum Difficulty {
  easy,
  medium,
  hard;

  /// Returns the time limit in seconds for this difficulty.
  int get timeLimit {
    switch (this) {
      case Difficulty.easy:
        return 300; // 5 minutes
      case Difficulty.medium:
        return 180; // 3 minutes
      case Difficulty.hard:
        return 120; // 2 minutes
    }
  }

  /// Returns the score multiplier for this difficulty.
  double get scoreMultiplier {
    switch (this) {
      case Difficulty.easy:
        return 1.0;
      case Difficulty.medium:
        return 1.5;
      case Difficulty.hard:
        return 2.0;
    }
  }

  /// Returns the AI think time in milliseconds.
  int get aiThinkTime {
    switch (this) {
      case Difficulty.easy:
        return 2000;
      case Difficulty.medium:
        return 1500;
      case Difficulty.hard:
        return 800;
    }
  }

  /// Display name for the difficulty.
  String get displayName {
    switch (this) {
      case Difficulty.easy:
        return 'Easy';
      case Difficulty.medium:
        return 'Medium';
      case Difficulty.hard:
        return 'Hard';
    }
  }
}

/// Represents the complete game state.
class GameState {
  final GameBoard board;
  final GameStatus status;
  final GameMode mode;
  final Difficulty difficulty;
  final Player player;
  final Player? opponent;
  final int remainingTime;
  final int currentCombo;
  final bool isPlayerTurn;

  const GameState({
    required this.board,
    this.status = GameStatus.idle,
    this.mode = GameMode.singlePlayer,
    this.difficulty = Difficulty.easy,
    required this.player,
    this.opponent,
    required this.remainingTime,
    this.currentCombo = 0,
    this.isPlayerTurn = true,
  });

  /// Creates a new game state for single player mode.
  factory GameState.singlePlayer({
    required Difficulty difficulty,
    String playerName = 'Player',
  }) {
    return GameState(
      board: GameBoard().initialize(),
      status: GameStatus.idle,
      mode: GameMode.singlePlayer,
      difficulty: difficulty,
      player: Player(name: playerName),
      remainingTime: difficulty.timeLimit,
    );
  }

  /// Creates a new game state for vs computer mode.
  factory GameState.vsComputer({
    required Difficulty difficulty,
    String playerName = 'Player',
  }) {
    return GameState(
      board: GameBoard().initialize(),
      status: GameStatus.idle,
      mode: GameMode.vsComputer,
      difficulty: difficulty,
      player: Player(name: playerName),
      opponent: const Player(name: 'AI'),
      remainingTime: difficulty.timeLimit,
      isPlayerTurn: true,
    );
  }

  /// Creates a copy of this game state with optional new values.
  GameState copyWith({
    GameBoard? board,
    GameStatus? status,
    GameMode? mode,
    Difficulty? difficulty,
    Player? player,
    Player? opponent,
    int? remainingTime,
    int? currentCombo,
    bool? isPlayerTurn,
  }) {
    return GameState(
      board: board ?? this.board,
      status: status ?? this.status,
      mode: mode ?? this.mode,
      difficulty: difficulty ?? this.difficulty,
      player: player ?? this.player,
      opponent: opponent ?? this.opponent,
      remainingTime: remainingTime ?? this.remainingTime,
      currentCombo: currentCombo ?? this.currentCombo,
      isPlayerTurn: isPlayerTurn ?? this.isPlayerTurn,
    );
  }

  /// Checks if the game is currently active.
  bool get isPlaying => status == GameStatus.playing;

  /// Checks if the game is over.
  bool get isGameOver =>
      status == GameStatus.gameOver || status == GameStatus.victory;

  /// Checks if this is a vs computer game.
  bool get isVsComputer => mode == GameMode.vsComputer;

  /// Gets the winner in vs computer mode.
  Player? get winner {
    if (!isGameOver || !isVsComputer || opponent == null) return null;
    return player.score > opponent!.score ? player : opponent;
  }

  /// Checks if the player won.
  bool get playerWon {
    if (!isGameOver) return false;
    if (!isVsComputer) return status == GameStatus.victory;
    return opponent != null && player.score > opponent!.score;
  }
}
