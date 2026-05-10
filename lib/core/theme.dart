import 'package:flutter/material.dart';

abstract class R {
  static const Color darkPink   = Color(0xFFCC2060);
  static const Color magenta    = Color(0xFFAA3AAA);
  static const Color deepPurple = Color(0xFF5A1FAA);
  static const Color surface    = Color(0xFF0E0C16);
  static const Color cardBg     = Color(0xFF1A1628);
  static const Color onSurface  = Color(0xFFF0EAFF);
  static const Color subtle     = Color(0xFF7A6FA0);
  static const Color accent     = Color(0xFFE040FB);

  static const LinearGradient brandGradient = LinearGradient(
    colors: [darkPink, magenta, deepPurple],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient cardGradient = LinearGradient(
    colors: [Color(0xFF221A3A), Color(0xFF150F28)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient spinGradient = LinearGradient(
    colors: [darkPink, deepPurple],
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
  );

  static const LinearGradient shimmer = LinearGradient(
    colors: [Color(0xFF2A1F40), Color(0xFF3D2860), Color(0xFF2A1F40)],
    stops: [0.0, 0.5, 1.0],
  );

  static const TextStyle headline = TextStyle(
    fontSize: 26, fontWeight: FontWeight.w800, color: onSurface, letterSpacing: -0.5,
  );
  static const TextStyle title = TextStyle(
    fontSize: 18, fontWeight: FontWeight.w800, color: onSurface,
  );
  static const TextStyle body = TextStyle(
    fontSize: 14, fontWeight: FontWeight.w400, color: onSurface,
  );
  static const TextStyle bodyBold = TextStyle(
    fontSize: 14, fontWeight: FontWeight.w700, color: onSurface,
  );
  static const TextStyle caption = TextStyle(
    fontSize: 12, fontWeight: FontWeight.w400, color: subtle,
  );
  static const TextStyle captionBold = TextStyle(
    fontSize: 12, fontWeight: FontWeight.w700, color: subtle,
  );

  static const double radiusSm = 8;
  static const double radiusMd = 16;
  static const double radiusLg = 24;
  static const BorderRadius cardRadius = BorderRadius.all(Radius.circular(radiusMd));

  static BoxDecoration cardDecoration = BoxDecoration(
    gradient: cardGradient,
    borderRadius: cardRadius,
    border: Border.all(color: const Color(0xFF2E2450), width: 1),
  );
}
