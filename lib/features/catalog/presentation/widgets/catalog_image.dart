import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

import '../../../../app/theme.dart';

/// A catalog image from the disk cache (FR-021, research R6). Loading, a
/// failed download and a missing URL all show the brand placeholder. The
/// decoded size is capped at the laid-out width so memory stays small.
class CatalogImage extends StatelessWidget {
  const CatalogImage({super.key, required this.url, this.fit = BoxFit.cover});

  final String? url;
  final BoxFit fit;

  @override
  Widget build(BuildContext context) {
    final url = this.url;
    if (url == null || url.isEmpty) return const CatalogImagePlaceholder();
    return LayoutBuilder(
      builder: (context, constraints) {
        final dpr = MediaQuery.devicePixelRatioOf(context);
        final width = constraints.hasBoundedWidth
            ? (constraints.maxWidth * dpr).round()
            : null;
        return CachedNetworkImage(
          imageUrl: url,
          fit: fit,
          width: constraints.hasBoundedWidth ? constraints.maxWidth : null,
          height: constraints.hasBoundedHeight ? constraints.maxHeight : null,
          memCacheWidth: width,
          placeholder: (_, _) => const CatalogImagePlaceholder(),
          errorWidget: (_, _, _) => const CatalogImagePlaceholder(),
        );
      },
    );
  }
}

/// A navy-tinted box with a shopping bag: the image placeholder.
class CatalogImagePlaceholder extends StatelessWidget {
  const CatalogImagePlaceholder({super.key});

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    return ExcludeSemantics(
      child: ColoredBox(
        color: BrandColors.navy900.withValues(alpha: dark ? 0.35 : 0.08),
        child: Center(
          child: Icon(
            Icons.shopping_bag_outlined,
            size: 32,
            color: dark ? BrandColors.teal300 : BrandColors.navy700,
          ),
        ),
      ),
    );
  }
}
