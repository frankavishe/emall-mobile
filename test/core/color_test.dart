import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mangimall_mobile/core/format/color.dart';

void main() {
  test('parses #RRGGBB and RRGGBB', () {
    expect(parseHexColor('#0f2a4a'), const Color(0xFF0F2A4A));
    expect(parseHexColor('0F2A4A'), const Color(0xFF0F2A4A));
  });

  test('rejects anything else', () {
    for (final v in ['', null, '#12345', 'red', '#0f2a4aff']) {
      expect(parseHexColor(v), isNull, reason: '$v');
    }
  });

  test('readableOn picks white on dark and black on light', () {
    expect(readableOn(const Color(0xFF0F2A4A)), Colors.white);
    expect(readableOn(const Color(0xFFFFF59D)), Colors.black);
  });
}
