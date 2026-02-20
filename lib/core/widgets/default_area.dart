import 'package:flutter/material.dart';

class DefaultArea extends StatelessWidget {
  final Widget child;
  const DefaultArea({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Container(
        margin: EdgeInsets.all(42),
        height: double.maxFinite,
        width: double.maxFinite,
        child: child,
      ),
    );
  }
}
