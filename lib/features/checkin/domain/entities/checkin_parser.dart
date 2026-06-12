class CheckinParser {
  static double? parseMixedNumeric(dynamic value) {
    if (value == null) return null;
    if (value is num) return value.toDouble();
    if (value is String) {
      final sanitized = value.trim().replaceAll(',', '.');
      if (sanitized.isEmpty) return null;
      final parsed = double.tryParse(sanitized);
      if (parsed == null) {
        throw FormatException('Invalid numeric string: $value');
      }
      return parsed;
    }
    throw FormatException(
        'Unsupported type for numeric parsing: ${value.runtimeType}');
  }

  static String formatNumeric(double? value, String localeCode) {
    if (value == null) return '';

    final isInt = value == value.roundToDouble();
    final formattedVal =
        isInt ? value.toInt().toString() : value.toStringAsFixed(1);
    if (localeCode.toLowerCase() == 'de') {
      return formattedVal.replaceAll('.', ',');
    }
    return formattedVal;
  }
}
