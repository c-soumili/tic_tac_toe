import 'package:firebase_auth/firebase_auth.dart';
import 'package:tic_tac_toe/core/constants/error_codes.dart';
import 'package:tic_tac_toe/core/errors/app_error.dart';

class ErrorMapper {
  AppError mapFirebaseAuthError(FirebaseAuthException authException) {
    switch (authException.code) {
      case 'operation-not-allowed':
        return AppError.unableToFetchData;
      case 'too-many-requests':
        return AppError.tooManyRequests;
      case 'network-request-failed':
        return AppError.networkError;
      case 'internal-error':
        return AppError.unexpectedError;
      case 'invalid-api-key':
        return AppError.dataNotFound;
      default:
        return AppError.unknown;
    }
  }

  AppError mapFirebaseError(FirebaseException exception) {
    switch (exception.code) {
      case 'operation-not-allowed':
        return AppError.unableToFetchData;
      case 'too-many-requests':
        return AppError.tooManyRequests;
      case 'network-request-failed':
        return AppError.networkError;
      case 'internal-error':
        return AppError.unexpectedError;
      case 'invalid-api-key':
        return AppError.dataNotFound;
      default:
        return AppError.unknown;
    }
  }

  AppError mapInternalError(String errorCode) {
    switch (errorCode) {
      case InternalErrorCodes.networkError:
        return AppError.networkError;
      case InternalErrorCodes.userNotCreated:
        return AppError.userNotCreated;
      case InternalErrorCodes.userNotSaved:
        return AppError.userNotSaved;
      default:
        return AppError.unknown;
    }
  }
}
