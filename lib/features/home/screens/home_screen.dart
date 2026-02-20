import 'package:flutter/material.dart';
import 'package:tic_tac_toe/core/constants/text_constants.dart';
import 'package:tic_tac_toe/core/errors/result.dart';
import 'package:tic_tac_toe/core/models/user_stats.dart';
import 'package:tic_tac_toe/core/widgets/custom_snackbar.dart';
import 'package:tic_tac_toe/core/widgets/fetch_data_loader.dart';
import 'package:tic_tac_toe/features/game/game_controller.dart';
import 'package:tic_tac_toe/features/auth/auth_controller.dart';
import 'package:tic_tac_toe/app/routes.dart';
import 'package:tic_tac_toe/app/theme.dart';
import 'package:tic_tac_toe/core/widgets/primary_button.dart';
import 'package:tic_tac_toe/core/widgets/header_widget.dart';
import 'package:tic_tac_toe/features/home/screens/new_game_sheet.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final AuthController _authController = AuthController();
  final GameController _gameController = GameController();

  bool _isProcessing = false;

  @override
  Widget build(BuildContext context) {
    final Size size = MediaQuery.of(context).size;

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: _isProcessing
          ? Center(
              child: FetchDataLoader(
                height: size.height * 0.8,
                width: size.width * 0.8,
              ),
            )
          : Container(
              margin: EdgeInsets.all(8),
              height: double.maxFinite,
              width: double.maxFinite,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                mainAxisAlignment: MainAxisAlignment.center,
                mainAxisSize: MainAxisSize.max,
                children: <Widget>[
                  Spacer(),
                  HeaderWidget(
                    headerText:
                        "${AppTextConstants.homePageHello} ${_authController.currentUser?.userName}!",
                  ),
                  SizedBox(height: 45),
                  PrimaryButton(
                    onTap: () {
                      showModalBottomSheet(
                        context: context,
                        builder: (_) {
                          return NewGameSheet();
                        },
                      );
                    },
                    valueText: AppTextConstants.playWithFriend,
                  ),
                  PrimaryButton(
                    onTap: _createSinglePlayerGame,
                    valueText: AppTextConstants.playWithPhone,
                  ),
                  Spacer(),
                  StreamBuilder(
                    stream: _authController.userStatStream,
                    initialData: _authController.currentUserStats,
                    builder: (_, AsyncSnapshot snapshot) {
                      if (!snapshot.hasData || snapshot.data == null) {
                        return Padding(
                          padding: const EdgeInsets.all(42.0),
                          child: LinearProgressIndicator(
                            backgroundColor: AppColorSwatch.white,
                            color: AppColorSwatch.primaryColor,
                            borderRadius: BorderRadius.circular(24),
                          ),
                        );
                      }
                      UserStats stats = snapshot.data!;
                      return Text(
                        "${AppTextConstants.totalWins}${stats.wins}",
                        style: Theme.of(context).textTheme.bodySmall,
                      );
                    },
                  ),
                  SizedBox(height: 25),
                ],
              ),
            ),
    );
  }

  Future<void> _createSinglePlayerGame() async {
    debugPrint("==>> Entered _createSinglePlayerGame");
    setState(() {
      _isProcessing = true;
    });

    final ResultStatus result = await _gameController.createGameVsPhone();
    debugPrint("==>> Done _createSinglePlayerGame");

    if (!mounted) {
      return;
    }

    setState(() {
      _isProcessing = false;
    });

    switch (result) {
      case Success():
        Navigator.pushNamed(context, AppRoutes.game);
        break;
      case FirebaseFailure(error: final error):
        ScaffoldMessenger.of(context).showSnackBar(
          CustomSnackbar.show(
            message: error.getErrorMessage(),
            status: Failure(),
          ),
        );
        break;
      case InternalFailure(error: final error):
        ScaffoldMessenger.of(context).showSnackBar(
          CustomSnackbar.show(
            message: error.getErrorMessage(),
            status: Failure(),
          ),
        );
        break;
      default:
        break;
    }
  }
}
