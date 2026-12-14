// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'product_query.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$ProductQuery {
  String? get q;
  String? get categorySlug;
  int? get minPrice;
  int? get maxPrice;
  int? get shopId;

  /// Create a copy of ProductQuery
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $ProductQueryCopyWith<ProductQuery> get copyWith =>
      _$ProductQueryCopyWithImpl<ProductQuery>(
          this as ProductQuery, _$identity);

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is ProductQuery &&
            (identical(other.q, q) || other.q == q) &&
            (identical(other.categorySlug, categorySlug) ||
                other.categorySlug == categorySlug) &&
            (identical(other.minPrice, minPrice) ||
                other.minPrice == minPrice) &&
            (identical(other.maxPrice, maxPrice) ||
                other.maxPrice == maxPrice) &&
            (identical(other.shopId, shopId) || other.shopId == shopId));
  }

  @override
  int get hashCode =>
      Object.hash(runtimeType, q, categorySlug, minPrice, maxPrice, shopId);

  @override
  String toString() {
    return 'ProductQuery(q: $q, categorySlug: $categorySlug, minPrice: $minPrice, maxPrice: $maxPrice, shopId: $shopId)';
  }
}

/// @nodoc
abstract mixin class $ProductQueryCopyWith<$Res> {
  factory $ProductQueryCopyWith(
          ProductQuery value, $Res Function(ProductQuery) _then) =
      _$ProductQueryCopyWithImpl;
  @useResult
  $Res call(
      {String? q,
      String? categorySlug,
      int? minPrice,
      int? maxPrice,
      int? shopId});
}

/// @nodoc
class _$ProductQueryCopyWithImpl<$Res> implements $ProductQueryCopyWith<$Res> {
  _$ProductQueryCopyWithImpl(this._self, this._then);

  final ProductQuery _self;
  final $Res Function(ProductQuery) _then;

  /// Create a copy of ProductQuery
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? q = freezed,
    Object? categorySlug = freezed,
    Object? minPrice = freezed,
    Object? maxPrice = freezed,
    Object? shopId = freezed,
  }) {
    return _then(ProductQuery(
      q: freezed == q
          ? _self.q
          : q // ignore: cast_nullable_to_non_nullable
              as String?,
      categorySlug: freezed == categorySlug
          ? _self.categorySlug
          : categorySlug // ignore: cast_nullable_to_non_nullable
              as String?,
      minPrice: freezed == minPrice
          ? _self.minPrice
          : minPrice // ignore: cast_nullable_to_non_nullable
              as int?,
      maxPrice: freezed == maxPrice
          ? _self.maxPrice
          : maxPrice // ignore: cast_nullable_to_non_nullable
              as int?,
      shopId: freezed == shopId
          ? _self.shopId
          : shopId // ignore: cast_nullable_to_non_nullable
              as int?,
    ));
  }
}

/// Adds pattern-matching-related methods to [ProductQuery].
extension ProductQueryPatterns on ProductQuery {
  /// A variant of `map` that fallback to returning `orElse`.
  ///
  /// It is equivalent to doing:
  /// ```dart
  /// switch (sealedClass) {
  ///   case final Subclass value:
  ///     return ...;
  ///   case _:
  ///     return orElse();
  /// }
  /// ```

  @optionalTypeArgs
  TResult maybeMap<TResult extends Object?>(
    TResult Function(_ProductQuery value)? $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _ProductQuery() when $default != null:
        return $default(_that);
      case _:
        return orElse();
    }
  }

  /// A `switch`-like method, using callbacks.
  ///
  /// Callbacks receives the raw object, upcasted.
  /// It is equivalent to doing:
  /// ```dart
  /// switch (sealedClass) {
  ///   case final Subclass value:
  ///     return ...;
  ///   case final Subclass2 value:
  ///     return ...;
  /// }
  /// ```

  @optionalTypeArgs
  TResult map<TResult extends Object?>(
    TResult Function(_ProductQuery value) $default,
  ) {
    final _that = this;
    switch (_that) {
      case _ProductQuery():
        return $default(_that);
      case _:
        throw StateError('Unexpected subclass');
    }
  }

  /// A variant of `map` that fallback to returning `null`.
  ///
  /// It is equivalent to doing:
  /// ```dart
  /// switch (sealedClass) {
  ///   case final Subclass value:
  ///     return ...;
  ///   case _:
  ///     return null;
  /// }
  /// ```

  @optionalTypeArgs
  TResult? mapOrNull<TResult extends Object?>(
    TResult? Function(_ProductQuery value)? $default,
  ) {
    final _that = this;
    switch (_that) {
      case _ProductQuery() when $default != null:
        return $default(_that);
      case _:
        return null;
    }
  }

  /// A variant of `when` that fallback to an `orElse` callback.
  ///
  /// It is equivalent to doing:
  /// ```dart
  /// switch (sealedClass) {
  ///   case Subclass(:final field):
  ///     return ...;
  ///   case _:
  ///     return orElse();
  /// }
  /// ```

  @optionalTypeArgs
  TResult maybeWhen<TResult extends Object?>(
    TResult Function(String? q, String? categorySlug, int? minPrice,
            int? maxPrice, int? shopId)?
        $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _ProductQuery() when $default != null:
        return $default(_that.q, _that.categorySlug, _that.minPrice,
            _that.maxPrice, _that.shopId);
      case _:
        return orElse();
    }
  }

  /// A `switch`-like method, using callbacks.
  ///
  /// As opposed to `map`, this offers destructuring.
  /// It is equivalent to doing:
  /// ```dart
  /// switch (sealedClass) {
  ///   case Subclass(:final field):
  ///     return ...;
  ///   case Subclass2(:final field2):
  ///     return ...;
  /// }
  /// ```

  @optionalTypeArgs
  TResult when<TResult extends Object?>(
    TResult Function(String? q, String? categorySlug, int? minPrice,
            int? maxPrice, int? shopId)
        $default,
  ) {
    final _that = this;
    switch (_that) {
      case _ProductQuery():
        return $default(_that.q, _that.categorySlug, _that.minPrice,
            _that.maxPrice, _that.shopId);
      case _:
        throw StateError('Unexpected subclass');
    }
  }

  /// A variant of `when` that fallback to returning `null`
  ///
  /// It is equivalent to doing:
  /// ```dart
  /// switch (sealedClass) {
  ///   case Subclass(:final field):
  ///     return ...;
  ///   case _:
  ///     return null;
  /// }
  /// ```

  @optionalTypeArgs
  TResult? whenOrNull<TResult extends Object?>(
    TResult? Function(String? q, String? categorySlug, int? minPrice,
            int? maxPrice, int? shopId)?
        $default,
  ) {
    final _that = this;
    switch (_that) {
      case _ProductQuery() when $default != null:
        return $default(_that.q, _that.categorySlug, _that.minPrice,
            _that.maxPrice, _that.shopId);
      case _:
        return null;
    }
  }
}

/// @nodoc

class _ProductQuery extends ProductQuery {
  const _ProductQuery(
      {this.q, this.categorySlug, this.minPrice, this.maxPrice, this.shopId})
      : super._();

  @override
  final String? q;
  @override
  final String? categorySlug;
  @override
  final int? minPrice;
  @override
  final int? maxPrice;
  @override
  final int? shopId;

  /// Create a copy of ProductQuery
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  _$ProductQueryCopyWith<_ProductQuery> get copyWith =>
      __$ProductQueryCopyWithImpl<_ProductQuery>(this, _$identity);

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _ProductQuery &&
            (identical(other.q, q) || other.q == q) &&
            (identical(other.categorySlug, categorySlug) ||
                other.categorySlug == categorySlug) &&
            (identical(other.minPrice, minPrice) ||
                other.minPrice == minPrice) &&
            (identical(other.maxPrice, maxPrice) ||
                other.maxPrice == maxPrice) &&
            (identical(other.shopId, shopId) || other.shopId == shopId));
  }

  @override
  int get hashCode =>
      Object.hash(runtimeType, q, categorySlug, minPrice, maxPrice, shopId);

  @override
  String toString() {
    return 'ProductQuery(q: $q, categorySlug: $categorySlug, minPrice: $minPrice, maxPrice: $maxPrice, shopId: $shopId)';
  }
}

/// @nodoc
abstract mixin class _$ProductQueryCopyWith<$Res>
    implements $ProductQueryCopyWith<$Res> {
  factory _$ProductQueryCopyWith(
          _ProductQuery value, $Res Function(_ProductQuery) _then) =
      __$ProductQueryCopyWithImpl;
  @override
  @useResult
  $Res call(
      {String? q,
      String? categorySlug,
      int? minPrice,
      int? maxPrice,
      int? shopId});
}

/// @nodoc
class __$ProductQueryCopyWithImpl<$Res>
    implements _$ProductQueryCopyWith<$Res> {
  __$ProductQueryCopyWithImpl(this._self, this._then);

  final _ProductQuery _self;
  final $Res Function(_ProductQuery) _then;

  /// Create a copy of ProductQuery
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $Res call({
    Object? q = freezed,
    Object? categorySlug = freezed,
    Object? minPrice = freezed,
    Object? maxPrice = freezed,
    Object? shopId = freezed,
  }) {
    return _then(_ProductQuery(
      q: freezed == q
          ? _self.q
          : q // ignore: cast_nullable_to_non_nullable
              as String?,
      categorySlug: freezed == categorySlug
          ? _self.categorySlug
          : categorySlug // ignore: cast_nullable_to_non_nullable
              as String?,
      minPrice: freezed == minPrice
          ? _self.minPrice
          : minPrice // ignore: cast_nullable_to_non_nullable
              as int?,
      maxPrice: freezed == maxPrice
          ? _self.maxPrice
          : maxPrice // ignore: cast_nullable_to_non_nullable
              as int?,
      shopId: freezed == shopId
          ? _self.shopId
          : shopId // ignore: cast_nullable_to_non_nullable
              as int?,
    ));
  }
}

// dart format on
