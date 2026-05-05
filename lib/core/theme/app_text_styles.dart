import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'app_colors.dart';

/// Tipografía centralizada. Inter como base; JetBrains Mono para cifras.
class AppTextStyles {
  const AppTextStyles._();

  static TextStyle _inter({
    required double size,
    FontWeight weight = FontWeight.w500,
    Color color = AppColors.ink,
    double letterSpacing = -0.1,
    double height = 1.25,
  }) =>
      GoogleFonts.inter(
        fontSize: size,
        fontWeight: weight,
        color: color,
        letterSpacing: letterSpacing,
        height: height,
      );

  static TextStyle _mono({
    required double size,
    FontWeight weight = FontWeight.w600,
    Color color = AppColors.ink,
  }) =>
      GoogleFonts.jetBrainsMono(
        fontSize: size,
        fontWeight: weight,
        color: color,
        letterSpacing: 0,
      );

  // Eyebrow / kicker (sección)
  static TextStyle eyebrow = _inter(
    size: 11,
    weight: FontWeight.w700,
    color: AppColors.muted,
    letterSpacing: 1.2,
  );

  // Títulos
  static TextStyle h1 = _inter(size: 26, weight: FontWeight.w800, letterSpacing: -0.6);
  static TextStyle h2 = _inter(size: 18, weight: FontWeight.w700, letterSpacing: -0.4);
  static TextStyle h3 = _inter(size: 15, weight: FontWeight.w700, letterSpacing: -0.3);

  // Cuerpos
  static TextStyle body = _inter(size: 14, weight: FontWeight.w500, color: AppColors.ink2);
  static TextStyle bodySmall = _inter(size: 12.5, weight: FontWeight.w500, color: AppColors.ink2);

  // Etiquetas
  static TextStyle label = _inter(size: 12, weight: FontWeight.w500, color: AppColors.ink2);
  static TextStyle hint = _inter(size: 11, weight: FontWeight.w500, color: AppColors.muted2);
  static TextStyle cardTitle = _inter(
    size: 11.5,
    weight: FontWeight.w600,
    color: AppColors.muted,
    letterSpacing: 0.8,
  );

  // Botón
  static TextStyle button = _inter(size: 14, weight: FontWeight.w600, color: AppColors.surface);

  // Tab bar
  static TextStyle tab = _inter(
    size: 10.5,
    weight: FontWeight.w600,
    color: AppColors.muted2,
    letterSpacing: 0.3,
  );

  // Mono para cifras de resultado y desgloses
  static TextStyle valueLarge = _mono(size: 28, weight: FontWeight.w700);
  static TextStyle valueMedium = _mono(size: 20, weight: FontWeight.w700);
  static TextStyle valueSmall = _mono(size: 13, weight: FontWeight.w600);
  static TextStyle formula = _mono(size: 11, weight: FontWeight.w500, color: AppColors.muted);
}
