import 'package:flutter/material.dart';
import 'neumorphism.dart';

class AppTheme {
  static ThemeData lightTheme() {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      scaffoldBackgroundColor: NeumorphismTheme.lightBackground,
      fontFamily: 'Vazirmatn',
      colorScheme: ColorScheme.light(
        primary: NeumorphismTheme.lightPrimary,
        secondary: NeumorphismTheme.lightAccent,
        surface: NeumorphismTheme.lightSurface,
        background: NeumorphismTheme.lightBackground,
      ),
      textTheme: const TextTheme(
        headlineLarge: TextStyle(
          fontSize: 28,
          fontWeight: FontWeight.bold,
          color: NeumorphismTheme.lightText,
          fontFamily: 'Vazirmatn',
        ),
        headlineMedium: TextStyle(
          fontSize: 22,
          fontWeight: FontWeight.bold,
          color: NeumorphismTheme.lightText,
          fontFamily: 'Vazirmatn',
        ),
        bodyLarge: TextStyle(
          fontSize: 16,
          color: NeumorphismTheme.lightText,
          fontFamily: 'Vazirmatn',
        ),
        bodyMedium: TextStyle(
          fontSize: 14,
          color: NeumorphismTheme.lightTextSecondary,
          fontFamily: 'Vazirmatn',
        ),
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: NeumorphismTheme.lightBackground,
        elevation: 0,
        centerTitle: true,
        titleTextStyle: TextStyle(
          fontSize: 20,
          fontWeight: FontWeight.bold,
          color: NeumorphismTheme.lightText,
          fontFamily: 'Vazirmatn',
        ),
        iconTheme: IconThemeData(color: NeumorphismTheme.lightText),
      ),
    );
  }

  static ThemeData darkTheme() {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      scaffoldBackgroundColor: NeumorphismTheme.darkBackground,
      fontFamily: 'Vazirmatn',
      colorScheme: ColorScheme.dark(
        primary: NeumorphismTheme.darkPrimary,
        secondary: NeumorphismTheme.darkAccent,
        surface: NeumorphismTheme.darkSurface,
        background: NeumorphismTheme.darkBackground,
      ),
      textTheme: const TextTheme(
        headlineLarge: TextStyle(
          fontSize: 28,
          fontWeight: FontWeight.bold,
          color: NeumorphismTheme.darkText,
          fontFamily: 'Vazirmatn',
        ),
        headlineMedium: TextStyle(
          fontSize: 22,
          fontWeight: FontWeight.bold,
          color: NeumorphismTheme.darkText,
          fontFamily: 'Vazirmatn',
        ),
        bodyLarge: TextStyle(
          fontSize: 16,
          color: NeumorphismTheme.darkText,
          fontFamily: 'Vazirmatn',
        ),
        bodyMedium: TextStyle(
          fontSize: 14,
          color: NeumorphismTheme.darkTextSecondary,
          fontFamily: 'Vazirmatn',
        ),
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: NeumorphismTheme.darkBackground,
        elevation: 0,
        centerTitle: true,
        titleTextStyle: TextStyle(
          fontSize: 20,
          fontWeight: FontWeight.bold,
          color: NeumorphismTheme.darkText,
          fontFamily: 'Vazirmatn',
        ),
        iconTheme: IconThemeData(color: NeumorphismTheme.darkText),
      ),
    );
  }
}