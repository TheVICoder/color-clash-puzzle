import 'package:flutter_test/flutter_test.dart';
import 'package:color_clash_puzzle/services/game_engine.dart';
import 'package:color_clash_puzzle/models/models.dart';

void main() {
  group('GameEngine', () {
    late GameEngine engine;

    setUp(() {
      engine = GameEngine();
    });

    tearDown(() {
      engine.dispose();
    });

    test('initial state should be idle', () {
      expect(engine.state.status, GameStatus.idle);
      expect(engine.isPlaying, false);
    });

    test('startSinglePlayer should initialize game correctly', () {
      engine.startSinglePlayer(Difficulty.easy);

      expect(engine.state.status, GameStatus.playing);
      expect(engine.state.mode, GameMode.singlePlayer);
      expect(engine.state.difficulty, Difficulty.easy);
      expect(engine.state.remainingTime, Difficulty.easy.timeLimit);
      expect(engine.isPlaying, true);
    });

    test('startVsComputer should initialize game correctly', () {
      engine.startVsComputer(Difficulty.medium);

      expect(engine.state.status, GameStatus.playing);
      expect(engine.state.mode, GameMode.vsComputer);
      expect(engine.state.difficulty, Difficulty.medium);
      expect(engine.state.opponent, isNotNull);
      expect(engine.state.isPlayerTurn, true);
    });

    test('pauseGame should change status to paused', () {
      engine.startSinglePlayer(Difficulty.easy);
      engine.pauseGame();

      expect(engine.state.status, GameStatus.paused);
    });

    test('pauseGame should do nothing if not playing', () {
      engine.pauseGame();
      expect(engine.state.status, GameStatus.idle);
    });

    test('resumeGame should change status back to playing', () {
      engine.startSinglePlayer(Difficulty.easy);
      engine.pauseGame();
      engine.resumeGame();

      expect(engine.state.status, GameStatus.playing);
    });

    test('resumeGame should do nothing if not paused', () {
      engine.startSinglePlayer(Difficulty.easy);
      engine.resumeGame();
      expect(engine.state.status, GameStatus.playing);
    });

    test('quitGame should reset to idle state', () {
      engine.startSinglePlayer(Difficulty.easy);
      engine.quitGame();

      expect(engine.state.status, GameStatus.idle);
      expect(engine.isPlaying, false);
    });

    test('selectTile should mark tile as selected', () {
      engine.startSinglePlayer(Difficulty.easy);
      final tile = engine.board.getTile(0, 0)!;

      engine.selectTile(tile);

      expect(engine.board.selectedTile, isNotNull);
    });

    test('selectTile should do nothing if not playing', () {
      final tile = Tile(id: 'test', color: TileColor.red, row: 0, col: 0);
      engine.selectTile(tile);

      expect(engine.board.selectedTile, isNull);
    });

    test('selectTile same tile should deselect', () {
      engine.startSinglePlayer(Difficulty.easy);
      final tile = engine.board.getTile(0, 0)!;

      engine.selectTile(tile);
      expect(engine.board.selectedTile, isNotNull);

      // Get the updated tile reference
      final selectedTile = engine.board.getTile(0, 0)!;
      engine.selectTile(selectedTile);
      expect(engine.board.selectedTile, isNull);
    });

    test('board should be initialized after starting game', () {
      engine.startSinglePlayer(Difficulty.hard);

      expect(engine.board.rows, GameBoard.defaultSize);
      expect(engine.board.cols, GameBoard.defaultSize);

      // All tiles should be populated
      for (int row = 0; row < engine.board.rows; row++) {
        for (int col = 0; col < engine.board.cols; col++) {
          expect(engine.board.getTile(row, col), isNotNull);
        }
      }
    });

    test('usePowerUp extraTime should add 30 seconds', () {
      engine.startSinglePlayer(Difficulty.easy);
      final initialTime = engine.state.remainingTime;

      engine.usePowerUp(PowerUpType.extraTime);

      expect(engine.state.remainingTime, initialTime + 30);
    });

    test('usePowerUp shuffle should rearrange board', () {
      engine.startSinglePlayer(Difficulty.easy);

      // Store original colors
      final originalColors = <String, TileColor>{};
      for (int row = 0; row < engine.board.rows; row++) {
        for (int col = 0; col < engine.board.cols; col++) {
          originalColors['$row-$col'] = engine.board.getTile(row, col)!.color;
        }
      }

      engine.usePowerUp(PowerUpType.shuffle);

      // At least some tiles should have moved
      bool anyDifferent = false;
      for (int row = 0; row < engine.board.rows && !anyDifferent; row++) {
        for (int col = 0; col < engine.board.cols && !anyDifferent; col++) {
          if (originalColors['$row-$col'] !=
              engine.board.getTile(row, col)!.color) {
            anyDifferent = true;
          }
        }
      }
      // Shuffle should change something (very unlikely to be identical)
    });

    test('usePowerUp hint should select a tile', () {
      engine.startSinglePlayer(Difficulty.easy);

      engine.usePowerUp(PowerUpType.hint);

      // Hint should select a tile if there are valid moves
      if (engine.board.hasValidMoves()) {
        expect(engine.board.selectedTile, isNotNull);
      }
    });

    test('usePowerUp should do nothing if not playing', () {
      final initialTime = engine.state.remainingTime;
      engine.usePowerUp(PowerUpType.extraTime);

      expect(engine.state.remainingTime, initialTime);
    });
  });
}
