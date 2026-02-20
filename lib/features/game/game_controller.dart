import 'dart:io';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/widgets.dart';
import 'package:tic_tac_toe/core/constants/error_codes.dart';
import 'package:tic_tac_toe/core/errors/app_error.dart';
import 'package:tic_tac_toe/core/errors/error_mapper.dart';
import 'package:tic_tac_toe/core/errors/result.dart';
import 'package:tic_tac_toe/core/models/cell_state.dart';
import 'package:tic_tac_toe/core/models/game_board_model.dart';
import 'package:tic_tac_toe/core/models/user_model.dart';
import 'package:tic_tac_toe/core/models/user_stats.dart';
import 'package:tic_tac_toe/data/repositories/game_repository.dart';
import 'package:tic_tac_toe/features/ai/ai_player.dart';
import 'package:tic_tac_toe/features/auth/auth_controller.dart';

class GameController {
  GameController._internal();
  static final GameController _instance = GameController._internal();
  factory GameController() => _instance;

  final AuthController _authController = AuthController();

  final GameRepository _gameData = GameFirebaseRepository();
  final ErrorMapper _errorMapper = ErrorMapper();
  final EndGameTerms _endGameTerms = EndGameTerms();

  late String? _gameCode;
  String? get gameCode => _gameCode;

  late GameBoardModel? _gameBoard;
  GameBoardModel? get gameBoard => _gameBoard;
  set gameBoard(GameBoardModel game) => _gameBoard = game;

  // ── Game Creation ──

  Future<ResultStatus<GameBoardModel>> createGameVsPhone() async {
    debugPrint("==>> Enter createGameWithPhone() -> controller");

    final GameBoardModel gameboard = GameBoardModel(
      board: List.filled(9, CellValue.empty),
      isPhone: true,
      playerX: _authController.currentUser!,
      playerO: null,
      currentTurn: _authController.currentUser!,
      status: BoardStatus.waiting,
      winner: null,
      createdAt: DateTime.now(),
    );

    try {
      _gameCode = await _gameData.createGameVsPhone(gameboard);

      if (_gameCode != null) {
        _gameBoard = gameboard;
        debugPrint("==>> Success createGameWithPhone() -> controller");
        return Success();
      }

      await updateGame(gameBoard: gameboard);

      return InternalFailure(
        error: _errorMapper.mapInternalError(InternalErrorCodes.unknownError),
      );
    } on FirebaseAuthException catch (e) {
      return FirebaseFailure(
        error: _errorMapper.mapFirebaseAuthError(e),
      );
    } on SocketException catch (_) {
      return InternalFailure(
        error: _errorMapper.mapInternalError(InternalErrorCodes.networkError),
      );
    } on Exception catch (_) {
      return InternalFailure(
        error: _errorMapper.mapInternalError(InternalErrorCodes.unknownError),
      );
    }
  }

  Future<ResultStatus<GameBoardModel>> createGameVsFriend() async {
    final GameBoardModel gameboard = GameBoardModel(
      board: List.filled(9, CellValue.empty),
      playerX: _authController.currentUser!,
      playerO: null,
      currentTurn: _authController.currentUser!,
      status: BoardStatus.waiting,
      winner: null,
      createdAt: DateTime.now(),
    );

    try {
      _gameCode = await _gameData.createGameVsFriend(gameboard);

      if (_gameCode != null) {
        _gameBoard = gameboard;
        return Success();
      }

      await updateGame(gameBoard: gameboard);

      return InternalFailure(
        error: _errorMapper.mapInternalError(InternalErrorCodes.unknownError),
      );
    } on FirebaseAuthException catch (e) {
      return FirebaseFailure(
        error: _errorMapper.mapFirebaseAuthError(e),
      );
    } on SocketException catch (_) {
      return InternalFailure(
        error: _errorMapper.mapInternalError(InternalErrorCodes.networkError),
      );
    } on Exception catch (_) {
      return InternalFailure(
        error: _errorMapper.mapInternalError(InternalErrorCodes.unknownError),
      );
    }
  }

  Future<ResultStatus> joinGame(String gameCode) async {
    try {
      _gameCode = gameCode;
      final GameBoardModel? gameBoard = await _gameData.joinGame(gameCode);

      if (gameBoard == null) {
        return FirebaseFailure(error: AppError.dataNotFound);
      }

      _gameBoard = gameBoard;

      return Success();
    } on FirebaseAuthException catch (e) {
      return FirebaseFailure(
        error: _errorMapper.mapFirebaseAuthError(e),
      );
    } on SocketException catch (_) {
      return InternalFailure(
        error: _errorMapper.mapInternalError(InternalErrorCodes.networkError),
      );
    } on Exception catch (_) {
      return InternalFailure(
        error: _errorMapper.mapInternalError(InternalErrorCodes.unknownError),
      );
    }
  }

  // ── Game State ──

  Future<ResultStatus> updateGame({required GameBoardModel gameBoard}) async {
    try {
      await _gameData.updateGame(_gameCode!, gameBoard);

      return Success();
    } on FirebaseAuthException catch (e) {
      return FirebaseFailure(
        error: _errorMapper.mapFirebaseAuthError(e),
      );
    } on SocketException catch (_) {
      return InternalFailure(
        error: _errorMapper.mapInternalError(InternalErrorCodes.networkError),
      );
    } on Exception catch (_) {
      return InternalFailure(
        error: _errorMapper.mapInternalError(InternalErrorCodes.unknownError),
      );
    }
  }

  Stream<ResultStatus<GameBoardModel>> watchGame() {
    return _gameData.watchGame(_gameCode!).asyncMap((snapshot) async {
      try {
        final Map<String, dynamic>? data = snapshot.data();

        if (data == null) {
          return FirebaseFailure<GameBoardModel>(
            error: AppError.dataNotFound,
          );
        }

        final gameboard = GameBoardModel.fromJson(data);

        _gameBoard = gameboard;

        debugPrint("===>>> isPhone ::: ${gameboard.isPhone}");

        return Success<GameBoardModel>(data: gameboard);
      } on FirebaseAuthException catch (e) {
        return FirebaseFailure(
          error: _errorMapper.mapFirebaseAuthError(e),
        );
      } on SocketException catch (_) {
        return InternalFailure(
          error: _errorMapper.mapInternalError(InternalErrorCodes.networkError),
        );
      } on Exception catch (_) {
        return InternalFailure(
          error: _errorMapper.mapInternalError(InternalErrorCodes.unknownError),
        );
      }
    });
  }

  // ── Game Score (vs Friend) ──

  Future<bool> isGameOver({
    required GameBoardModel gameBoard,
    required int onFilled,
  }) async {
    if (_endGameTerms.hasWinner(gameBoard, onFilled)) {
      gameBoard.winner = gameBoard.currentTurn?.uId == gameBoard.playerX.uId
          ? gameBoard.playerX
          : gameBoard.playerO?.uId != "phone"
          ? gameBoard.playerO
          : null;
      gameBoard.status = BoardStatus.over;

      if (gameBoard.winner?.uId == _authController.currentUser?.uId) {
        UserStats userStats =
            _authController.currentUserStats ??
            UserStats(wins: 0, losses: 0, draws: 0, totalPlays: 0);

        userStats.wins++;
        userStats.totalPlays++;

        await _authController.updateUserStats(
          _authController.currentUser!,
          userStats,
        );
      }

      await updateGame(gameBoard: gameBoard);

      return true;
    } else if (_endGameTerms.isDraw(gameBoard)) {
      gameBoard.winner = null;
      gameBoard.status = BoardStatus.over;

      UserStats userStats =
          _authController.currentUserStats ??
          UserStats(wins: 0, losses: 0, draws: 0, totalPlays: 0);

      userStats.draws++;
      userStats.totalPlays++;

      _authController.currentUserStats = userStats;
      await _authController.updateUserStats(
        _authController.currentUser!,
        userStats,
      );

      await updateGame(gameBoard: gameBoard);

      return true;
    }

    UserStats userStats =
        _authController.currentUserStats ??
        UserStats(wins: 0, losses: 0, draws: 0, totalPlays: 0);

    userStats.losses++;
    userStats.totalPlays++;

    _authController.currentUserStats = userStats;
    await _authController.updateUserStats(
      _authController.currentUser!,
      userStats,
    );

    await updateGame(gameBoard: gameBoard);

    return false;
  }

  Future<void> nextMove({required GameBoardModel gameBoard}) async {
    gameBoard.currentTurn = gameBoard.currentTurn?.uId == gameBoard.playerX.uId
        ? gameBoard.playerO!
        : gameBoard.playerX;
    gameBoard.status = BoardStatus.playing;

    gameBoard = gameBoard;

    await updateGame(gameBoard: gameBoard);

    return;
  }

  Future<void> handleQuit(GameBoardModel gameboard) async {
    gameboard.winner = gameboard.currentTurn?.uId == gameboard.playerX.uId
        ? gameboard.playerO
        : gameboard.playerX;
    gameboard.status = BoardStatus.over;

    await updateGame(gameBoard: gameboard);

    return;
  }

  // ── Game Score (vs Phone) ──

  Future<bool> isGameOverWithPhone({
    required GameBoardModel gameBoard,
    required int onFilled,
  }) async {
    if (_endGameTerms.hasWinner(gameBoard, onFilled)) {
      gameBoard.winner = gameBoard.board[onFilled] == CellValue.playerX
          ? gameBoard.playerX
          : UserModel(uId: "phone", userName: "Phone");
      debugPrint("===>>>>> hasWinner: ${gameBoard.winner?.userName ?? "null"}");

      gameBoard.status = BoardStatus.over;
      debugPrint("===>>> getStatus: ${gameBoard.status.name}");

      if (gameBoard.winner?.uId == _authController.currentUser?.uId) {
        UserStats userStats =
            _authController.currentUserStats ??
            UserStats(wins: 0, losses: 0, draws: 0, totalPlays: 0);

        userStats.wins++;
        userStats.totalPlays++;
        debugPrint("==>> set user winner");

        await _authController.updateUserStats(
          _authController.currentUser!,
          userStats,
        );
        debugPrint("==>> updated stats");
      }

      await updateGame(gameBoard: gameBoard);
      debugPrint("==>> updated game");

      return true;
    } else if (_endGameTerms.isDraw(gameBoard)) {
      gameBoard.winner = null;
      gameBoard.status = BoardStatus.over;
      debugPrint("===>>> getStatus: ${gameBoard.status.name}");

      UserStats userStats =
          _authController.currentUserStats ??
          UserStats(wins: 0, losses: 0, draws: 0, totalPlays: 0);

      userStats.draws++;
      userStats.totalPlays++;
      debugPrint("==>> set user stats");

      _authController.currentUserStats = userStats;
      await _authController.updateUserStats(
        _authController.currentUser!,
        userStats,
      );
      debugPrint("==>> set user stats");

      await updateGame(gameBoard: gameBoard);
      debugPrint("==>> updated game");

      return true;
    }

    return false;
  }

  Future<void> nextMoveWithPhone({required GameBoardModel gameBoard}) async {
    gameBoard = gameBoard;

    await updateGame(gameBoard: gameBoard);

    return;
  }

  Future<void> onQuitWithPhone(GameBoardModel gameboard) async {
    gameboard.winner = gameboard.currentTurn == null ? null : gameboard.playerX;
    gameboard.status = BoardStatus.over;

    await updateGame(gameBoard: gameboard);

    return;
  }
}
