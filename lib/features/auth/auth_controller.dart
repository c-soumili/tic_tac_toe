import 'dart:async';
import 'dart:io';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/widgets.dart';
import 'package:tic_tac_toe/core/constants/error_codes.dart';
import 'package:tic_tac_toe/core/errors/app_error.dart';
import 'package:tic_tac_toe/core/errors/error_mapper.dart';
import 'package:tic_tac_toe/core/errors/result.dart';
import 'package:tic_tac_toe/core/models/user_model.dart';
import 'package:tic_tac_toe/core/models/user_stats.dart';
import 'package:tic_tac_toe/data/repositories/user_repository.dart';
import 'package:tic_tac_toe/data/services/auth_service.dart';
import 'package:tic_tac_toe/data/services/local_storage_service.dart';

class AuthController {
  AuthController._internal();
  static final AuthController _instance = AuthController._internal();
  factory AuthController() => _instance;

  final ErrorMapper _eMapper = ErrorMapper();
  final UserRepository _userData = UserFirestoreRepository();

  UserModel? _currentUser;
  UserModel? get currentUser => _currentUser;
  set currentUser(UserModel user) => _currentUser = user;

  UserStats? _currentUserStats;
  UserStats? get currentUserStats => _currentUserStats;
  set currentUserStats(UserStats stats) => _currentUserStats = stats;

  final StreamController<UserStats?> _userStatsController =
      StreamController<UserStats?>.broadcast();
  Stream<UserStats?> get userStatStream => _userStatsController.stream;

  // ── Sign-in Status ──

  Future<UserModel?> loadSignInStatus() async {
    final user = await LocalStorageService().retrieveUser();
    _currentUser = user;

    if (user != null) {
      await loadUserStats(user);
    }

    return user;
  }

  // ── Registration ──

  Future<ResultStatus> registerUser(String userName) async {
    try {
      final UserCredential credential = await FirebaseAuthService()
          .anonymousUserSignIn();

      if (credential.user != null) {
        final UserModel user = UserModel(
          uId: credential.user!.uid,
          userName: userName,
        );

        await _userData.createUser(
          user: user,
          userStats: UserStats(wins: 0, losses: 0, draws: 0, totalPlays: 0),
        );
        debugPrint("===>>>> created user firebase.");

        await LocalStorageService().saveUser(user);

        _currentUser = user;

        await loadUserStats(user);

        return Success(data: user);
      }

      return InternalFailure(
        error: _eMapper.mapInternalError(InternalErrorCodes.networkError),
      );
    } on FirebaseAuthException catch (e) {
      return FirebaseFailure(
        error: _eMapper.mapFirebaseAuthError(e),
      );
    } on SocketException catch (_) {
      return InternalFailure(
        error: _eMapper.mapInternalError(InternalErrorCodes.networkError),
      );
    } on PreferenceException {
      return InternalFailure(
        error: _eMapper.mapInternalError(InternalErrorCodes.userNotSaved),
      );
    } on Exception catch (_) {
      return InternalFailure(
        error: _eMapper.mapInternalError(InternalErrorCodes.unknownError),
      );
    }
  }

  // ── User Stats ──

  Future<ResultStatus<UserStats>> loadUserStats(UserModel user) async {
    try {
      final UserStats? stats = await _userData.fetchUserStats(user: user);

      if (stats == null) {
        return FirebaseFailure(error: AppError.dataNotFound);
      }

      _currentUserStats = stats;
      _userStatsController.add(stats);

      debugPrint("=== >>> fetched stats ::: total play -> ${stats.totalPlays}");

      return Success(data: stats);
    } on FirebaseAuthException catch (e) {
      return FirebaseFailure(
        error: _eMapper.mapFirebaseAuthError(e),
      );
    } on SocketException catch (_) {
      return InternalFailure(
        error: _eMapper.mapInternalError(InternalErrorCodes.networkError),
      );
    } on PreferenceException {
      return InternalFailure(
        error: _eMapper.mapInternalError(InternalErrorCodes.userNotSaved),
      );
    } on Exception catch (_) {
      return InternalFailure(
        error: _eMapper.mapInternalError(InternalErrorCodes.unknownError),
      );
    }
  }

  Future<ResultStatus> updateUserStats(UserModel user, UserStats stats) async {
    try {
      await _userData.updateUserStats(user: user, stats: stats);

      await loadUserStats(user);

      return Success();
    } on FirebaseAuthException catch (e) {
      return FirebaseFailure(
        error: _eMapper.mapFirebaseAuthError(e),
      );
    } on SocketException catch (_) {
      return InternalFailure(
        error: _eMapper.mapInternalError(InternalErrorCodes.networkError),
      );
    } on PreferenceException {
      return InternalFailure(
        error: _eMapper.mapInternalError(InternalErrorCodes.userNotSaved),
      );
    } on Exception catch (_) {
      return InternalFailure(
        error: _eMapper.mapInternalError(InternalErrorCodes.unknownError),
      );
    }
  }
}
