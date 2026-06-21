import 'package:flutter/material.dart';

class NeumorphismTheme {
  // Light Colors
  static const Color lightBackground = Color(0xFFE8EDF2);
  static const Color lightSurface = Color(0xFFE8EDF2);
  static const Color lightShadowDark = Color(0xFFC8D0DA);
  static const Color lightShadowLight = Color(0xFFFFFFFF);
  static const Color lightPrimary = Color(0xFF5B8AF0);
  static const Color lightAccent = Color(0xFF7C6FF7);
  static const Color lightText = Color(0xFF2D3748);
  static const Color lightTextSecondary = Color(0xFF718096);

  // Dark Colors
  static const Color darkBackground = Color(0xFF1E2330);
  static const Color darkSurface = Color(0xFF1E2330);
  static const Color darkShadowDark = Color(0xFF151922);
  static const Color darkShadowLight = Color(0xFF27304D);
  static const Color darkPrimary = Color(0xFF5B8AF0);
  static const Color darkAccent = Color(0xFF7C6FF7);
  static const Color darkText = Color(0xFFE2E8F0);
  static const Color darkTextSecondary = Color(0xFF94A3B8);

  static BoxDecoration neuBox({
    bool isDark = false,
    bool isPressed = false,
    double radius = 16,
    bool isCircle = false,
  }) {
    final bg = isDark ? darkBackground : lightBackground;
    final shadowDark = isDark ? darkShadowDark : lightShadowDark;
    final shadowLight = isDark ? darkShadowLight : lightShadowLight;

    return BoxDecoration(
      color: bg,
      borderRadius: isCircle ? null : BorderRadius.circular(radius),
      shape: isCircle ? BoxShape.circle : BoxShape.rectangle,
      boxShadow: isPressed
          ? [
        BoxShadow(
          color: shadowDark,
          offset: const Offset(2, 2),
          blurRadius: 5,
        ),
        BoxShadow(
          color: shadowLight,
          offset: const Offset(-2, -2),
          blurRadius: 5,
        ),
      ]
          : [
        BoxShadow(
          color: shadowDark,
          offset: const Offset(6, 6),
          blurRadius: 12,
        ),
        BoxShadow(
          color: shadowLight,
          offset: const Offset(-6, -6),
          blurRadius: 12,
        ),
      ],
    );
  }

  static BoxDecoration neuInner({
    bool isDark = false,
    double radius = 16,
  }) {
    final bg = isDark ? darkBackground : lightBackground;
    final shadowDark = isDark ? darkShadowDark : lightShadowDark;
    final shadowLight = isDark ? darkShadowLight : lightShadowLight;

    return BoxDecoration(
      color: bg,
      borderRadius: BorderRadius.circular(radius),
      boxShadow: [
        BoxShadow(
          color: shadowDark,
          offset: const Offset(3, 3),
          blurRadius: 6,
        ),
        BoxShadow(
          color: shadowLight,
          offset: const Offset(-3, -3),
          blurRadius: 6,
        ),
      ],
    );
  }
}