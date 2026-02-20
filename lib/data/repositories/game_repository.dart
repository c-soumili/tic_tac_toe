import 'dart:convert';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:tic_tac_toe/core/errors/app_error.dart';
import 'package:tic_tac_toe/core/errors/result.dart';
import 'package:tic_tac_toe/core/models/game_board_model.dart';
import 'package:tic_tac_toe/features/auth/auth_controller.dart';

abstract class GameRepository {
  Future<String?> createGameVsPhone(GameBoardModel game);
  Future<String?> createGameVsFriend(GameBoardModel game);
  Future<GameBoardModel?> joinGame(String gameId);
  Future<void> updateGame(String gameId, GameBoardModel game);
  Stream<DocumentSnapshot<Map<String, dynamic>>> watchGame(String doc);
}

class GameFirebaseRepository implements GameRepository {
  final AuthController user = AuthController();

  final db = FirebaseFirestore.instance;

  @override
  Future<String?> createGameVsPhone(GameBoardModel game) async {
    try {
      final DocumentReference<Map<String, dynamic>> gameRef = db
          .collection("games")
          .doc();

      await gameRef.set(game.toJson());

      return gameRef.id;
    } on FirebaseException catch (_) {
      rethrow;
    } on Exception catch (_) {
      rethrow;
    }
  }

  @override
  Future<String?> createGameVsFriend(GameBoardModel game) async {
    try {
      final DocumentReference<Map<String, dynamic>> gameRef = db
          .collection("games")
          .doc();

      await gameRef.set(game.toJson());

      return gameRef.id;
    } on FirebaseException catch (_) {
      rethrow;
    } on Exception catch (_) {
      rethrow;
    }
  }

  @override
  Future<GameBoardModel?> joinGame(String gameId) async {
    try {
      final DocumentReference<Map<String, dynamic>> gameRef = db
          .collection("games")
          .doc(gameId);

      Map<String, dynamic>? data;
      await gameRef.get().then((docSnap) {
        data = docSnap.data();
      });

      if (data == null) {
        throw FirebaseFailure(error: AppError.dataNotFound);
      }

      final jsonData = jsonDecode(jsonEncode(data));

      GameBoardModel gameBoard = GameBoardModel.fromJson(jsonData);
      gameBoard.playerO = user.currentUser;
      gameBoard.status = BoardStatus.playing;

      await gameRef.update(gameBoard.toJson());

      return gameBoard;
    } on FirebaseException catch (_) {
      rethrow;
    } on Exception catch (_) {
      rethrow;
    }
  }

  @override
  Future<void> updateGame(String gameId, GameBoardModel game) async {
    try {
      final DocumentReference<Map<String, dynamic>> gameRef = db
          .collection("games")
          .doc(gameId);

      await gameRef.update(game.toJson());
    } on FirebaseException catch (_) {
      rethrow;
    } on Exception catch (_) {
      rethrow;
    }
  }

  @override
  Stream<DocumentSnapshot<Map<String, dynamic>>> watchGame(String gameId) {
    final DocumentReference<Map<String, dynamic>> gameRef = db
        .collection("games")
        .doc(gameId);

    return gameRef.snapshots();
  }
}
