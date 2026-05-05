import 'dart:math' as math;

import '../../../core/utils/constants.dart';

/// Tipo de vertedero rectangular: con o sin contracciones laterales.
enum RectangularType { withoutContractions, withContractions }

extension RectangularTypeX on RectangularType {
  String get label => this == RectangularType.withoutContractions
      ? 'Rectangular sin contracciones'
      : 'Rectangular con contracciones';
}

/// Encapsula el resultado bruto y los términos intermedios del cálculo.
class HydraulicComputation {
  const HydraulicComputation({
    required this.value,
    required this.intermediates,
  });

  /// Valor principal en unidades SI (m³/s para Q, m para H).
  final double value;

  /// Términos intermedios listos para mostrar (clave, valor numérico).
  final Map<String, double> intermediates;
}

/// Servicio puro: sin estado, sin Flutter. 100% testeable.
class HydraulicCalculator {
  const HydraulicCalculator();

  static double get sqrt2g => math.sqrt(2 * AppConstants.g);

  // ────────────────── RECTANGULAR ──────────────────

  /// Q = (2/3) · Cd · Le · √(2g) · H^(3/2),  Le = L − 0.1·n·H
  HydraulicComputation rectangularFlow({
    required double cd,
    required double l,
    required double h,
    required int n,
  }) {
    final double le = math.max(0, l - 0.1 * n * h);
    final double h32 = math.pow(h, 1.5).toDouble();
    final double q = (2 / 3) * cd * le * sqrt2g * h32;
    return HydraulicComputation(
      value: q,
      intermediates: <String, double>{
        'Le': le,
        'sqrt(2g)': sqrt2g,
        'H^(3/2)': h32,
      },
    );
  }

  /// Resuelve H dado Q. Si n = 0 hay solución cerrada; si n > 0 se itera.
  HydraulicComputation rectangularHead({
    required double cd,
    required double l,
    required double q,
    required int n,
  }) {
    double h;
    if (n == 0) {
      // Cerrada: H = (Q / ((2/3)·Cd·L·√(2g)))^(2/3)
      final double k = (2 / 3) * cd * l * sqrt2g;
      h = math.pow(q / k, 2 / 3).toDouble();
    } else {
      // Iteración de punto fijo: H_{k+1} = (Q / ((2/3)·Cd·Le(H_k)·√(2g)))^(2/3)
      h = math.pow(q / ((2 / 3) * cd * l * sqrt2g), 2 / 3).toDouble();
      for (int i = 0; i < 60; i++) {
        final double le = math.max(1e-9, l - 0.1 * n * h);
        final double newH =
            math.pow(q / ((2 / 3) * cd * le * sqrt2g), 2 / 3).toDouble();
        if ((newH - h).abs() < 1e-9) {
          h = newH;
          break;
        }
        h = newH;
      }
    }
    final double le = math.max(0, l - 0.1 * n * h);
    return HydraulicComputation(
      value: h,
      intermediates: <String, double>{
        'Le': le,
        'sqrt(2g)': sqrt2g,
        'H^(3/2)': math.pow(h, 1.5).toDouble(),
      },
    );
  }

  // ────────────────── TRIANGULAR ──────────────────

  /// m = tan(θ/2). θ se entrega en grados.
  static double m(double thetaDegrees) {
    return math.tan(thetaDegrees * math.pi / 360); // θ/2 en rad
  }

  /// Q = (8/15) · Cd · √(2g) · tan(θ/2) · H^(5/2)
  HydraulicComputation triangularFlow({
    required double cd,
    required double thetaDegrees,
    required double h,
  }) {
    final double mVal = m(thetaDegrees);
    final double h52 = math.pow(h, 2.5).toDouble();
    final double q = (8 / 15) * cd * sqrt2g * mVal * h52;
    return HydraulicComputation(
      value: q,
      intermediates: <String, double>{
        'm': mVal,
        'Cd': cd,
        'H^(5/2)': h52,
      },
    );
  }

  /// H = (Q / ((8/15)·Cd·√(2g)·m))^(2/5)
  HydraulicComputation triangularHead({
    required double cd,
    required double thetaDegrees,
    required double q,
  }) {
    final double mVal = m(thetaDegrees);
    final double k = (8 / 15) * cd * sqrt2g * mVal;
    final double h = math.pow(q / k, 2 / 5).toDouble();
    return HydraulicComputation(
      value: h,
      intermediates: <String, double>{
        'm': mVal,
        'Cd': cd,
        'H^(5/2)': math.pow(h, 2.5).toDouble(),
      },
    );
  }

  // ────────────────── TRAPEZOIDAL (Cipolletti) ──────────────────

  /// Q = 1.859 · b · H^(3/2)
  HydraulicComputation trapezoidalFlow({
    required double b,
    required double h,
  }) {
    final double h32 = math.pow(h, 1.5).toDouble();
    final double q = AppConstants.cipollettiK * b * h32;
    return HydraulicComputation(
      value: q,
      intermediates: <String, double>{
        'k_Cipolletti': AppConstants.cipollettiK,
        'b': b,
        'H^(3/2)': h32,
      },
    );
  }

  /// H = (Q / (1.859 · b))^(2/3)
  HydraulicComputation trapezoidalHead({
    required double b,
    required double q,
  }) {
    final double h =
        math.pow(q / (AppConstants.cipollettiK * b), 2 / 3).toDouble();
    return HydraulicComputation(
      value: h,
      intermediates: <String, double>{
        'k_Cipolletti': AppConstants.cipollettiK,
        'b': b,
        'H^(3/2)': math.pow(h, 1.5).toDouble(),
      },
    );
  }
}
