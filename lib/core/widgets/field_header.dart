import 'package:flutter/material.dart';

class FieldHeader extends StatelessWidget {
  final String header;
  const FieldHeader({super.key, required this.header});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 8),
      child: Align(
        alignment: AlignmentGeometry.centerLeft,
        child: Text(header, style: Theme.of(context).textTheme.displayMedium),
      ),
    );
  }
}
