/// Reporte interno de un cálculo. Diseñado para representarse en pantalla
/// y, en el futuro, exportarse a PDF (la estructura ya separa metadatos,
/// inputs, fórmula y resultados).
class ReportModel {
  const ReportModel({
    required this.calculationType,
    required this.timestamp,
    required this.formula,
    required this.inputs,
    required this.resultLabel,
    required this.resultValue,
    required this.resultUnit,
    required this.breakdown,
    required this.unitSystem,
    required this.precision,
  });

  final String calculationType;
  final DateTime timestamp;
  final String formula;
  final List<MapEntry<String, String>> inputs;
  final String resultLabel;
  final String resultValue;
  final String resultUnit;
  final List<MapEntry<String, String>> breakdown;
  final String unitSystem; // 'SI' | 'US'
  final int precision;
}
