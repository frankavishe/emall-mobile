import 'package:flutter/material.dart';

/// MangiMall brand palette (research R13, from the web `globals.css`).
abstract final class BrandColors {
  static const navy900 = Color(0xFF0F2A4A);
  static const navy800 = Color(0xFF16344F);
  static const navy700 = Color(0xFF24476B);
  static const teal400 = Color(0xFF2DD4BF);
  static const teal300 = Color(0xFF5EEAD4);
  static const teal100 = Color(0xFFCCFBF1);
  static const canvas = Color(0xFFF3F4F6);
  static const ink = Color(0xFF0F172A);

  static const pending = Color(0xFFF59E0B);
  static const approved = Color(0xFF22C55E);
  static const rejected = Color(0xFFEF4444);
}

abstract final class AppRadii {
  static const double control = 12;
  static const double card = 20;
}

/// Status colors for shop/order chips, read with
/// `Theme.of(context).extension<StatusColors>()!`.
@immutable
class StatusColors extends ThemeExtension<StatusColors> {
  const StatusColors({
    required this.pending,
    required this.approved,
    required this.rejected,
  });

  final Color pending;
  final Color approved;
  final Color rejected;

  static const brand = StatusColors(
    pending: BrandColors.pending,
    approved: BrandColors.approved,
    rejected: BrandColors.rejected,
  );

  @override
  StatusColors copyWith({Color? pending, Color? approved, Color? rejected}) =>
      StatusColors(
        pending: pending ?? this.pending,
        approved: approved ?? this.approved,
        rejected: rejected ?? this.rejected,
      );

  @override
  StatusColors lerp(StatusColors? other, double t) {
    if (other == null) return this;
    return StatusColors(
      pending: Color.lerp(pending, other.pending, t)!,
      approved: Color.lerp(approved, other.approved, t)!,
      rejected: Color.lerp(rejected, other.rejected, t)!,
    );
  }
}

abstract final class AppTheme {
  static ThemeData get light => _build(
        ColorScheme.fromSeed(
          seedColor: BrandColors.navy900,
          brightness: Brightness.light,
        ).copyWith(
          primary: BrandColors.navy900,
          onPrimary: Colors.white,
          secondary: BrandColors.teal400,
          onSecondary: BrandColors.ink,
          secondaryContainer: BrandColors.teal100,
          surface: Colors.white,
          onSurface: BrandColors.ink,
          error: BrandColors.rejected,
        ),
        scaffold: BrandColors.canvas,
      );

  static ThemeData get dark => _build(
        ColorScheme.fromSeed(
          seedColor: BrandColors.navy900,
          brightness: Brightness.dark,
        ).copyWith(
          primary: BrandColors.teal400,
          onPrimary: BrandColors.ink,
          secondary: BrandColors.teal300,
          onSecondary: BrandColors.ink,
          surface: BrandColors.navy800,
          onSurface: Colors.white,
          error: BrandColors.rejected,
        ),
        scaffold: BrandColors.navy900,
      );

  static ThemeData _build(ColorScheme scheme, {required Color scaffold}) {
    final controlShape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(AppRadii.control),
    );
    const minSize = Size(64, 48);
    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: scaffold,
      extensions: const [StatusColors.brand],
      appBarTheme: AppBarTheme(
        backgroundColor: scaffold,
        foregroundColor: scheme.onSurface,
        elevation: 0,
        scrolledUnderElevation: 0,
      ),
      cardTheme: CardThemeData(
        color: scheme.surface,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadii.card),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: scheme.surface,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadii.control),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(shape: controlShape, minimumSize: minSize),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style:
            ElevatedButton.styleFrom(shape: controlShape, minimumSize: minSize),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style:
            OutlinedButton.styleFrom(shape: controlShape, minimumSize: minSize),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(shape: controlShape),
      ),
    );
  }
}
