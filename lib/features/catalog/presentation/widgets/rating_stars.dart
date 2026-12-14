import 'package:flutter/material.dart';

/// A star, the average to 1 decimal place and, when given, the review count:
/// "★ 4.5 (2)". Read as "Rated 4.5 out of 5".
class RatingStars extends StatelessWidget {
  const RatingStars({super.key, required this.rating, this.count, this.size});

  final double rating;
  final int? count;
  final double? size;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final value = rating.toStringAsFixed(1);
    final reviews =
        count == null ? '' : ', $count ${count == 1 ? 'review' : 'reviews'}';
    final style = size == null
        ? theme.textTheme.bodySmall
        : theme.textTheme.bodySmall?.copyWith(fontSize: size);
    return Semantics(
      label: 'Rated $value out of 5$reviews',
      excludeSemantics: true,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.star_rounded,
            size: (size ?? 14) + 2,
            color: const Color(0xFFF59E0B),
          ),
          const SizedBox(width: 2),
          Text(value, style: style?.copyWith(fontWeight: FontWeight.w600)),
          if (count != null) ...[
            const SizedBox(width: 2),
            Text('($count)', style: style),
          ],
        ],
      ),
    );
  }
}
