import 'package:tic_tac_toe/core/errors/app_error.dart';

sealed class ResultStatus<OfType> {
  const ResultStatus();

  bool get isSuccess => this is Success<OfType>;
  bool get isFailure => this is Failure<OfType>;
}

class Success<OfType> extends ResultStatus<OfType> {
  final OfType? data;

  Success({this.data});
}

class Failure<OfType> extends ResultStatus<OfType> {
  const Failure();
}

class FirebaseFailure<T> extends Failure<T> {
  final AppError error;

  FirebaseFailure({required this.error});
}

class InternalFailure<T> extends Failure<T> {
  final AppError error;

  InternalFailure({required this.error});
}
