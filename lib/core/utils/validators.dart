/// Validadores reutilizables para los formularios de cálculo.
/// Devuelven `null` cuando el valor es válido, o un mensaje amigable.
class Validators {
  const Validators._();

  static String? required(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Campo requerido';
    }
    return null;
  }

  /// Número decimal positivo (mayor que cero).
  static String? positiveNumber(String? value, {String label = 'Valor'}) {
    final String? r = required(value);
    if (r != null) return r;
    final double? n = _parse(value!);
    if (n == null) return 'Ingresa un número válido';
    if (n <= 0) return '$label debe ser mayor que 0';
    return null;
  }

  /// Número decimal no negativo (≥ 0). Útil para n (contracciones).
  static String? nonNegative(String? value, {String label = 'Valor'}) {
    final String? r = required(value);
    if (r != null) return r;
    final double? n = _parse(value!);
    if (n == null) return 'Ingresa un número válido';
    if (n < 0) return '$label no puede ser negativo';
    return null;
  }

  /// Entero ≥ 0.
  static String? nonNegativeInt(String? value, {String label = 'Valor'}) {
    final String? r = required(value);
    if (r != null) return r;
    final int? n = int.tryParse(value!.trim());
    if (n == null) return 'Ingresa un entero válido';
    if (n < 0) return '$label no puede ser negativo';
    return null;
  }

  /// Coeficiente de descarga típicamente entre 0 y 1.
  static String? coefficient(String? value) {
    final String? r = required(value);
    if (r != null) return r;
    final double? n = _parse(value!);
    if (n == null) return 'Ingresa un número válido';
    if (n <= 0 || n > 1.5) return 'Cd fuera de rango (0 – 1.5)';
    return null;
  }

  static double? _parse(String value) {
    return double.tryParse(value.trim().replaceAll(',', '.'));
  }
}
