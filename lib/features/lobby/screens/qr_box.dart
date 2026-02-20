import 'package:flutter/material.dart';
import 'package:tic_tac_toe/app/theme.dart';

class QRBox extends StatelessWidget {
  final Widget? child;
  const QRBox({super.key, this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 340,
      width: double.maxFinite,
      decoration: BoxDecoration(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(24.0),
        border: Border.all(color: AppColorSwatch.primaryColor),
      ),
      child: Center(child: child),
    );
  }
}
