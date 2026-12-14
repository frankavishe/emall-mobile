import 'package:flutter_test/flutter_test.dart';
import 'package:mangimall_mobile/core/format/date.dart';

void main() {
  test('adds UTC+3 and can cross midnight', () {
    expect(formatEat(DateTime.utc(2026, 9, 20, 22, 30)), '21 Sep 2026');
    expect(formatEat(DateTime.utc(2026, 9, 20, 8)), '20 Sep 2026');
  });

  test('converts a local time to UTC first', () {
    final utc = DateTime.utc(2026, 9, 20, 22, 30);
    expect(formatEat(utc.toLocal()), '21 Sep 2026');
  });
}
