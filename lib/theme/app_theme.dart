import 'package:flutter/material.dart';

/// Shared purple accent used in both themes.
const Color kAppPrimary = Color(0xFF7C6CF0);

extension AppUi on BuildContext {
  bool get _dark => Theme.of(this).brightness == Brightness.dark;

  Color get appCard => _dark ? const Color(0xFF1E1E30) : Colors.white;
  Color get appBarBg => _dark ? const Color(0xFF1A1A2E) : const Color(0xFFEEF0F7);
  Color get appNavBar => appBarBg;
  Color get appScaffold => _dark ? const Color(0xFF13131F) : const Color(0xFFF4F4FA);
  Color get appInputFill => _dark ? const Color(0xFF13131F) : const Color(0xFFF5F5FA);
  Color get appBorder => _dark ? const Color(0xFF2A2A3D) : const Color(0xFFD0D4E0);

  Color get appTextPrimary => _dark ? Colors.white : const Color(0xFF1C1C2E);
  Color get appTextSecondary => _dark ? Colors.white70 : const Color(0xFF5C5C70);
  Color get appTextMuted => _dark ? Colors.white38 : const Color(0xFF8E8EA0);
  Color get appTextFaint => _dark ? Colors.white24 : const Color(0xFFB0B0C0);
}

class AppThemes {
  AppThemes._();

  static ThemeData get dark => ThemeData(
        useMaterial3: true,
        brightness: Brightness.dark,
        fontFamily: 'Roboto',
        scaffoldBackgroundColor: const Color(0xFF13131F),
        colorScheme: const ColorScheme.dark(
          primary: kAppPrimary,
          onPrimary: Colors.white,
          surface: Color(0xFF1E1E30),
          onSurface: Colors.white,
        ),
        appBarTheme: const AppBarTheme(
          centerTitle: false,
          elevation: 0,
          backgroundColor: Color(0xFF1A1A2E),
          foregroundColor: Colors.white,
        ),
        navigationBarTheme: NavigationBarThemeData(
          backgroundColor: const Color(0xFF1A1A2E),
          indicatorColor: kAppPrimary.withValues(alpha: 0.35),
          iconTheme: WidgetStateProperty.resolveWith((states) {
            if (states.contains(WidgetState.selected)) {
              return const IconThemeData(color: kAppPrimary);
            }
            return const IconThemeData(color: Colors.white54);
          }),
          labelTextStyle: WidgetStateProperty.resolveWith((states) {
            if (states.contains(WidgetState.selected)) {
              return const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: kAppPrimary);
            }
            return const TextStyle(fontSize: 12, color: Colors.white54);
          }),
        ),
      );

  static ThemeData get light => ThemeData(
        useMaterial3: true,
        brightness: Brightness.light,
        fontFamily: 'Roboto',
        scaffoldBackgroundColor: const Color(0xFFF4F4FA),
        colorScheme: const ColorScheme.light(
          primary: kAppPrimary,
          onPrimary: Colors.white,
          surface: Colors.white,
          onSurface: Color(0xFF1C1C2E),
        ),
        appBarTheme: const AppBarTheme(
          centerTitle: false,
          elevation: 0,
          backgroundColor: Color(0xFFEEF0F7),
          foregroundColor: Color(0xFF1C1C2E),
        ),
        navigationBarTheme: NavigationBarThemeData(
          backgroundColor: const Color(0xFFEEF0F7),
          indicatorColor: kAppPrimary.withValues(alpha: 0.22),
          iconTheme: WidgetStateProperty.resolveWith((states) {
            if (states.contains(WidgetState.selected)) {
              return const IconThemeData(color: kAppPrimary);
            }
            return const IconThemeData(color: Color(0xFF6B6B80));
          }),
          labelTextStyle: WidgetStateProperty.resolveWith((states) {
            if (states.contains(WidgetState.selected)) {
              return const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: kAppPrimary);
            }
            return const TextStyle(fontSize: 12, color: Color(0xFF6B6B80));
          }),
        ),
      );
}
