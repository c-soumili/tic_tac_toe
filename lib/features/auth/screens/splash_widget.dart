import 'package:flutter/material.dart';
import 'package:tic_tac_toe/core/constants/image_constants.dart';
import 'package:tic_tac_toe/core/constants/text_constants.dart';

class SplashWidget extends StatelessWidget {
  const SplashWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 257.0,
      width: 285.0,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: <Widget>[
          Image.asset(AppImageConstants.splashLogo),
          Spacer(),
          Text(
            AppTextConstants.splashMessage,
            style: Theme.of(context).textTheme.titleLarge,
          ),
        ],
      ),
    );
  }
}
