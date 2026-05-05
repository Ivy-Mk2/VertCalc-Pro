/// Par experimental de la curva H vs Q (en SI).
class CurvePoint {
  const CurvePoint({required this.h, required this.q});

  /// Carga sobre el vertedero (m).
  final double h;

  /// Caudal medido (m³/s).
  final double q;

  CurvePoint copyWith({double? h, double? q}) =>
      CurvePoint(h: h ?? this.h, q: q ?? this.q);

  @override
  String toString() => 'CurvePoint(h=$h, q=$q)';
}
