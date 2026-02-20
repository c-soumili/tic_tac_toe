import 'package:flutter/material.dart';
import 'package:tic_tac_toe/core/errors/result.dart';
import 'package:tic_tac_toe/app/theme.dart';

class CustomSnackbar {
  static SnackBar show({
    required String message,
    required ResultStatus status,
  }) {
    return SnackBar(
      content: Text(message),
      backgroundColor: status.isSuccess
          ? AppColorSwatch.success
          : status.isFailure
          ? AppColorSwatch.failure
          : AppColorSwatch.primaryColor,
      elevation: 0.0,
      duration: Duration(seconds: 2),
      behavior: SnackBarBehavior.floating,
      margin: EdgeInsets.all(24),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
    );
  }
}
