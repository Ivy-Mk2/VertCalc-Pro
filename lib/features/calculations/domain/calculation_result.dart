/// Tipo de magnitud calculada.
enum CalculationTarget { flow, head }

/// Resultado de un cálculo hidráulico, con desglose intermedio.
class CalculationResult {
  const CalculationResult({
    required this.target,
    required this.value,
    required this.unit,
    required this.label,
    required this.breakdown,
  });

  final CalculationTarget target;

  /// Valor principal calculado en SI:
  /// - Si target == flow → m³/s
  /// - Si target == head → m
  final double value;

  /// Unidad textual (ya considerando el sistema mostrado al usuario).
  final String unit;

  /// Etiqueta humana (p. ej. "Caudal calculado", "Carga calculada").
  final String label;

  /// Cada par (etiqueta, valor formateado) usado para mostrar el desglose.
  final List<MapEntry<String, String>> breakdown;
}
