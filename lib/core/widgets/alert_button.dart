import 'package:flutter/material.dart';
import 'package:tic_tac_toe/app/theme.dart';

class AlertButton extends StatelessWidget {
  final String valueText;
  final Color? color, valueColor;
  final double? width;
  final VoidCallback? onTap;
  const AlertButton({
    super.key,
    required this.valueText,
    this.color,
    this.valueColor,
    this.width,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.all(8),
        height: 37,
        width: width ?? 97,
        decoration: BoxDecoration(
          color: color ?? AppColorSwatch.white,
          borderRadius: BorderRadius.circular(24),
        ),
        child: Center(
          child: Text(
            valueText,
            style: Theme.of(context).textTheme.bodyMedium!.copyWith(
              color: valueColor ?? AppColorSwatch.black,
            ),
          ),
        ),
      ),
    );
  }
}
