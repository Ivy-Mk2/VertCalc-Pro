import 'package:flutter/services.dart';
import 'package:intl/intl.dart';

import 'constants.dart';

/// Sistema de unidades soportado por la app.
enum UnitSystem { si, us }

extension UnitSystemX on UnitSystem {
  String get lengthUnit => this == UnitSystem.si ? 'm' : 'ft';
  String get flowUnit => this == UnitSystem.si ? 'm³/s' : 'cfs';
}

/// Conversión de longitud (interno SI ↔ vista US).
class UnitConverter {
  const UnitConverter._();

  static double lengthFromSiToUser(double meters, UnitSystem system) {
    return system == UnitSystem.si ? meters : meters * AppConstants.mToFt;
  }

  static double lengthFromUserToSi(double value, UnitSystem system) {
    return system == UnitSystem.si ? value : value / AppConstants.mToFt;
  }

  static double flowFromSiToUser(double m3s, UnitSystem system) {
    return system == UnitSystem.si ? m3s : m3s * AppConstants.m3sToCfs;
  }

  static double flowFromUserToSi(double value, UnitSystem system) {
    return system == UnitSystem.si ? value : value / AppConstants.m3sToCfs;
  }
}

/// Formato numérico estable, respetando precisión configurable.
class NumberFmt {
  NumberFmt._();

  static String fixed(double value, int decimals) {
    if (value.isNaN || value.isInfinite) return '—';
    final NumberFormat f = NumberFormat.decimalPatternDigits(
      locale: 'es',
      decimalDigits: decimals,
    );
    return f.format(value);
  }

  /// Limita la entrada a un decimal con punto o coma.
  static List<TextInputFormatter> decimalFormatters() {
    return <TextInputFormatter>[
      FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]')),
      _SingleSeparatorFormatter(),
    ];
  }

  static List<TextInputFormatter> integerFormatters() {
    return <TextInputFormatter>[
      FilteringTextInputFormatter.digitsOnly,
    ];
  }
}

class _SingleSeparatorFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final String text = newValue.text.replaceAll(',', '.');
    if ('.'.allMatches(text).length > 1) {
      return oldValue;
    }
    return newValue.copyWith(
      text: text,
      selection: TextSelection.collapsed(offset: text.length),
    );
  }
}
