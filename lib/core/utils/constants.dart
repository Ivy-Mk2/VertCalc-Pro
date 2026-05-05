/// Constantes físicas y de diseño usadas en cálculos hidráulicos.
class AppConstants {
  const AppConstants._();

  /// Aceleración de la gravedad (m/s²).
  static const double g = 9.81;

  /// Constante del vertedero Cipolletti (Q = 1.859 · b · H^(3/2), unidades SI).
  static const double cipollettiK = 1.859;

  /// Cd típico para vertederos triangulares (V-notch).
  static const double triangularCd = 0.58;

  /// Cd referencial para vertederos rectangulares (Francis).
  static const double rectangularCd = 0.62;

  /// Conversiones SI ↔ US.
  static const double mToFt = 3.28084;
  static const double m3sToCfs = 35.3146667;

  /// Versión visible en Ajustes.
  static const String appVersion = '2.0.1';
}
