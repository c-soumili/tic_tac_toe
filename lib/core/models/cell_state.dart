import 'package:flutter/material.dart';
import 'package:tic_tac_toe/core/constants/image_constants.dart';

enum CellValue {
  empty,
  playerX,
  playerO;

  Widget buildCellValue() {
    switch (this) {
      case CellValue.playerX:
        return Image.asset(AppImageConstants.playerXPawn);
      case CellValue.playerO:
        return Image.asset(AppImageConstants.playerOPawn);
      default:
        return const SizedBox();
    }
  }
}
