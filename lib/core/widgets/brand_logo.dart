import 'package:flutter/material.dart';

/// The MangiMall logo, using the light variant on dark backgrounds.
class BrandLogo extends StatelessWidget {
  const BrandLogo({super.key, this.height = 56});

  final double height;

  static const darkAsset = 'assets/brand/mangimall-logo.png';
  static const lightAsset = 'assets/brand/mangimall-logo-light.png';

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Image.asset(
      isDark ? lightAsset : darkAsset,
      height: height,
      semanticLabel: 'MangiMall',
      errorBuilder: (_, _, _) => SizedBox(
        height: height,
        child: const Center(child: Text('MangiMall')),
      ),
    );
  }
}
