import 'package:flutter/material.dart';

class ScanQRBox extends StatelessWidget {
  final Widget child;
  const ScanQRBox({super.key, this.child = const SizedBox()});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 340,
      width: double.maxFinite,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24.0),
      ),
      child: ClipRRect(
        borderRadius: BorderRadiusGeometry.circular(24.0),
        child: child,
      ),
    );
  }
}
