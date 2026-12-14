import 'package:freezed_annotation/freezed_annotation.dart';

part 'review.freezed.dart';

/// A read-only product review. [comment] is null when the server sent an
/// empty string; [createdAt] is UTC and shown with `formatEat`.
@freezed
abstract class Review with _$Review {
  const factory Review({
    required int id,
    required String authorName,
    required int rating,
    String? comment,
    required DateTime createdAt,
  }) = _Review;
}
