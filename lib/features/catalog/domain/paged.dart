import 'package:freezed_annotation/freezed_annotation.dart';

part 'paged.freezed.dart';

/// The state of a paged list (data-model.md "Paged`<T>`"). [nextPage] is null
/// at the end of the list; [moreError] is a failed load-more.
@freezed
abstract class Paged<T> with _$Paged<T> {
  const Paged._();
  const factory Paged({
    required List<T> items,
    int? nextPage,
    @Default(0) int total,
    @Default(false) bool loadingMore,
    Object? moreError,
  }) = _Paged<T>;

  bool get hasMore => nextPage != null;
}
