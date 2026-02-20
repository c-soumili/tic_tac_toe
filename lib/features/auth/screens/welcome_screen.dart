import 'package:flutter/material.dart';
import 'package:tic_tac_toe/core/constants/image_constants.dart';
import 'package:tic_tac_toe/core/constants/text_constants.dart';
import 'package:tic_tac_toe/core/errors/result.dart';
import 'package:tic_tac_toe/core/widgets/custom_snackbar.dart';
import 'package:tic_tac_toe/core/widgets/fetch_data_loader.dart';
import 'package:tic_tac_toe/features/auth/auth_controller.dart';
import 'package:tic_tac_toe/app/routes.dart';
import 'package:tic_tac_toe/core/widgets/default_area.dart';
import 'package:tic_tac_toe/core/widgets/header_widget.dart';
import 'package:tic_tac_toe/core/widgets/primary_textfield.dart';

class WelcomeScreen extends StatefulWidget {
  const WelcomeScreen({super.key});

  @override
  State<WelcomeScreen> createState() => _WelcomeScreenState();
}

class _WelcomeScreenState extends State<WelcomeScreen> {
  final TextEditingController _nameController = TextEditingController();

  final AuthController _authController = AuthController();

  bool _isProcessing = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: Stack(
        children: <Widget>[
          Visibility(
            visible: _isProcessing,
            child: Center(child: FetchDataLoader()),
          ),
          DefaultArea(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: <Widget>[
                HeaderWidget(
                  headerText: AppTextConstants.welcomeMessage,
                  imagePath: AppImageConstants.welcomeLogo,
                ),
                SizedBox(height: 250),
                PrimaryTextfield(
                  controller: _nameController,
                  header: AppTextConstants.userNameInputPrompt,
                  hintText: AppTextConstants.userNameInputHint,
                  suffixIcon: Icon(Icons.archive),
                  onSuffixTap: _handleRegistration,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _handleRegistration() async {
    setState(() {
      _isProcessing = true;
    });
    final ResultStatus<dynamic> result = await _authController.registerUser(
      _nameController.text,
    );

    if (!mounted) {
      return;
    }

    setState(() {
      _isProcessing = false;
    });

    switch (result) {
      case Success():
        ScaffoldMessenger.of(context).showSnackBar(
          CustomSnackbar.show(
            message: "Successfully registered user!",
            status: Success(),
          ),
        );
        Navigator.pushReplacementNamed(context, AppRoutes.home);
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
