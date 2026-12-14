const _months = [
  'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', //
  'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
];

/// A date in East Africa Time (UTC+3 all year, no daylight saving), like
/// `21 Sep 2026` (research R8). Built by hand so it needs no locale data
/// initialisation; the app is English-only.
String formatEat(DateTime t) {
  final eat = t.toUtc().add(const Duration(hours: 3));
  return '${eat.day} ${_months[eat.month - 1]} ${eat.year}';
}
