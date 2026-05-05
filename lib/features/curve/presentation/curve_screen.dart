import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/utils/validators.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/app_input.dart';
import '../../../core/widgets/formula_chip.dart';
import '../../../core/widgets/page_header.dart';
import '../../../core/widgets/result_card.dart';
import '../../../core/widgets/segmented_selector.dart';
import '../../../core/widgets/stepper_header.dart';
import '../../settings/application/settings_controller.dart';
import '../domain/curve_fit_service.dart';
import '../domain/curve_point.dart';
import 'widgets/hq_chart.dart';

enum _LookupMode { qFromH, hFromQ }

class CurveScreen extends ConsumerStatefulWidget {
  const CurveScreen({super.key, this.embedded = false});

  /// Cuando es `true`, omite el botón de regresar (caso bottom-nav).
  final bool embedded;

  @override
  ConsumerState<CurveScreen> createState() => _CurveScreenState();
}

class _CurveScreenState extends ConsumerState<CurveScreen> {
  final TextEditingController _hCtrl = TextEditingController();
  final TextEditingController _qCtrl = TextEditingController();
  final TextEditingController _lookupCtrl = TextEditingController(text: '0.015');
  final GlobalKey<FormState> _addKey = GlobalKey<FormState>();

  final List<CurvePoint> _points = <CurvePoint>[
    const CurvePoint(h: 0.050, q: 0.0030),
    const CurvePoint(h: 0.100, q: 0.0100),
    const CurvePoint(h: 0.150, q: 0.0220),
    const CurvePoint(h: 0.200, q: 0.0380),
  ];

  PowerFit? _fit;
  String? _fitError;
  _LookupMode _mode = _LookupMode.hFromQ;
  String? _lookupResult;
  String? _lookupUnit;
  String? _lookupLabel;

  @override
  void initState() {
    super.initState();
    _refit();
  }

  @override
  void dispose() {
    _hCtrl.dispose();
    _qCtrl.dispose();
    _lookupCtrl.dispose();
    super.dispose();
  }

  void _refit() {
    try {
      final List<CurvePoint> sorted =
          const CurveFitService().sortedByH(_points);
      _fit = const CurveFitService().fit(sorted);
      _fitError = null;
    } on CurveFitException catch (e) {
      _fit = null;
      _fitError = e.message;
    }
  }

  void _addPoint() {
    if (!_addKey.currentState!.validate()) return;
    final SettingsState s = ref.read(settingsControllerProvider);
    final UnitSystem unit = s.unitSystem;
    final double hUser = double.parse(_hCtrl.text.replaceAll(',', '.'));
    final double qUser = double.parse(_qCtrl.text.replaceAll(',', '.'));
    final double h = UnitConverter.lengthFromUserToSi(hUser, unit);
    final double q = UnitConverter.flowFromUserToSi(qUser, unit);
    setState(() {
      _points.add(CurvePoint(h: h, q: q));
      _points.sort((CurvePoint a, CurvePoint b) => a.h.compareTo(b.h));
      _hCtrl.clear();
      _qCtrl.clear();
      _refit();
    });
  }

  void _removePoint(int index) {
    setState(() {
      _points.removeAt(index);
      _refit();
    });
  }

  void _runLookup() {
    if (_fit == null) return;
    final SettingsState s = ref.read(settingsControllerProvider);
    final UnitSystem unit = s.unitSystem;
    final double? input =
        double.tryParse(_lookupCtrl.text.trim().replaceAll(',', '.'));
    if (input == null || input <= 0) {
      setState(() {
        _lookupResult = null;
        _lookupLabel = 'Ingresa un valor positivo';
      });
      return;
    }
    if (_mode == _LookupMode.hFromQ) {
      final double q = UnitConverter.flowFromUserToSi(input, unit);
      final double h = _fit!.hForQ(q);
      setState(() {
        _lookupResult =
            NumberFmt.fixed(UnitConverter.lengthFromSiToUser(h, unit), s.precision);
        _lookupUnit = unit.lengthUnit;
        _lookupLabel = 'H interpolado';
      });
    } else {
      final double h = UnitConverter.lengthFromUserToSi(input, unit);
      final double q = _fit!.q(h);
      setState(() {
        _lookupResult =
            NumberFmt.fixed(UnitConverter.flowFromSiToUser(q, unit), s.precision);
        _lookupUnit = unit.flowUnit;
        _lookupLabel = 'Q interpolado';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final SettingsState s = ref.watch(settingsControllerProvider);
    final UnitSystem unit = s.unitSystem;
    final int dp = s.precision;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
          children: <Widget>[
            PageHeader(
              title: 'Curva H vs Q',
              formula: 'Q = a · H^n  (ajuste potencial)',
              onBack: widget.embedded
                  ? () {}
                  : () => Navigator.of(context).maybePop(),
            ),
            StepperHeader(currentStep: _fit != null ? 2 : 1),
            const SizedBox(height: 14),

            // Ingreso de puntos
            AppCard(
              title: 'Ingreso de puntos',
              child: Form(
                key: _addKey,
                child: Column(
                  children: <Widget>[
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Expanded(
                          child: AppInput(
                            label: 'H',
                            controller: _hCtrl,
                            suffix: unit.lengthUnit,
                            hint: '0.150',
                            inputFormatters: NumberFmt.decimalFormatters(),
                            validator: (String? v) =>
                                Validators.positiveNumber(v, label: 'H'),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: AppInput(
                            label: 'Q',
                            controller: _qCtrl,
                            suffix: unit.flowUnit,
                            hint: '0.022',
                            inputFormatters: NumberFmt.decimalFormatters(),
                            validator: (String? v) =>
                                Validators.positiveNumber(v, label: 'Q'),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    AppButton(
                      label: 'Agregar punto',
                      icon: Icons.add_rounded,
                      expand: true,
                      onPressed: _addPoint,
                    ),
                    const SizedBox(height: 12),
                    Align(
                      alignment: Alignment.centerLeft,
                      child: Text(
                        'PUNTOS (${_points.length})',
                        style: AppTextStyles.eyebrow,
                      ),
                    ),
                    const SizedBox(height: 6),
                    if (_points.isEmpty)
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        child: Text(
                          'Aún no hay puntos. Agrega al menos 2.',
                          style: AppTextStyles.hint,
                        ),
                      )
                    else
                      ..._points.asMap().entries.map(
                            (MapEntry<int, CurvePoint> e) => _PointRow(
                              index: e.key + 1,
                              point: e.value,
                              unit: unit,
                              decimals: dp,
                              onDelete: () => _removePoint(e.key),
                            ),
                          ),
                  ],
                ),
              ),
            ),

            // Gráfica
            AppCard(
              title: 'Gráfica',
              titleTrailing:
                  _fit != null ? FormulaChip(_fit!.prettyEquation()) : null,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  HQChart(points: _points, fit: _fit),
                  if (_fitError != null) ...<Widget>[
                    const SizedBox(height: 8),
                    Text(
                      _fitError!,
                      style: AppTextStyles.hint
                          .copyWith(color: AppColors.danger),
                    ),
                  ],
                  if (_fit != null) ...<Widget>[
                    const SizedBox(height: 8),
                    Text(
                      'R² = ${_fit!.r2.toStringAsFixed(4)}',
                      style: AppTextStyles.hint,
                    ),
                  ],
                ],
              ),
            ),

            // Búsqueda en la curva
            AppCard(
              title: 'Búsqueda en la curva',
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  SegmentedSelector<_LookupMode>(
                    value: _mode,
                    onChanged: (_LookupMode v) {
                      setState(() {
                        _mode = v;
                        _lookupResult = null;
                      });
                    },
                    options: const <SegmentedOption<_LookupMode>>[
                      SegmentedOption<_LookupMode>(
                        value: _LookupMode.hFromQ,
                        label: 'Q → H',
                      ),
                      SegmentedOption<_LookupMode>(
                        value: _LookupMode.qFromH,
                        label: 'H → Q',
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: <Widget>[
                      Expanded(
                        child: AppInput(
                          label: _mode == _LookupMode.hFromQ
                              ? 'Dado Q'
                              : 'Dada H',
                          controller: _lookupCtrl,
                          suffix: _mode == _LookupMode.hFromQ
                              ? unit.flowUnit
                              : unit.lengthUnit,
                          inputFormatters: NumberFmt.decimalFormatters(),
                        ),
                      ),
                      const SizedBox(width: 8),
                      AppButton(
                        label: 'Buscar',
                        icon: Icons.search_rounded,
                        style: AppButtonStyle.ghost,
                        onPressed: _fit == null ? null : _runLookup,
                      ),
                    ],
                  ),
                  if (_lookupResult != null) ...<Widget>[
                    const SizedBox(height: 12),
                    ResultCard(
                      label: _lookupLabel ?? '',
                      value: _lookupResult!,
                      unit: _lookupUnit ?? '',
                      compact: true,
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PointRow extends StatelessWidget {
  const _PointRow({
    required this.index,
    required this.point,
    required this.unit,
    required this.decimals,
    required this.onDelete,
  });

  final int index;
  final CurvePoint point;
  final UnitSystem unit;
  final int decimals;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final double hUser = UnitConverter.lengthFromSiToUser(point.h, unit);
    final double qUser = UnitConverter.flowFromSiToUser(point.q, unit);
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 3),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
      decoration: BoxDecoration(
        color: AppColors.surface2,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        children: <Widget>[
          Container(
            width: 22,
            height: 22,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: AppColors.surface,
              border: Border.all(color: AppColors.border),
              shape: BoxShape.circle,
            ),
            child: Text(
              '$index',
              style: AppTextStyles.hint.copyWith(
                color: AppColors.muted,
                fontSize: 9.5,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Row(
              children: <Widget>[
                Expanded(
                  child: Text(
                    'H = ${NumberFmt.fixed(hUser, decimals)} ${unit.lengthUnit}',
                    style: AppTextStyles.valueSmall.copyWith(fontSize: 11.5),
                  ),
                ),
                Expanded(
                  child: Text(
                    'Q = ${NumberFmt.fixed(qUser, decimals)} ${unit.flowUnit}',
                    style: AppTextStyles.valueSmall.copyWith(fontSize: 11.5),
                  ),
                ),
              ],
            ),
          ),
          IconButton(
            onPressed: onDelete,
            icon: const Icon(Icons.delete_outline_rounded,
                size: 18, color: AppColors.muted),
            visualDensity: VisualDensity.compact,
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(minWidth: 30, minHeight: 30),
          ),
        ],
      ),
    );
  }
}
