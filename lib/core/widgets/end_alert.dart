import 'package:flutter/material.dart';
import 'package:tic_tac_toe/core/constants/text_constants.dart';
import 'package:tic_tac_toe/app/theme.dart';
import 'package:tic_tac_toe/core/widgets/alert_button.dart';

class EndAlert extends StatelessWidget {
  final VoidCallback? onTap;
  final String? titleIcon;
  final String message;
  const EndAlert({
    super.key,
    required this.message,
    this.titleIcon,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: AppColorSwatch.backgroundShade,
      title: SizedBox(
        height: titleIcon != null ? 52 : 0,
        width: titleIcon != null ? 52 : 0,
        child: titleIcon != null
            ? Image.asset(titleIcon!, color: AppColorSwatch.primaryColor)
            : null,
      ),
      content: Text(
        message,
        style: Theme.of(
          context,
        ).textTheme.bodyMedium!.copyWith(color: AppColorSwatch.black),
        textAlign: TextAlign.center,
      ),
      actionsAlignment: MainAxisAlignment.spaceAround,
      actions: <Widget>[
        AlertButton(
          onTap: onTap,
          width: 152,
          color: AppColorSwatch.primaryColor,
          valueColor: AppColorSwatch.white,
          valueText: AppTextConstants.goToHome,
        ),
      ],
    );
  }
}
