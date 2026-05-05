import 'dart:math' as math;

import 'curve_point.dart';

/// Resultado del ajuste potencial Q = a · H^n por mínimos cuadrados log-log.
class PowerFit {
  const PowerFit({required this.a, required this.n, required this.r2});

  final double a;
  final double n;
  final double r2;

  /// Q estimado para una H dada.
  double q(double h) => a * math.pow(h, n).toDouble();

  /// H estimado para un Q dado.
  double hForQ(double q) => math.pow(q / a, 1 / n).toDouble();

  String prettyEquation([int decimals = 3]) {
    return 'Q = ${a.toStringAsFixed(decimals)}·H^${n.toStringAsFixed(2)}';
  }
}

/// Excepciones de dominio para mensajes amigables.
class CurveFitException implements Exception {
  const CurveFitException(this.message);
  final String message;
  @override
  String toString() => message;
}

/// Servicio puro: ajusta y consulta la curva potencial.
class CurveFitService {
  const CurveFitService();

  /// Ajusta log Q = log a + n · log H sobre [points].
  PowerFit fit(List<CurvePoint> points) {
    if (points.length < 2) {
      throw const CurveFitException('Se requieren al menos 2 puntos');
    }
    for (final CurvePoint p in points) {
      if (p.h <= 0 || p.q <= 0) {
        throw const CurveFitException(
          'Todos los valores H y Q deben ser positivos',
        );
      }
    }

    final List<double> xs = points.map((CurvePoint p) => math.log(p.h)).toList();
    final List<double> ys = points.map((CurvePoint p) => math.log(p.q)).toList();
    final int n = xs.length;
    final double sx = xs.fold<double>(0, (double s, double x) => s + x);
    final double sy = ys.fold<double>(0, (double s, double y) => s + y);
    double sxy = 0, sxx = 0;
    for (int i = 0; i < n; i++) {
      sxy += xs[i] * ys[i];
      sxx += xs[i] * xs[i];
    }
    final double denom = n * sxx - sx * sx;
    if (denom.abs() < 1e-12) {
      throw const CurveFitException(
        'Puntos colineales en H (no se puede ajustar)',
      );
    }
    final double slope = (n * sxy - sx * sy) / denom; // n del modelo
    final double intercept = (sy - slope * sx) / n; // ln(a)
    final double a = math.exp(intercept);

    // R² en escala log
    final double meanY = sy / n;
    double ssTot = 0, ssRes = 0;
    for (int i = 0; i < n; i++) {
      ssTot += math.pow(ys[i] - meanY, 2);
      final double yhat = intercept + slope * xs[i];
      ssRes += math.pow(ys[i] - yhat, 2);
    }
    final double r2 = ssTot == 0 ? 1 : 1 - ssRes / ssTot;
    return PowerFit(a: a, n: slope, r2: r2);
  }

  /// Ordena por H ascendente sin mutar la lista de entrada.
  List<CurvePoint> sortedByH(List<CurvePoint> points) {
    final List<CurvePoint> copy = List<CurvePoint>.of(points);
    copy.sort((CurvePoint a, CurvePoint b) => a.h.compareTo(b.h));
    return copy;
  }
}
