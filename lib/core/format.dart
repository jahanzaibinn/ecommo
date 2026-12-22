/// Price display helpers for Resha. Currency: PKR (Rs.).
abstract final class Money {
  static const String symbol = 'Rs.';
  static const String tbd = 'Price TBD';

  /// Formats a price. Null becomes "Price TBD".
  static String format(double? price) {
    if (price == null) return tbd;
    final bool isWhole = price == price.roundToDouble();
    final String fixed = isWhole ? price.toStringAsFixed(0) : price.toStringAsFixed(2);
    final List<String> parts = fixed.split('.');
    final String grouped = _group(parts.first);
    if (parts.length > 1) return '$symbol $grouped.${parts[1]}';
    return '$symbol $grouped';
  }

  /// Parses text from an admin price field. Returns null for empty or bad text.
  static double? tryParse(String raw) {
    final String cleaned = raw
        .replaceAll(',', '')
        .replaceAll(symbol, '')
        .replaceAll(' ', '')
        .trim();
    if (cleaned.isEmpty || cleaned.startsWith('-')) return null;
    return double.tryParse(cleaned);
  }

  static String _group(String digits) {
    final StringBuffer buffer = StringBuffer();
    for (int i = 0; i < digits.length; i++) {
      if (i > 0 && (digits.length - i) % 3 == 0) buffer.write(',');
      buffer.write(digits[i]);
    }
    return buffer.toString();
  }
}
