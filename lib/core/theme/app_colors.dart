import 'package:flutter/material.dart';

/// Paleta de la app, alineada al mockup del producto.
/// Mantener una sola fuente de verdad evita derivar tonos duplicados en widgets.
class AppColors {
  const AppColors._();

  // Fondo y superficies
  static const Color background = Color(0xFFF6F7FB);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color surface2 = Color(0xFFF1F3F9);
  static const Color border = Color(0xFFE5E8F0);
  static const Color borderStrong = Color(0xFFD5DAE6);

  // Texto
  static const Color ink = Color(0xFF0F1626);
  static const Color ink2 = Color(0xFF3B455C);
  static const Color muted = Color(0xFF6B7590);
  static const Color muted2 = Color(0xFF8892A8);

  // Primario (azul)
  static const Color primary = Color(0xFF2F56FF);
  static const Color primary600 = Color(0xFF2446E0);
  static const Color primary50 = Color(0xFFEEF2FF);
  static const Color primary100 = Color(0xFFDBE3FF);

  // Éxito
  static const Color success = Color(0xFF138A5A);
  static const Color success600 = Color(0xFF0F7249);
  static const Color success50 = Color(0xFFE5F6EE);
  static const Color successBorder = Color(0xFFBFE8D2);

  // Peligro
  static const Color danger = Color(0xFFC5313A);
  static const Color danger50 = Color(0xFFFDECEE);

  // Hero (degradado oscuro de la portada / cabecera)
  static const Color heroFrom = Color(0xFF3A67FF);
  static const Color heroVia = Color(0xFF1B2D7A);
  static const Color heroTo = Color(0xFF0C1640);

  /// Variante de alto contraste: oscurece textos y refuerza bordes.
  /// Devuelve un map para inyectarse desde el Theme cuando esté activo.
  static AppColorsHighContrast highContrast() => const AppColorsHighContrast();
}

class AppColorsHighContrast {
  const AppColorsHighContrast();

  Color get ink => const Color(0xFF000000);
  Color get ink2 => const Color(0xFF111827);
  Color get muted => const Color(0xFF374151);
  Color get muted2 => const Color(0xFF4B5563);
  Color get border => const Color(0xFF111827);
  Color get borderStrong => const Color(0xFF000000);
  Color get primary => const Color(0xFF1E40AF);
}
