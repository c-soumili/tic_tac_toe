import 'package:flutter/material.dart';
import 'package:tic_tac_toe/app/theme.dart';

class PrimaryButton extends StatelessWidget {
  final double? width;
  final String valueText;
  final Color? color;
  final VoidCallback? onTap;
  const PrimaryButton({
    super.key,
    this.width,
    required this.valueText,
    this.color,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: EdgeInsets.all(8.0),
        height: 57.0,
        width: width ?? 184,
        padding: EdgeInsets.symmetric(horizontal: 24),
        decoration: BoxDecoration(
          color: color ?? AppColorSwatch.primaryButtonColor,
          borderRadius: BorderRadius.circular(24.0),
        ),
        child: Center(
          child: Text(
            valueText,
            style: Theme.of(context).textTheme.labelMedium,
          ),
        ),
      ),
    );
  }
}
