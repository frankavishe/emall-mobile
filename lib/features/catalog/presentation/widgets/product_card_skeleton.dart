import 'package:flutter/material.dart';

import '../../../../core/widgets/skeleton.dart';

/// The loading shape of a [ProductCard].
class ProductCardSkeleton extends StatelessWidget {
  const ProductCardSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return const Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AspectRatio(aspectRatio: 1, child: SkeletonBox()),
        SizedBox(height: 10),
        SkeletonBox(height: 14),
        SizedBox(height: 6),
        FractionallySizedBox(
          alignment: Alignment.centerLeft,
          widthFactor: 0.5,
          child: SkeletonBox(height: 14),
        ),
        SizedBox(height: 6),
        FractionallySizedBox(
          alignment: Alignment.centerLeft,
          widthFactor: 0.7,
          child: SkeletonBox(height: 12),
        ),
      ],
    );
  }
}
