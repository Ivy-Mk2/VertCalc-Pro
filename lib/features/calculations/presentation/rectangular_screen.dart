import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/utils/validators.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/app_input.dart';
import '../../../core/widgets/page_header.dart';
import '../../../core/widgets/result_card.dart';
import '../../../core/widgets/segmented_selector.dart';
import '../../../core/widgets/stepper_header.dart';
import '../../reports/domain/report_model.dart';
import '../../reports/presentation/report_screen.dart';
import '../../settings/application/settings_controller.dart';
import '../domain/calculation_result.dart';
import '../domain/hydraulic_calculator.dart';
import 'widgets/calc_actions_row.dart';

class RectangularScreen extends ConsumerStatefulWidget {
  const RectangularScreen({super.key});

  @override
  ConsumerState<RectangularScreen> createState() => _RectangularScreenState();
}

class _RectangularScreenState extends ConsumerState<RectangularScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _h = TextEditingController(text: '0.150');
  final TextEditingController _l = TextEditingController(text: '0.030');
  final TextEditingController _b = TextEditingController(text: '0.230');
  final TextEditingController _p = TextEditingController(text: '0.080');
  final TextEditingController _n = TextEditingController(text: '0');
  final TextEditingController _cd = TextEditingController(text: '0.62');
  final TextEditingController _qIn = TextEditingController();

  RectangularType _type = RectangularType.withoutContractions;
  CalculationTarget _target = CalculationTarget.flow;
  CalculationResult? _result;

  @override
  void dispose() {
    _h.dispose();
    _l.dispose();
    _b.dispose();
    _p.dispose();
    _n.dispose();
    _cd.dispose();
    _qIn.dispose();
    super.dispose();
  }

  void _clear() {
    _h.text = '0.150';
    _l.text = '0.030';
    _b.text = '0.230';
    _p.text = '0.080';
    _n.text = '0';
    _cd.text = '0.62';
    _qIn.clear();
    setState(() => _result = null);
  }

  void _calculate() {
    if (!_formKey.currentState!.validate()) return;

    final SettingsState s = ref.read(settingsControllerProvider);
    final UnitSystem unit = s.unitSystem;
    final int dp = s.precision;
    final HydraulicCalculator calc = const HydraulicCalculator();

    final double cd = double.parse(_cd.text.replaceAll(',', '.'));
    final double lUser = double.parse(_l.text.replaceAll(',', '.'));
    final int n = int.parse(_n.text);
    final double l = UnitConverter.lengthFromUserToSi(lUser, unit);

    HydraulicComputation computation;
    String label;
    String unitText;
    double displayValue;

    if (_target == CalculationTarget.flow) {
      final double hUser = double.parse(_h.text.replaceAll(',', '.'));
      final double h = UnitConverter.lengthFromUserToSi(hUser, unit);
      computation = calc.rectangularFlow(cd: cd, l: l, h: h, n: n);
      displayValue = UnitConverter.flowFromSiToUser(computation.value, unit);
      label = 'Caudal calculado';
      unitText = unit.flowUnit;
    } else {
      final double qUser = double.parse(_qIn.text.replaceAll(',', '.'));
      final double q = UnitConverter.flowFromUserToSi(qUser, unit);
      computation = calc.rectangularHead(cd: cd, l: l, q: q, n: n);
      displayValue = UnitConverter.lengthFromSiToUser(computation.value, unit);
      label = 'Carga calculada';
      unitText = unit.lengthUnit;
    }

    final List<MapEntry<String, String>> breakdown = <MapEntry<String, String>>[
      MapEntry(
        'Longitud efectiva Le',
        NumberFmt.fixed(
          UnitConverter.lengthFromSiToUser(
            computation.intermediates['Le']!,
            unit,
          ),
          dp,
        ),
      ),
      MapEntry('√(2g)', NumberFmt.fixed(computation.intermediates['sqrt(2g)']!, 4)),
      MapEntry(
        'H^(3/2)',
        NumberFmt.fixed(computation.intermediates['H^(3/2)']!, 5),
      ),
    ];

    setState(() {
      _result = CalculationResult(
        target: _target,
        value: displayValue,
        unit: unitText,
        label: label,
        breakdown: breakdown,
      );
    });
  }

  void _openReport() {
    if (_result == null) return;
    final SettingsState s = ref.read(settingsControllerProvider);
    final int dp = s.precision;
    ref.read(settingsControllerProvider.notifier).incrementSavedCalculations();

    final ReportModel r = ReportModel(
      calculationType: 'Vertedero rectangular',
      timestamp: DateTime.now(),
      formula: 'Q = (2/3) · Cd · Le · √(2g) · H^(3/2);  Le = L − 0.1·n·H',
      inputs: <MapEntry<String, String>>[
        MapEntry('Tipo', _type.label),
        MapEntry('H', '${_h.text} ${s.unitSystem.lengthUnit}'),
        MapEntry('L', '${_l.text} ${s.unitSystem.lengthUnit}'),
        MapEntry('B', '${_b.text} ${s.unitSystem.lengthUnit}'),
        MapEntry('P', '${_p.text} ${s.unitSystem.lengthUnit}'),
        MapEntry('n', _n.text),
        MapEntry('Cd', _cd.text),
        if (_target == CalculationTarget.head)
          MapEntry('Q objetivo', '${_qIn.text} ${s.unitSystem.flowUnit}'),
      ],
      resultLabel: _result!.label,
      resultValue: NumberFmt.fixed(_result!.value, dp),
      resultUnit: _result!.unit,
      breakdown: _result!.breakdown,
      unitSystem: s.unitSystem == UnitSystem.si ? 'SI' : 'US',
      precision: dp,
    );

    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (BuildContext _) => ReportScreen(report: r),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final SettingsState s = ref.watch(settingsControllerProvider);
    final String lengthUnit = s.unitSystem.lengthUnit;
    final String flowUnit = s.unitSystem.flowUnit;
    final bool withContractions = _type == RectangularType.withContractions;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
            children: <Widget>[
              PageHeader(
                title: 'Vertedero Rectangular',
                formula: 'Q = ⅔·Cd·L·√(2g)·H^(3/2)',
                onBack: () => context.go('/'),
              ),
              StepperHeader(currentStep: _result != null ? 2 : 0),
              const SizedBox(height: 14),
              AppCard(
                title: 'Datos de entrada',
                child: Column(
                  children: <Widget>[
                    _TypeSelector(
                      value: _type,
                      onChanged: (RectangularType v) {
                        setState(() {
                          _type = v;
                          if (v == RectangularType.withoutContractions) {
                            _n.text = '0';
                          } else {
                            _n.text = '2';
                          }
                        });
                      },
                    ),
                    const SizedBox(height: 12),
                    _DoubleColumn(
                      left: AppInput(
                        label: 'Carga H',
                        controller: _h,
                        suffix: lengthUnit,
                        validator: (String? v) =>
                            Validators.positiveNumber(v, label: 'H'),
                        inputFormatters: NumberFmt.decimalFormatters(),
                      ),
                      right: AppInput(
                        label: 'Cresta L',
                        controller: _l,
                        suffix: lengthUnit,
                        validator: (String? v) =>
                            Validators.positiveNumber(v, label: 'L'),
                        inputFormatters: NumberFmt.decimalFormatters(),
                      ),
                    ),
                    const SizedBox(height: 8),
                    _DoubleColumn(
                      left: AppInput(
                        label: 'Ancho canal B',
                        controller: _b,
                        suffix: lengthUnit,
                        validator: (String? v) =>
                            Validators.positiveNumber(v, label: 'B'),
                        inputFormatters: NumberFmt.decimalFormatters(),
                      ),
                      right: AppInput(
                        label: 'Altura P',
                        controller: _p,
                        suffix: lengthUnit,
                        validator: (String? v) =>
                            Validators.positiveNumber(v, label: 'P'),
                        inputFormatters: NumberFmt.decimalFormatters(),
                      ),
                    ),
                    const SizedBox(height: 8),
                    _DoubleColumn(
                      left: AppInput(
                        label: 'Contracciones n',
                        controller: _n,
                        readOnly: !withContractions,
                        validator: (String? v) =>
                            Validators.nonNegativeInt(v, label: 'n'),
                        inputFormatters: NumberFmt.integerFormatters(),
                      ),
                      right: AppInput(
                        label: 'Coeficiente Cd',
                        controller: _cd,
                        validator: Validators.coefficient,
                        inputFormatters: NumberFmt.decimalFormatters(),
                      ),
                    ),
                  ],
                ),
              ),
              AppCard(
                title: '¿Qué deseas calcular?',
                child: Column(
                  children: <Widget>[
                    SegmentedSelector<CalculationTarget>(
                      value: _target,
                      onChanged: (CalculationTarget v) =>
                          setState(() => _target = v),
                      options: const <SegmentedOption<CalculationTarget>>[
                        SegmentedOption<CalculationTarget>(
                          value: CalculationTarget.flow,
                          label: 'Caudal (Q)',
                        ),
                        SegmentedOption<CalculationTarget>(
                          value: CalculationTarget.head,
                          label: 'Carga (H)',
                        ),
                      ],
                    ),
                    if (_target == CalculationTarget.head) ...<Widget>[
                      const SizedBox(height: 12),
                      AppInput(
                        label: 'Caudal Q objetivo',
                        controller: _qIn,
                        suffix: flowUnit,
                        hint: '0.0021',
                        validator: (String? v) =>
                            Validators.positiveNumber(v, label: 'Q'),
                        inputFormatters: NumberFmt.decimalFormatters(),
                      ),
                    ],
                  ],
                ),
              ),
              AppButton(
                label: 'Calcular',
                icon: Icons.grid_view_rounded,
                expand: true,
                onPressed: _calculate,
              ),
              const SizedBox(height: 12),
              if (_result != null)
                ResultCard(
                  label: _result!.label,
                  value: NumberFmt.fixed(_result!.value, s.precision),
                  unit: _result!.unit,
                  breakdown: _result!.breakdown
                      .map((MapEntry<String, String> e) =>
                          ResultBreakdown(e.key, e.value))
                      .toList(),
                ),
              const SizedBox(height: 12),
              CalcActionsRow(
                onClear: _clear,
                onReport: _result == null ? null : _openReport,
                onBack: () => context.go('/'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _TypeSelector extends StatelessWidget {
  const _TypeSelector({required this.value, required this.onChanged});
  final RectangularType value;
  final ValueChanged<RectangularType> onChanged;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Padding(
          padding: const EdgeInsets.only(bottom: 6, left: 2),
          child: Text('Tipo de vertedero', style: AppTextStyles.label),
        ),
        Container(
          decoration: BoxDecoration(
            color: AppColors.surface2,
            borderRadius: BorderRadius.circular(12),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: DropdownButton<RectangularType>(
            value: value,
            isExpanded: true,
            underline: const SizedBox.shrink(),
            icon: const Icon(Icons.keyboard_arrow_down_rounded,
                color: AppColors.muted),
            style: AppTextStyles.body.copyWith(color: AppColors.ink),
            dropdownColor: AppColors.surface,
            borderRadius: BorderRadius.circular(12),
            items: RectangularType.values
                .map((RectangularType t) => DropdownMenuItem<RectangularType>(
                      value: t,
                      child: Text(t.label),
                    ))
                .toList(),
            onChanged: (RectangularType? v) {
              if (v != null) onChanged(v);
            },
          ),
        ),
      ],
    );
  }
}

class _DoubleColumn extends StatelessWidget {
  const _DoubleColumn({required this.left, required this.right});
  final Widget left;
  final Widget right;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Expanded(child: left),
        const SizedBox(width: 10),
        Expanded(child: right),
      ],
    );
  }
}

