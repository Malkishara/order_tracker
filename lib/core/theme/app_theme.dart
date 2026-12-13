import 'package:material_ui/material_ui.dart';

class AppTheme {
  static const _navy = Color(0xFF13243A);
  static const _blue = Color(0xFF3867D6);

  static ThemeData get light {
    final colorScheme = ColorScheme.fromSeed(
      seedColor: _blue,
      primary: _blue,
      surface: const Color(0xFFF7F8FC),
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: colorScheme.surface,
      appBarTheme: const AppBarTheme(
        backgroundColor: Color(0xFFF7F8FC),
        foregroundColor: _navy,
        centerTitle: false,
      ),
      cardTheme: CardThemeData(
        color: Colors.white,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: const BorderSide(color: Color(0xFFE9ECF2)),
        ),
      ),
    );
  }
}
