import 'package:flutter/material.dart';
import 'package:tic_tac_toe/core/models/user_model.dart';
import 'package:tic_tac_toe/features/auth/auth_controller.dart';
import 'package:tic_tac_toe/app/routes.dart';
import 'package:tic_tac_toe/features/auth/screens/splash_widget.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  final AuthController authController = AuthController();

  Future<void> checkAuthAndNavigate() async {
    final UserModel? currentState = await authController.loadSignInStatus();
    if (!mounted) {
      return;
    }

    if (currentState == null) {
      debugPrint("===>>>> currentState is null");
      Navigator.pushReplacementNamed(context, AppRoutes.welcome);
    } else {
      debugPrint("===>>>> currentState is ${currentState.userName}");
      Navigator.pushReplacementNamed(context, AppRoutes.home);
    }
  }

  @override
  void initState() {
    super.initState();
    checkAuthAndNavigate();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: Center(child: SplashWidget()),
    );
  }
}
