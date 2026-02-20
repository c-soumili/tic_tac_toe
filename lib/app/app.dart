import 'package:flutter/material.dart';
import 'package:tic_tac_toe/app/routes.dart';
import 'package:tic_tac_toe/app/theme.dart';

class TicTacToe extends StatelessWidget {
  const TicTacToe({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      theme: AppTheme.theme,
      onGenerateRoute: AppRoutes.onGenerateRoute,
      initialRoute: AppRoutes.splash,
    );
  }
}
