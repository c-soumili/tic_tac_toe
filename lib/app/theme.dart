import 'package:flutter/material.dart';

extension HexToColor on String {
  Color toColor() {
    String hexString = replaceAll("#", "");

    if (hexString.length == 6) {
      hexString = "FF$hexString";
      return Color(int.parse(hexString, radix: 16));
    }

    return Colors.transparent;
  }
}

abstract final class AppColorSwatch {
  static const Color white = Colors.white;
  static const Color black = Colors.black;
  static const Color success = Colors.green;
  static const Color failure = Colors.red;

  static Color backgroundShade = "E9D8A6".toColor();

  static Color primaryColor = "CA6702".toColor();
  static Color secondaryColor = "FBBC04".toColor();

  static Color primaryButtonColor = "CA6702".toColor();
  static Color quitColor = "C5221F".toColor();

  static Color player1Color = "CC0490".toColor();
  static Color player2Color = "0A9396".toColor();
}

class AppTheme {
  static ThemeData get theme {
    return ThemeData(
      scaffoldBackgroundColor: AppColorSwatch.backgroundShade,
      canvasColor: AppColorSwatch.backgroundShade,
      textTheme: TextTheme(
        titleLarge: TextStyle(
          color: AppColorSwatch.black,
          fontFamily: "HappyMonkey",
          fontSize: 48,
        ),
        titleMedium: TextStyle(
          color: AppColorSwatch.black,
          fontFamily: "HappyMonkey",
          fontSize: 36,
        ),
        titleSmall: TextStyle(
          color: AppColorSwatch.black,
          fontFamily: "HappyMonkey",
          fontSize: 28,
        ),
        displayLarge: TextStyle(
          color: AppColorSwatch.black,
          fontFamily: "HappyMonkey",
          fontSize: 24,
        ),
        displayMedium: TextStyle(
          color: AppColorSwatch.black,
          fontFamily: "HappyMonkey",
          fontSize: 12,
        ),
        labelMedium: TextStyle(
          color: AppColorSwatch.white,
          fontFamily: "HappyMonkey",
          fontSize: 12,
        ),
        bodyMedium: TextStyle(
          color: AppColorSwatch.primaryColor,
          fontFamily: "HappyMonkey",
          fontSize: 16,
        ),
        bodySmall: TextStyle(
          color: AppColorSwatch.primaryColor,
          fontFamily: "HappyMonkey",
          fontSize: 10,
        ),
      ),
    );
  }
}
