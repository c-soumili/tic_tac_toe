import 'package:flutter/material.dart';
import 'package:tic_tac_toe/app/theme.dart';

class InfoText extends StatelessWidget {
  final String message;
  const InfoText({super.key, required this.message});

  @override
  Widget build(BuildContext context) {
    return Text(
      message,
      textAlign: TextAlign.center,
      style: Theme.of(
        context,
      ).textTheme.bodyMedium!.copyWith(color: AppColorSwatch.quitColor),
    );
  }
}
