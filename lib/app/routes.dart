import 'package:flutter/material.dart';
import 'package:tic_tac_toe/features/game/screens/game_screen.dart';
import 'package:tic_tac_toe/features/home/screens/home_screen.dart';
import 'package:tic_tac_toe/features/lobby/screens/create_game_screen.dart';
import 'package:tic_tac_toe/features/lobby/screens/join_game_screen.dart';
import 'package:tic_tac_toe/features/auth/screens/splash_screen.dart';
import 'package:tic_tac_toe/features/auth/screens/welcome_screen.dart';
import 'package:tic_tac_toe/app/theme.dart';

class AppRoutes {
  static const String splash = '/splash';
  static const String welcome = '/welcome';
  static const String home = '/home';
  static const String createGame = '/create_game';
  static const String joinGame = '/join_game';
  static const String game = '/game';

  static Route<dynamic>? onGenerateRoute(RouteSettings settings) {
    switch (settings.name) {
      case AppRoutes.splash:
        return MaterialPageRoute(
          builder: (_) => SplashScreen(),
          settings: settings,
        );
      case AppRoutes.welcome:
        return MaterialPageRoute(
          builder: (_) => WelcomeScreen(),
          settings: settings,
        );
      case AppRoutes.home:
        return MaterialPageRoute(
          builder: (_) => HomeScreen(),
          settings: settings,
        );
      case AppRoutes.createGame:
        return MaterialPageRoute(
          builder: (_) => CreateGameScreen(),
          settings: settings,
        );
      case AppRoutes.joinGame:
        return MaterialPageRoute(
          builder: (_) => JoinGameScreen(),
          settings: settings,
        );
      case AppRoutes.game:
        return MaterialPageRoute(
          builder: (_) => GameScreen(),
          settings: settings,
        );
    }

    return MaterialPageRoute(
      builder: (context) => Scaffold(
        backgroundColor: AppColorSwatch.backgroundShade,
        body: Center(
          child: Text(
            "Route not found",
            style: Theme.of(context).textTheme.bodyMedium,
          ),
        ),
      ),
    );
  }
}
