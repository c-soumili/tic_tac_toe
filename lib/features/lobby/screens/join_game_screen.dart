import 'package:flutter/material.dart';
import 'package:tic_tac_toe/core/constants/text_constants.dart';
import 'package:tic_tac_toe/core/errors/result.dart';
import 'package:tic_tac_toe/core/widgets/custom_snackbar.dart';
import 'package:tic_tac_toe/core/widgets/fetch_data_loader.dart';
import 'package:tic_tac_toe/features/game/game_controller.dart';
import 'package:tic_tac_toe/app/routes.dart';
import 'package:tic_tac_toe/core/widgets/default_area.dart';
import 'package:tic_tac_toe/core/widgets/primary_button.dart';
import 'package:tic_tac_toe/core/widgets/field_header.dart';
import 'package:tic_tac_toe/core/widgets/primary_textfield.dart';
import 'package:tic_tac_toe/features/lobby/screens/scan_qr_box.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

class JoinGameScreen extends StatefulWidget {
  const JoinGameScreen({super.key});

  @override
  State<JoinGameScreen> createState() => _JoinGameScreenState();
}

class _JoinGameScreenState extends State<JoinGameScreen> {
  final GameController _gameController = GameController();

  final TextEditingController _codeController = TextEditingController();

  bool _isProcessing = false;

  @override
  Widget build(BuildContext context) {
    final Size size = MediaQuery.of(context).size;

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: DefaultArea(
        child: Center(
          child: _isProcessing
              ? FetchDataLoader(
                  height: size.height * 0.5,
                  width: size.width * 0.8,
                )
              : Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: <Widget>[
                    Spacer(),
                    PrimaryTextfield(
                      controller: _codeController,
                      header: AppTextConstants.enterFriendCodeHeader,
                      hintText: AppTextConstants.enterFriendCodeHint,
                    ),
                    SizedBox(height: 50),
                    Text(
                      AppTextConstants.or,
                      style: Theme.of(context).textTheme.displayLarge,
                    ),
                    SizedBox(height: 50),
                    FieldHeader(header: AppTextConstants.scanQRCode),
                    ScanQRBox(
                      child: MobileScanner(
                        onDetect: (BarcodeCapture capture) {
                          _codeController.text =
                              capture.barcodes.first.rawValue ?? '';
                        },
                      ),
                    ),
                    Spacer(),
                    PrimaryButton(
                      onTap: _codeController.text == "" ? null : _onJoin,
                      width: 81.0,
                      valueText: AppTextConstants.join,
                    ),
                  ],
                ),
        ),
      ),
    );
  }

  Future<void> _onJoin() async {
    setState(() {
      _isProcessing = true;
    });

    final ResultStatus result = await _gameController.joinGame(
      _codeController.text,
    );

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
