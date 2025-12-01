import 'dart:async';
import 'dart:math';
import 'package:flutter/foundation.dart';
import '../models/models.dart';

/// Core game engine that manages game logic and state.
class GameEngine extends ChangeNotifier {
  GameState _state = GameState(
    board: GameBoard(),
    player: const Player(name: 'Player'),
    remainingTime: 300,
  );

  Timer? _timer;
  Timer? _freezeTimer;
  bool _isTimeFrozen = false;
  final Random _random = Random();

  /// Gets the current game state.
  GameState get state => _state;

  /// Gets the current board.
  GameBoard get board => _state.board;

  /// Checks if the game is playing.
  bool get isPlaying => _state.isPlaying;

  /// Starts a new single player game.
  void startSinglePlayer(Difficulty difficulty) {
    _state = GameState.singlePlayer(difficulty: difficulty);
    _state = _state.copyWith(status: GameStatus.playing);
    _startTimer();
    notifyListeners();
  }

  /// Starts a new vs computer game.
  void startVsComputer(Difficulty difficulty) {
    _state = GameState.vsComputer(difficulty: difficulty);
    _state = _state.copyWith(status: GameStatus.playing);
    _startTimer();
    notifyListeners();
  }

  /// Starts the game timer.
  void _startTimer() {
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!_isTimeFrozen && _state.remainingTime > 0) {
        _state = _state.copyWith(remainingTime: _state.remainingTime - 1);
        notifyListeners();

        if (_state.remainingTime <= 0) {
          _endGame();
        }
      }
    });
  }

  /// Pauses the game.
  void pauseGame() {
    if (_state.status == GameStatus.playing) {
      _state = _state.copyWith(status: GameStatus.paused);
      _timer?.cancel();
      notifyListeners();
    }
  }

  /// Resumes the game.
  void resumeGame() {
    if (_state.status == GameStatus.paused) {
      _state = _state.copyWith(status: GameStatus.playing);
      _startTimer();
      notifyListeners();
    }
  }

  /// Ends the game.
  void _endGame() {
    _timer?.cancel();
    _freezeTimer?.cancel();

    final playerWithStats = _state.player.incrementGamesPlayed();
    final opponentWithStats = _state.opponent?.incrementGamesPlayed();

    GameStatus newStatus;
    Player finalPlayer = playerWithStats;

    if (_state.isVsComputer && opponentWithStats != null) {
      if (playerWithStats.score > opponentWithStats.score) {
        newStatus = GameStatus.victory;
        finalPlayer = playerWithStats.incrementGamesWon();
      } else {
        newStatus = GameStatus.gameOver;
      }
    } else {
      // Single player - check if met target score
      final targetScore = _state.difficulty.timeLimit * 10;
      if (playerWithStats.score >= targetScore) {
        newStatus = GameStatus.victory;
        finalPlayer = playerWithStats.incrementGamesWon();
      } else {
        newStatus = GameStatus.gameOver;
      }
    }

    _state = _state.copyWith(
      status: newStatus,
      player: finalPlayer,
      opponent: opponentWithStats,
    );
    notifyListeners();
  }

  /// Quits the current game.
  void quitGame() {
    _timer?.cancel();
    _freezeTimer?.cancel();
    _isTimeFrozen = false;
    _state = GameState(
      board: GameBoard(),
      player: const Player(name: 'Player'),
      remainingTime: 300,
      status: GameStatus.idle,
    );
    notifyListeners();
  }

  /// Handles tile selection.
  void selectTile(Tile tile) {
    if (!_state.isPlaying) return;

    // In vs computer mode, check if it's player's turn
    if (_state.isVsComputer && !_state.isPlayerTurn) return;

    final currentSelected = _state.board.selectedTile;

    if (currentSelected == null) {
      // Select this tile
      _state = _state.copyWith(board: _state.board.selectTile(tile));
      notifyListeners();
    } else if (currentSelected.id == tile.id) {
      // Deselect
      _state = _state.copyWith(board: _state.board.clearSelections());
      notifyListeners();
    } else if (currentSelected.canSwapWith(tile)) {
      // Try to swap
      _trySwap(currentSelected, tile);
    } else {
      // Select new tile
      _state = _state.copyWith(board: _state.board.selectTile(tile));
      notifyListeners();
    }
  }

  /// Tries to swap two tiles.
  void _trySwap(Tile tile1, Tile tile2) {
    var newBoard = _state.board.swapTiles(tile1, tile2);
    final matches = newBoard.findMatches();

    if (matches.isEmpty) {
      // Invalid move, swap back
      _state = _state.copyWith(board: _state.board.clearSelections());
      notifyListeners();
      return;
    }

    // Valid move - process matches
    newBoard = newBoard.clearSelections();
    _state = _state.copyWith(board: newBoard);
    notifyListeners();

    _processMatches(matches);
  }

  /// Processes matches and cascades.
  void _processMatches(List<Set<Tile>> matches, {int comboLevel = 1}) {
    if (matches.isEmpty) {
      // Check if board has valid moves
      if (!_state.board.hasValidMoves()) {
        // Shuffle the board
        _state = _state.copyWith(board: _state.board.shuffle());
        notifyListeners();
      }

      // Reset combo and switch turns in vs computer mode
      _state = _state.copyWith(currentCombo: 0);

      if (_state.isVsComputer && _state.isPlayerTurn) {
        _state = _state.copyWith(isPlayerTurn: false);
        notifyListeners();
        _performAIMove();
      } else if (_state.isVsComputer && !_state.isPlayerTurn) {
        _state = _state.copyWith(isPlayerTurn: true);
        notifyListeners();
      }

      return;
    }

    // Calculate score
    int totalPoints = 0;
    int matchedTiles = 0;

    for (final match in matches) {
      matchedTiles += match.length;
      // Base points: 10 per tile, bonus for matches > 3
      final basePoints = match.length * 10;
      final lengthBonus = (match.length > 3) ? (match.length - 3) * 20 : 0;
      totalPoints += basePoints + lengthBonus;
    }

    // Apply combo multiplier
    totalPoints = (totalPoints * comboLevel * _state.difficulty.scoreMultiplier)
        .round();

    // Update player or opponent score
    Player updatedPlayer;
    Player? updatedOpponent;

    if (_state.isVsComputer && !_state.isPlayerTurn) {
      updatedPlayer = _state.player;
      updatedOpponent = _state.opponent?.addScore(totalPoints);
    } else {
      updatedPlayer = _state.player.addScore(totalPoints);
      updatedOpponent = _state.opponent;
    }

    updatedPlayer = updatedPlayer.updateLongestCombo(comboLevel);

    // Remove matched tiles
    var newBoard = _state.board;
    for (final match in matches) {
      newBoard = newBoard.removeMatches(match);
    }

    _state = _state.copyWith(
      board: newBoard,
      player: updatedPlayer,
      opponent: updatedOpponent,
      currentCombo: comboLevel,
    );
    notifyListeners();

    // Apply gravity and fill
    Future.delayed(const Duration(milliseconds: 200), () {
      var board = _state.board.applyGravity();
      _state = _state.copyWith(board: board);
      notifyListeners();

      Future.delayed(const Duration(milliseconds: 200), () {
        board = _state.board.fillEmptySpaces();
        _state = _state.copyWith(board: board);
        notifyListeners();

        // Check for new matches (cascade)
        Future.delayed(const Duration(milliseconds: 200), () {
          final newMatches = _state.board.findMatches();
          _processMatches(newMatches, comboLevel: comboLevel + 1);
        });
      });
    });
  }

  /// Performs an AI move.
  void _performAIMove() {
    if (!_state.isPlaying || !_state.isVsComputer) return;

    Future.delayed(Duration(milliseconds: _state.difficulty.aiThinkTime), () {
      if (!_state.isPlaying) return;

      final move = _findBestMove();
      if (move != null) {
        _trySwap(move.$1, move.$2);
      } else {
        // No valid moves, switch back to player
        _state = _state.copyWith(isPlayerTurn: true);
        notifyListeners();
      }
    });
  }

  /// Finds the best move for the AI.
  (Tile, Tile)? _findBestMove() {
    final moves = <(Tile, Tile, int)>[];

    for (int row = 0; row < _state.board.rows; row++) {
      for (int col = 0; col < _state.board.cols; col++) {
        final tile = _state.board.getTile(row, col);
        if (tile == null) continue;

        // Check swap right
        if (col < _state.board.cols - 1) {
          final rightTile = _state.board.getTile(row, col + 1);
          if (rightTile != null) {
            final swapped = _state.board.swapTiles(tile, rightTile);
            final matches = swapped.findMatches();
            if (matches.isNotEmpty) {
              final score = _evaluateMove(matches);
              moves.add((tile, rightTile, score));
            }
          }
        }

        // Check swap down
        if (row < _state.board.rows - 1) {
          final downTile = _state.board.getTile(row + 1, col);
          if (downTile != null) {
            final swapped = _state.board.swapTiles(tile, downTile);
            final matches = swapped.findMatches();
            if (matches.isNotEmpty) {
              final score = _evaluateMove(matches);
              moves.add((tile, downTile, score));
            }
          }
        }
      }
    }

    if (moves.isEmpty) return null;

    // Sort by score and add some randomness based on difficulty
    moves.sort((a, b) => b.$3.compareTo(a.$3));

    // On easy difficulty, sometimes pick suboptimal moves
    if (_state.difficulty == Difficulty.easy && moves.length > 1) {
      if (_random.nextDouble() < 0.4) {
        return (
          moves[_random.nextInt(moves.length)].$1,
          moves[_random.nextInt(moves.length)].$2,
        );
      }
    }

    return (moves.first.$1, moves.first.$2);
  }

  /// Evaluates the score potential of a set of matches.
  int _evaluateMove(List<Set<Tile>> matches) {
    int score = 0;
    for (final match in matches) {
      score += match.length * 10;
      if (match.length > 3) {
        score += (match.length - 3) * 30;
      }
    }
    return score;
  }

  /// Uses a power-up.
  void usePowerUp(PowerUpType type) {
    if (!_state.isPlaying) return;

    switch (type) {
      case PowerUpType.extraTime:
        _state = _state.copyWith(remainingTime: _state.remainingTime + 30);
        break;
      case PowerUpType.shuffle:
        var newBoard = _state.board.shuffle();
        // Keep shuffling until there are valid moves
        while (!newBoard.hasValidMoves()) {
          newBoard = newBoard.shuffle();
        }
        _state = _state.copyWith(board: newBoard);
        break;
      case PowerUpType.hint:
        final hint = _state.board.findHint();
        if (hint != null) {
          _state = _state.copyWith(board: _state.board.selectTile(hint.$1));
          // Auto-deselect after a delay
          Future.delayed(const Duration(seconds: 2), () {
            if (_state.isPlaying) {
              _state = _state.copyWith(board: _state.board.clearSelections());
              notifyListeners();
            }
          });
        }
        break;
      case PowerUpType.colorBomb:
        _useColorBomb();
        break;
      case PowerUpType.freezeTime:
        _freezeTime();
        break;
    }
    notifyListeners();
  }

  /// Uses the color bomb power-up.
  void _useColorBomb() {
    // Remove all tiles of a random color
    final colors = TileColor.values;
    final targetColor = colors[_random.nextInt(colors.length)];

    final tilesToRemove = <Tile>{};
    for (int row = 0; row < _state.board.rows; row++) {
      for (int col = 0; col < _state.board.cols; col++) {
        final tile = _state.board.getTile(row, col);
        if (tile?.color == targetColor) {
          tilesToRemove.add(tile!);
        }
      }
    }

    if (tilesToRemove.isNotEmpty) {
      final points = tilesToRemove.length * 15;
      var newBoard = _state.board.removeMatches(tilesToRemove);
      newBoard = newBoard.applyGravity();
      newBoard = newBoard.fillEmptySpaces();

      _state = _state.copyWith(
        board: newBoard,
        player: _state.player.addScore(points),
      );
    }
  }

  /// Freezes the timer for 10 seconds.
  void _freezeTime() {
    _isTimeFrozen = true;
    _freezeTimer?.cancel();
    _freezeTimer = Timer(const Duration(seconds: 10), () {
      _isTimeFrozen = false;
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _freezeTimer?.cancel();
    super.dispose();
  }
}
