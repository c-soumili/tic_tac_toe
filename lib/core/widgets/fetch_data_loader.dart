import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:tic_tac_toe/app/theme.dart';

class FetchDataLoader extends StatelessWidget {
  final double? height, width;
  const FetchDataLoader({super.key, this.height, this.width});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: height ?? double.maxFinite,
      width: width ?? double.maxFinite,
      child: BackdropFilter(
        filter: ImageFilter.blur(),
        child: Container(
          height: double.maxFinite,
          width: double.maxFinite,
          decoration: BoxDecoration(
            color: Colors.black38,
            borderRadius: (height != null && width != null)
                ? BorderRadius.circular(24.0)
                : null,
          ),
          child: Center(
            child: CircularProgressIndicator(
              color: AppColorSwatch.secondaryColor,
            ),
          ),
        ),
      ),
    );
  }
}
