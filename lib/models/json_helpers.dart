/// Safe readers for values that come from JSON or Supabase rows.
///
/// Each reader never throws. A missing or malformed value returns a fallback.
library;

/// Reads a trimmed string. Returns [fallback] for null or empty values.
String readString(Object? value, {String fallback = ''}) {
  if (value == null) return fallback;
  final String text = value.toString().trim();
  return text.isEmpty ? fallback : text;
}

/// Reads a nullable string. Returns null for null or empty values.
String? readNullableString(Object? value) {
  if (value == null) return null;
  final String text = value.toString().trim();
  return text.isEmpty ? null : text;
}

/// Reads an int from an int, a num, or a numeric string.
int readInt(Object? value, {int fallback = 0}) {
  if (value is int) return value;
  if (value is num) return value.toInt();
  return int.tryParse(value?.toString().trim() ?? '') ?? fallback;
}

/// Reads a nullable double from a num or a numeric string.
double? readNullableDouble(Object? value) {
  if (value == null) return null;
  if (value is num) return value.toDouble();
  final String text = value.toString().trim();
  if (text.isEmpty) return null;
  return double.tryParse(text);
}

/// Reads a bool from a bool, a num, or common text values.
bool readBool(Object? value, {bool fallback = false}) {
  if (value is bool) return value;
  if (value is num) return value != 0;
  final String text = (value?.toString() ?? '').trim().toLowerCase();
  if (text == 'true' || text == 't' || text == '1' || text == 'yes') {
    return true;
  }
  if (text == 'false' || text == 'f' || text == '0' || text == 'no') {
    return false;
  }
  return fallback;
}
