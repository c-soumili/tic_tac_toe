import 'package:flutter/material.dart';
import 'package:tic_tac_toe/app/theme.dart';

class PlayerLabel extends StatelessWidget {
  final String name;
  final Color? color;
  const PlayerLabel({
    super.key,
    required this.name,
    this.color = AppColorSwatch.black,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 154,
      child: Center(
        child: Text(
          name,
          style: Theme.of(context).textTheme.titleMedium!.copyWith(
            color: color ?? AppColorSwatch.black,
          ),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          textAlign: TextAlign.left,
        ),
      ),
    );
  }
}
