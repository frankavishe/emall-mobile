import 'package:intl/intl.dart';

final _tzs = NumberFormat('#,##0', 'en');

/// Whole Tanzanian shillings from the API's decimal string (`"12500.00"`) or
/// a number, rounded half up (research R8). Null when it isn't a number.
int? parseTzs(Object? amount) {
  final num? value = switch (amount) {
    num n => n,
    String s => num.tryParse(s.trim()),
    _ => null,
  };
  if (value == null || value.isNaN || value.isInfinite) return null;
  return (value + 0.5).floor();
}

/// `TZS 12,500`; `TZS —` for a missing or invalid amount (Constitution VI).
String formatTzs(Object? amount) {
  final value = parseTzs(amount);
  return value == null ? 'TZS —' : 'TZS ${_tzs.format(value)}';
}
