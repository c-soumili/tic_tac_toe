import 'package:flutter/material.dart';
import 'package:tic_tac_toe/core/constants/text_constants.dart';
import 'package:tic_tac_toe/core/errors/result.dart';
import 'package:tic_tac_toe/core/widgets/custom_snackbar.dart';
import 'package:tic_tac_toe/core/widgets/fetch_data_loader.dart';
import 'package:tic_tac_toe/features/game/game_controller.dart';
import 'package:tic_tac_toe/app/routes.dart';
import 'package:tic_tac_toe/app/theme.dart';
import 'package:tic_tac_toe/core/widgets/primary_button.dart';

class NewGameSheet extends StatefulWidget {
  const NewGameSheet({super.key});

  @override
  State<NewGameSheet> createState() => _NewGameSheetState();
}

class _NewGameSheetState extends State<NewGameSheet> {
  final GameController _gameController = GameController();

  bool _isProcessing = false;

  @override
  Widget build(BuildContext context) {
    final Size size = MediaQuery.of(context).size;

    return Container(
      height: 300,
      width: double.maxFinite,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(24),
          topRight: Radius.circular(24),
        ),
        color: AppColorSwatch.backgroundShade,
      ),
      child: Center(
        child: _isProcessing
            ? FetchDataLoader(
                height: size.height * 0.15,
                width: size.width * 0.5,
              )
            : Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: <Widget>[
                  PrimaryButton(
                    onTap: _createMultiplayerGame,
                    valueText: AppTextConstants.createBoard,
                  ),
                  PrimaryButton(
                    onTap: _joinMultiplayerGame,
                    valueText: AppTextConstants.joinBoard,
                  ),
                ],
              ),
      ),
    );
  }

  Future<void> _createMultiplayerGame() async {
    setState(() {
      _isProcessing = true;
    });

    final ResultStatus result = await _gameController.createGameVsFriend();

    if (!mounted) {
      return;
    }

    setState(() {
      _isProcessing = false;
    });

    switch (result) {
      case Success():
        Navigator.popAndPushNamed(context, AppRoutes.createGame);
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

  void _joinMultiplayerGame() {
    Navigator.pushNamed(context, AppRoutes.joinGame);
  }
}
