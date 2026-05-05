import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../core/utils/formatters.dart';

/// Niveles de tamaño de texto que afectan a toda la app.
enum TextSizeLevel { normal, large, extra }

extension TextSizeLevelX on TextSizeLevel {
  /// Factor aplicado al `MediaQuery.textScaler` global.
  double get scale {
    switch (this) {
      case TextSizeLevel.normal:
        return 1.0;
      case TextSizeLevel.large:
        return 1.15;
      case TextSizeLevel.extra:
        return 1.3;
    }
  }

  String get label {
    switch (this) {
      case TextSizeLevel.normal:
        return 'Normal';
      case TextSizeLevel.large:
        return 'Grande';
      case TextSizeLevel.extra:
        return 'Extra';
    }
  }
}

/// Modelo inmutable de las preferencias de usuario.
class SettingsState {
  const SettingsState({
    this.textSize = TextSizeLevel.normal,
    this.highContrast = false,
    this.unitSystem = UnitSystem.si,
    this.precision = 4,
    this.savedCalculations = 0,
    this.lastSyncIso,
  });

  final TextSizeLevel textSize;
  final bool highContrast;
  final UnitSystem unitSystem;
  final int precision; // 2..6
  final int savedCalculations;
  final String? lastSyncIso;

  SettingsState copyWith({
    TextSizeLevel? textSize,
    bool? highContrast,
    UnitSystem? unitSystem,
    int? precision,
    int? savedCalculations,
    String? lastSyncIso,
  }) {
    return SettingsState(
      textSize: textSize ?? this.textSize,
      highContrast: highContrast ?? this.highContrast,
      unitSystem: unitSystem ?? this.unitSystem,
      precision: precision ?? this.precision,
      savedCalculations: savedCalculations ?? this.savedCalculations,
      lastSyncIso: lastSyncIso ?? this.lastSyncIso,
    );
  }
}

/// SharedPreferences se inyecta como override desde main.dart.
final Provider<SharedPreferences> sharedPreferencesProvider =
    Provider<SharedPreferences>((Ref ref) {
  throw UnimplementedError('Override sharedPreferencesProvider en main()');
});

class SettingsController extends StateNotifier<SettingsState> {
  SettingsController(this._prefs) : super(_load(_prefs));

  final SharedPreferences _prefs;

  static const String _kTextSize = 'settings.textSize';
  static const String _kHighContrast = 'settings.highContrast';
  static const String _kUnits = 'settings.units';
  static const String _kPrecision = 'settings.precision';
  static const String _kSaved = 'settings.savedCalculations';
  static const String _kLastSync = 'settings.lastSync';

  static SettingsState _load(SharedPreferences p) {
    return SettingsState(
      textSize: TextSizeLevel.values[
          (p.getInt(_kTextSize) ?? 0).clamp(0, TextSizeLevel.values.length - 1)],
      highContrast: p.getBool(_kHighContrast) ?? false,
      unitSystem: UnitSystem.values[
          (p.getInt(_kUnits) ?? 0).clamp(0, UnitSystem.values.length - 1)],
      precision: (p.getInt(_kPrecision) ?? 4).clamp(2, 6),
      savedCalculations: p.getInt(_kSaved) ?? 0,
      lastSyncIso: p.getString(_kLastSync),
    );
  }

  void setTextSize(TextSizeLevel v) {
    state = state.copyWith(textSize: v);
  }

  void setHighContrast(bool v) {
    state = state.copyWith(highContrast: v);
  }

  void setUnitSystem(UnitSystem v) {
    state = state.copyWith(unitSystem: v);
  }

  void setPrecision(int v) {
    state = state.copyWith(precision: v.clamp(2, 6));
  }

  void incrementSavedCalculations() {
    state = state.copyWith(savedCalculations: state.savedCalculations + 1);
  }

  /// Persiste el estado actual y registra `lastSync`.
  Future<void> save() async {
    final String sync = DateTime.now().toIso8601String();
    state = state.copyWith(lastSyncIso: sync);

    await _prefs.setInt(_kTextSize, state.textSize.index);
    await _prefs.setBool(_kHighContrast, state.highContrast);
    await _prefs.setInt(_kUnits, state.unitSystem.index);
    await _prefs.setInt(_kPrecision, state.precision);
    await _prefs.setInt(_kSaved, state.savedCalculations);
    await _prefs.setString(_kLastSync, sync);
  }
}

final StateNotifierProvider<SettingsController, SettingsState>
    settingsControllerProvider =
    StateNotifierProvider<SettingsController, SettingsState>(
  (Ref ref) => SettingsController(ref.watch(sharedPreferencesProvider)),
);
