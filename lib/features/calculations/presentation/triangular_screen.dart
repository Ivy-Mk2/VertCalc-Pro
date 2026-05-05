import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/utils/constants.dart';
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

class TriangularScreen extends ConsumerStatefulWidget {
  const TriangularScreen({super.key});

  @override
  ConsumerState<TriangularScreen> createState() => _TriangularScreenState();
}

class _TriangularScreenState extends ConsumerState<TriangularScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _h = TextEditingController(text: '0.150');
  final TextEditingController _qIn = TextEditingController();

  static const List<int> _angles = <int>[30, 45, 60, 90, 120];
  int _theta = 90;
  CalculationTarget _target = CalculationTarget.flow;
  CalculationResult? _result;

  @override
  void dispose() {
    _h.dispose();
    _qIn.dispose();
    super.dispose();
  }

  double get _m => HydraulicCalculator.m(_theta.toDouble());

  void _clear() {
    _h.text = '0.150';
    _qIn.clear();
    setState(() {
      _theta = 90;
      _result = null;
    });
  }

  void _calculate() {
    if (!_formKey.currentState!.validate()) return;

    final SettingsState s = ref.read(settingsControllerProvider);
    final UnitSystem unit = s.unitSystem;
    final HydraulicCalculator calc = const HydraulicCalculator();
    const double cd = AppConstants.triangularCd;

    HydraulicComputation computation;
    String label;
    String unitText;
    double display;

    if (_target == CalculationTarget.flow) {
      final double hUser = double.parse(_h.text.replaceAll(',', '.'));
      final double h = UnitConverter.lengthFromUserToSi(hUser, unit);
      computation = calc.triangularFlow(
        cd: cd,
        thetaDegrees: _theta.toDouble(),
        h: h,
      );
      display = UnitConverter.flowFromSiToUser(computation.value, unit);
      label = 'Caudal calculado';
      unitText = unit.flowUnit;
    } else {
      final double qUser = double.parse(_qIn.text.replaceAll(',', '.'));
      final double q = UnitConverter.flowFromUserToSi(qUser, unit);
      computation = calc.triangularHead(
        cd: cd,
        thetaDegrees: _theta.toDouble(),
        q: q,
      );
      display = UnitConverter.lengthFromSiToUser(computation.value, unit);
      label = 'Carga calculada';
      unitText = unit.lengthUnit;
    }

    setState(() {
      _result = CalculationResult(
        target: _target,
        value: display,
        unit: unitText,
        label: label,
        breakdown: <MapEntry<String, String>>[
          MapEntry(
            'm = tan(θ/2)',
            NumberFmt.fixed(computation.intermediates['m']!, 4),
          ),
          MapEntry(
            'Cd (asumido)',
            NumberFmt.fixed(computation.intermediates['Cd']!, 2),
          ),
          MapEntry(
            'H^(5/2)',
            NumberFmt.fixed(computation.intermediates['H^(5/2)']!, 6),
          ),
        ],
      );
    });
  }

  void _openReport() {
    if (_result == null) return;
    final SettingsState s = ref.read(settingsControllerProvider);
    final int dp = s.precision;
    ref.read(settingsControllerProvider.notifier).incrementSavedCalculations();

    final ReportModel r = ReportModel(
      calculationType: 'Vertedero triangular (V-notch)',
      timestamp: DateTime.now(),
      formula: 'Q = (8/15) · Cd · √(2g) · tan(θ/2) · H^(5/2)',
      inputs: <MapEntry<String, String>>[
        MapEntry('Ángulo θ', '$_theta°'),
        MapEntry('m = tan(θ/2)', NumberFmt.fixed(_m, 4)),
        MapEntry('Cd (asumido)',
            NumberFmt.fixed(AppConstants.triangularCd, 2)),
        MapEntry('H', '${_h.text} ${s.unitSystem.lengthUnit}'),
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

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
            children: <Widget>[
              PageHeader(
                title: 'Vertedero Triangular',
                formula: 'Q = (8/15)·Cd·√(2g)·tan(θ/2)·H^(5/2)',
                onBack: () => context.go('/'),
              ),
              StepperHeader(currentStep: _result != null ? 2 : 0),
              const SizedBox(height: 14),
              AppCard(
                title: 'Datos de entrada',
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Padding(
                      padding: const EdgeInsets.only(bottom: 6, left: 2),
                      child: Text('Ángulo θ', style: AppTextStyles.label),
                    ),
                    Container(
                      decoration: BoxDecoration(
                        color: AppColors.surface2,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      child: DropdownButton<int>(
                        value: _theta,
                        isExpanded: true,
                        underline: const SizedBox.shrink(),
                        icon: const Icon(Icons.keyboard_arrow_down_rounded,
                            color: AppColors.muted),
                        style: AppTextStyles.body.copyWith(color: AppColors.ink),
                        dropdownColor: AppColors.surface,
                        items: _angles
                            .map((int a) => DropdownMenuItem<int>(
                                  value: a,
                                  child: Text(
                                    a == 90 ? '90° (estándar)' : '$a°',
                                  ),
                                ))
                            .toList(),
                        onChanged: (int? v) {
                          if (v != null) setState(() => _theta = v);
                        },
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.only(top: 4, left: 2),
                      child: Text(
                        'Vertedero de pared delgada, sección triangular (V-notch).',
                        style: AppTextStyles.hint,
                      ),
                    ),
                    const SizedBox(height: 12),
                    AppInput(
                      label: 'Carga sobre vertedero H',
                      controller: _h,
                      suffix: lengthUnit,
                      validator: (String? v) =>
                          Validators.positiveNumber(v, label: 'H'),
                      inputFormatters: NumberFmt.decimalFormatters(),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Expanded(
                          child: AppInput(
                            label: 'Dato m (auto)',
                            value: NumberFmt.fixed(_m, 4),
                            computed: true,
                            helper: 'tan(θ/2)',
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: AppInput(
                            label: 'Coeficiente Cd (auto)',
                            value: NumberFmt.fixed(
                              AppConstants.triangularCd,
                              2,
                            ),
                            computed: true,
                            helper: 'típico 0.58',
                          ),
                        ),
                      ],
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
                        hint: '0.0075',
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
