import 'package:flutter/material.dart';
import 'package:tic_tac_toe/core/constants/text_constants.dart';
import 'package:tic_tac_toe/app/theme.dart';
import 'package:tic_tac_toe/core/widgets/alert_button.dart';

class QuitAlert extends StatelessWidget {
  final VoidCallback? onCancel, onQuit;
  const QuitAlert({super.key, this.onCancel, this.onQuit});

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: AppColorSwatch.backgroundShade,
      title: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: <Widget>[
          Icon(Icons.warning_rounded, color: AppColorSwatch.quitColor),
          Text(
            AppTextConstants.attention,
            style: Theme.of(
              context,
            ).textTheme.bodyMedium!.copyWith(color: AppColorSwatch.quitColor),
          ),
        ],
      ),
      content: Text(
        AppTextConstants.warningInfo,
        style: Theme.of(
          context,
        ).textTheme.bodyMedium!.copyWith(color: AppColorSwatch.black),
        textAlign: TextAlign.center,
      ),
      actionsAlignment: MainAxisAlignment.spaceAround,
      actions: <Widget>[
        AlertButton(onTap: onCancel, valueText: AppTextConstants.cancel),
        AlertButton(
          onTap: onQuit,
          valueText: AppTextConstants.quit,
          color: AppColorSwatch.quitColor,
          valueColor: AppColorSwatch.white,
        ),
      ],
    );
  }
}
