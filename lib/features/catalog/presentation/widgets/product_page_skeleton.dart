import 'package:flutter/material.dart';

import '../../../../core/widgets/skeleton.dart';

/// The product page while it loads (FR-020): the image square, then bars for
/// the name, price and description.
class ProductPageSkeleton extends StatelessWidget {
  const ProductPageSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return ListView(
      physics: const NeverScrollableScrollPhysics(),
      children: const [
        AspectRatio(aspectRatio: 1, child: SkeletonBox(radius: 0)),
        Padding(
          padding: EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SkeletonBox(height: 22, width: 260, radius: 6),
              SizedBox(height: 12),
              SkeletonBox(height: 26, width: 140, radius: 6),
              SizedBox(height: 20),
              SkeletonBox(height: 14, radius: 6),
              SizedBox(height: 8),
              SkeletonBox(height: 14, radius: 6),
              SizedBox(height: 8),
              SkeletonBox(height: 14, width: 200, radius: 6),
              SizedBox(height: 24),
              SkeletonBox(height: 56),
            ],
          ),
        ),
      ],
    );
  }
}
