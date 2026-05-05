import 'package:intl/intl.dart';

import '../domain/report_model.dart';

/// Servicio de presentación de reportes. Aísla el formateo y deja la puerta
/// abierta a futuros exportadores (PDF, CSV) sin tocar las pantallas.
class ReportService {
  const ReportService();

  String formattedDate(ReportModel r) {
    final DateFormat f = DateFormat("d 'de' MMMM 'de' y · HH:mm", 'es');
    return f.format(r.timestamp);
  }

  /// Representación de texto plano del reporte (útil como base para PDF).
  String toPlainText(ReportModel r) {
    final StringBuffer sb = StringBuffer();
    sb.writeln('VertCalc Pro · Reporte');
    sb.writeln('==============================');
    sb.writeln('Tipo de cálculo: ${r.calculationType}');
    sb.writeln('Fecha: ${formattedDate(r)}');
    sb.writeln('Sistema de unidades: ${r.unitSystem}');
    sb.writeln('Precisión: ${r.precision} decimales');
    sb.writeln();
    sb.writeln('Fórmula:');
    sb.writeln('  ${r.formula}');
    sb.writeln();
    sb.writeln('Datos ingresados:');
    for (final MapEntry<String, String> i in r.inputs) {
      sb.writeln('  · ${i.key}: ${i.value}');
    }
    sb.writeln();
    sb.writeln('Resultado:');
    sb.writeln('  ${r.resultLabel}: ${r.resultValue} ${r.resultUnit}');
    if (r.breakdown.isNotEmpty) {
      sb.writeln();
      sb.writeln('Desglose intermedio:');
      for (final MapEntry<String, String> b in r.breakdown) {
        sb.writeln('  · ${b.key}: ${b.value}');
      }
    }
    return sb.toString();
  }
}
