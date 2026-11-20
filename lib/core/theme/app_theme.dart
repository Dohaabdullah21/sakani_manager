// GetX 4 uses the Flutter SDK's Material types for its navigator and themes.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';

class AppTheme {
  static const navy = Color(0xff202332),
      sand = Color(0xffbc9876),
      slate = Color(0xff434e60),
      mist = Color(0xff8b9a9f);
  static ThemeData make(bool dark) {
    final scheme =
        ColorScheme.fromSeed(
          seedColor: sand,
          brightness: dark ? Brightness.dark : Brightness.light,
        ).copyWith(
          surface: dark ? slate : Colors.white,
          primary: dark ? sand : const Color(0xff775635),
        );
    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: dark ? navy : const Color(0xfff6f4ef),
      appBarTheme: const AppBarTheme(
        backgroundColor: Colors.transparent,
        scrolledUnderElevation: 0,
      ),
      inputDecorationTheme: const InputDecorationTheme(
        border: OutlineInputBorder(),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: sand,
          foregroundColor: navy,
          padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 15),
        ),
      ),
    );
  }
}
