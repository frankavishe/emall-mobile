import 'package:flutter/material.dart';

final _hex = RegExp(r'^#?([0-9a-fA-F]{6})$');

/// A shop colour from `#RRGGBB` or `RRGGBB`; null for anything else
/// (research R9).
Color? parseHexColor(String? value) {
  final match = value == null ? null : _hex.firstMatch(value.trim());
  if (match == null) return null;
  return Color(0xFF000000 | int.parse(match.group(1)!, radix: 16));
}

/// White or black, whichever reads better on [bg].
Color readableOn(Color bg) =>
    ThemeData.estimateBrightnessForColor(bg) == Brightness.dark
        ? Colors.white
        : Colors.black;
