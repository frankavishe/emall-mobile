// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'product_summary.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$StockBadge {
  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType && other is StockBadge);
  }

  @override
  int get hashCode => runtimeType.hashCode;

  @override
  String toString() {
    return 'StockBadge()';
  }
}

/// @nodoc
class $StockBadgeCopyWith<$Res> {
  $StockBadgeCopyWith(StockBadge _, $Res Function(StockBadge) __);
}

/// Adds pattern-matching-related methods to [StockBadge].
extension StockBadgePatterns on StockBadge {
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
  TResult maybeMap<TResult extends Object?>({
    TResult Function(NoStockBadge value)? none,
    TResult Function(OutOfStockBadge value)? outOfStock,
    TResult Function(LowStockBadge value)? lowStock,
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case NoStockBadge() when none != null:
        return none(_that);
      case OutOfStockBadge() when outOfStock != null:
        return outOfStock(_that);
      case LowStockBadge() when lowStock != null:
        return lowStock(_that);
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
  TResult map<TResult extends Object?>({
    required TResult Function(NoStockBadge value) none,
    required TResult Function(OutOfStockBadge value) outOfStock,
    required TResult Function(LowStockBadge value) lowStock,
  }) {
    final _that = this;
    switch (_that) {
      case NoStockBadge():
        return none(_that);
      case OutOfStockBadge():
        return outOfStock(_that);
      case LowStockBadge():
        return lowStock(_that);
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
  TResult? mapOrNull<TResult extends Object?>({
    TResult? Function(NoStockBadge value)? none,
    TResult? Function(OutOfStockBadge value)? outOfStock,
    TResult? Function(LowStockBadge value)? lowStock,
  }) {
    final _that = this;
    switch (_that) {
      case NoStockBadge() when none != null:
        return none(_that);
      case OutOfStockBadge() when outOfStock != null:
        return outOfStock(_that);
      case LowStockBadge() when lowStock != null:
        return lowStock(_that);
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
  TResult maybeWhen<TResult extends Object?>({
    TResult Function()? none,
    TResult Function()? outOfStock,
    TResult Function(int left)? lowStock,
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case NoStockBadge() when none != null:
        return none();
      case OutOfStockBadge() when outOfStock != null:
        return outOfStock();
      case LowStockBadge() when lowStock != null:
        return lowStock(_that.left);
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
  TResult when<TResult extends Object?>({
    required TResult Function() none,
    required TResult Function() outOfStock,
    required TResult Function(int left) lowStock,
  }) {
    final _that = this;
    switch (_that) {
      case NoStockBadge():
        return none();
      case OutOfStockBadge():
        return outOfStock();
      case LowStockBadge():
        return lowStock(_that.left);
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
  TResult? whenOrNull<TResult extends Object?>({
    TResult? Function()? none,
    TResult? Function()? outOfStock,
    TResult? Function(int left)? lowStock,
  }) {
    final _that = this;
    switch (_that) {
      case NoStockBadge() when none != null:
        return none();
      case OutOfStockBadge() when outOfStock != null:
        return outOfStock();
      case LowStockBadge() when lowStock != null:
        return lowStock(_that.left);
      case _:
        return null;
    }
  }
}

/// @nodoc

class NoStockBadge implements StockBadge {
  const NoStockBadge();

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType && other is NoStockBadge);
  }

  @override
  int get hashCode => runtimeType.hashCode;

  @override
  String toString() {
    return 'StockBadge.none()';
  }
}

/// @nodoc

class OutOfStockBadge implements StockBadge {
  const OutOfStockBadge();

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType && other is OutOfStockBadge);
  }

  @override
  int get hashCode => runtimeType.hashCode;

  @override
  String toString() {
    return 'StockBadge.outOfStock()';
  }
}

/// @nodoc

class LowStockBadge implements StockBadge {
  const LowStockBadge(this.left);

  final int left;

  /// Create a copy of StockBadge
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $LowStockBadgeCopyWith<LowStockBadge> get copyWith =>
      _$LowStockBadgeCopyWithImpl<LowStockBadge>(this, _$identity);

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is LowStockBadge &&
            (identical(other.left, left) || other.left == left));
  }

  @override
  int get hashCode => Object.hash(runtimeType, left);

  @override
  String toString() {
    return 'StockBadge.lowStock(left: $left)';
  }
}

/// @nodoc
abstract mixin class $LowStockBadgeCopyWith<$Res>
    implements $StockBadgeCopyWith<$Res> {
  factory $LowStockBadgeCopyWith(
          LowStockBadge value, $Res Function(LowStockBadge) _then) =
      _$LowStockBadgeCopyWithImpl;
  @useResult
  $Res call({int left});
}

/// @nodoc
class _$LowStockBadgeCopyWithImpl<$Res>
    implements $LowStockBadgeCopyWith<$Res> {
  _$LowStockBadgeCopyWithImpl(this._self, this._then);

  final LowStockBadge _self;
  final $Res Function(LowStockBadge) _then;

  /// Create a copy of StockBadge
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  $Res call({
    Object? left = null,
  }) {
    return _then(LowStockBadge(
      null == left
          ? _self.left
          : left // ignore: cast_nullable_to_non_nullable
              as int,
    ));
  }
}

/// @nodoc
mixin _$ProductSummary {
  int get id;
  String get name;
  int get priceTzs;
  String? get categorySlug;
  bool get inStock;
  int get stockQuantity;
  bool get lowStock;
  String get shopName;
  String? get shopLogoUrl;
  String? get thumbnailUrl;
  double? get averageRating;
  int get reviewCount;

  /// Create a copy of ProductSummary
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $ProductSummaryCopyWith<ProductSummary> get copyWith =>
      _$ProductSummaryCopyWithImpl<ProductSummary>(
          this as ProductSummary, _$identity);

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is ProductSummary &&
            (identical(other.id, id) || other.id == id) &&
            (identical(other.name, name) || other.name == name) &&
            (identical(other.priceTzs, priceTzs) ||
                other.priceTzs == priceTzs) &&
            (identical(other.categorySlug, categorySlug) ||
                other.categorySlug == categorySlug) &&
            (identical(other.inStock, inStock) || other.inStock == inStock) &&
            (identical(other.stockQuantity, stockQuantity) ||
                other.stockQuantity == stockQuantity) &&
            (identical(other.lowStock, lowStock) ||
                other.lowStock == lowStock) &&
            (identical(other.shopName, shopName) ||
                other.shopName == shopName) &&
            (identical(other.shopLogoUrl, shopLogoUrl) ||
                other.shopLogoUrl == shopLogoUrl) &&
            (identical(other.thumbnailUrl, thumbnailUrl) ||
                other.thumbnailUrl == thumbnailUrl) &&
            (identical(other.averageRating, averageRating) ||
                other.averageRating == averageRating) &&
            (identical(other.reviewCount, reviewCount) ||
                other.reviewCount == reviewCount));
  }

  @override
  int get hashCode => Object.hash(
      runtimeType,
      id,
      name,
      priceTzs,
      categorySlug,
      inStock,
      stockQuantity,
      lowStock,
      shopName,
      shopLogoUrl,
      thumbnailUrl,
      averageRating,
      reviewCount);

  @override
  String toString() {
    return 'ProductSummary(id: $id, name: $name, priceTzs: $priceTzs, categorySlug: $categorySlug, inStock: $inStock, stockQuantity: $stockQuantity, lowStock: $lowStock, shopName: $shopName, shopLogoUrl: $shopLogoUrl, thumbnailUrl: $thumbnailUrl, averageRating: $averageRating, reviewCount: $reviewCount)';
  }
}

/// @nodoc
abstract mixin class $ProductSummaryCopyWith<$Res> {
  factory $ProductSummaryCopyWith(
          ProductSummary value, $Res Function(ProductSummary) _then) =
      _$ProductSummaryCopyWithImpl;
  @useResult
  $Res call(
      {int id,
      String name,
      int priceTzs,
      String? categorySlug,
      bool inStock,
      int stockQuantity,
      bool lowStock,
      String shopName,
      String? shopLogoUrl,
      String? thumbnailUrl,
      double? averageRating,
      int reviewCount});
}

/// @nodoc
class _$ProductSummaryCopyWithImpl<$Res>
    implements $ProductSummaryCopyWith<$Res> {
  _$ProductSummaryCopyWithImpl(this._self, this._then);

  final ProductSummary _self;
  final $Res Function(ProductSummary) _then;

  /// Create a copy of ProductSummary
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? name = null,
    Object? priceTzs = null,
    Object? categorySlug = freezed,
    Object? inStock = null,
    Object? stockQuantity = null,
    Object? lowStock = null,
    Object? shopName = null,
    Object? shopLogoUrl = freezed,
    Object? thumbnailUrl = freezed,
    Object? averageRating = freezed,
    Object? reviewCount = null,
  }) {
    return _then(ProductSummary(
      id: null == id
          ? _self.id
          : id // ignore: cast_nullable_to_non_nullable
              as int,
      name: null == name
          ? _self.name
          : name // ignore: cast_nullable_to_non_nullable
              as String,
      priceTzs: null == priceTzs
          ? _self.priceTzs
          : priceTzs // ignore: cast_nullable_to_non_nullable
              as int,
      categorySlug: freezed == categorySlug
          ? _self.categorySlug
          : categorySlug // ignore: cast_nullable_to_non_nullable
              as String?,
      inStock: null == inStock
          ? _self.inStock
          : inStock // ignore: cast_nullable_to_non_nullable
              as bool,
      stockQuantity: null == stockQuantity
          ? _self.stockQuantity
          : stockQuantity // ignore: cast_nullable_to_non_nullable
              as int,
      lowStock: null == lowStock
          ? _self.lowStock
          : lowStock // ignore: cast_nullable_to_non_nullable
              as bool,
      shopName: null == shopName
          ? _self.shopName
          : shopName // ignore: cast_nullable_to_non_nullable
              as String,
      shopLogoUrl: freezed == shopLogoUrl
          ? _self.shopLogoUrl
          : shopLogoUrl // ignore: cast_nullable_to_non_nullable
              as String?,
      thumbnailUrl: freezed == thumbnailUrl
          ? _self.thumbnailUrl
          : thumbnailUrl // ignore: cast_nullable_to_non_nullable
              as String?,
      averageRating: freezed == averageRating
          ? _self.averageRating
          : averageRating // ignore: cast_nullable_to_non_nullable
              as double?,
      reviewCount: null == reviewCount
          ? _self.reviewCount
          : reviewCount // ignore: cast_nullable_to_non_nullable
              as int,
    ));
  }
}

/// Adds pattern-matching-related methods to [ProductSummary].
extension ProductSummaryPatterns on ProductSummary {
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
    TResult Function(_ProductSummary value)? $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _ProductSummary() when $default != null:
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
    TResult Function(_ProductSummary value) $default,
  ) {
    final _that = this;
    switch (_that) {
      case _ProductSummary():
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
    TResult? Function(_ProductSummary value)? $default,
  ) {
    final _that = this;
    switch (_that) {
      case _ProductSummary() when $default != null:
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
    TResult Function(
            int id,
            String name,
            int priceTzs,
            String? categorySlug,
            bool inStock,
            int stockQuantity,
            bool lowStock,
            String shopName,
            String? shopLogoUrl,
            String? thumbnailUrl,
            double? averageRating,
            int reviewCount)?
        $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _ProductSummary() when $default != null:
        return $default(
            _that.id,
            _that.name,
            _that.priceTzs,
            _that.categorySlug,
            _that.inStock,
            _that.stockQuantity,
            _that.lowStock,
            _that.shopName,
            _that.shopLogoUrl,
            _that.thumbnailUrl,
            _that.averageRating,
            _that.reviewCount);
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
    TResult Function(
            int id,
            String name,
            int priceTzs,
            String? categorySlug,
            bool inStock,
            int stockQuantity,
            bool lowStock,
            String shopName,
            String? shopLogoUrl,
            String? thumbnailUrl,
            double? averageRating,
            int reviewCount)
        $default,
  ) {
    final _that = this;
    switch (_that) {
      case _ProductSummary():
        return $default(
            _that.id,
            _that.name,
            _that.priceTzs,
            _that.categorySlug,
            _that.inStock,
            _that.stockQuantity,
            _that.lowStock,
            _that.shopName,
            _that.shopLogoUrl,
            _that.thumbnailUrl,
            _that.averageRating,
            _that.reviewCount);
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
    TResult? Function(
            int id,
            String name,
            int priceTzs,
            String? categorySlug,
            bool inStock,
            int stockQuantity,
            bool lowStock,
            String shopName,
            String? shopLogoUrl,
            String? thumbnailUrl,
            double? averageRating,
            int reviewCount)?
        $default,
  ) {
    final _that = this;
    switch (_that) {
      case _ProductSummary() when $default != null:
        return $default(
            _that.id,
            _that.name,
            _that.priceTzs,
            _that.categorySlug,
            _that.inStock,
            _that.stockQuantity,
            _that.lowStock,
            _that.shopName,
            _that.shopLogoUrl,
            _that.thumbnailUrl,
            _that.averageRating,
            _that.reviewCount);
      case _:
        return null;
    }
  }
}

/// @nodoc

class _ProductSummary extends ProductSummary {
  const _ProductSummary(
      {required this.id,
      required this.name,
      required this.priceTzs,
      this.categorySlug,
      required this.inStock,
      this.stockQuantity = 0,
      this.lowStock = false,
      required this.shopName,
      this.shopLogoUrl,
      this.thumbnailUrl,
      this.averageRating,
      this.reviewCount = 0})
      : super._();

  @override
  final int id;
  @override
  final String name;
  @override
  final int priceTzs;
  @override
  final String? categorySlug;
  @override
  final bool inStock;
  @override
  @JsonKey()
  final int stockQuantity;
  @override
  @JsonKey()
  final bool lowStock;
  @override
  final String shopName;
  @override
  final String? shopLogoUrl;
  @override
  final String? thumbnailUrl;
  @override
  final double? averageRating;
  @override
  @JsonKey()
  final int reviewCount;

  /// Create a copy of ProductSummary
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  _$ProductSummaryCopyWith<_ProductSummary> get copyWith =>
      __$ProductSummaryCopyWithImpl<_ProductSummary>(this, _$identity);

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _ProductSummary &&
            (identical(other.id, id) || other.id == id) &&
            (identical(other.name, name) || other.name == name) &&
            (identical(other.priceTzs, priceTzs) ||
                other.priceTzs == priceTzs) &&
            (identical(other.categorySlug, categorySlug) ||
                other.categorySlug == categorySlug) &&
            (identical(other.inStock, inStock) || other.inStock == inStock) &&
            (identical(other.stockQuantity, stockQuantity) ||
                other.stockQuantity == stockQuantity) &&
            (identical(other.lowStock, lowStock) ||
                other.lowStock == lowStock) &&
            (identical(other.shopName, shopName) ||
                other.shopName == shopName) &&
            (identical(other.shopLogoUrl, shopLogoUrl) ||
                other.shopLogoUrl == shopLogoUrl) &&
            (identical(other.thumbnailUrl, thumbnailUrl) ||
                other.thumbnailUrl == thumbnailUrl) &&
            (identical(other.averageRating, averageRating) ||
                other.averageRating == averageRating) &&
            (identical(other.reviewCount, reviewCount) ||
                other.reviewCount == reviewCount));
  }

  @override
  int get hashCode => Object.hash(
      runtimeType,
      id,
      name,
      priceTzs,
      categorySlug,
      inStock,
      stockQuantity,
      lowStock,
      shopName,
      shopLogoUrl,
      thumbnailUrl,
      averageRating,
      reviewCount);

  @override
  String toString() {
    return 'ProductSummary(id: $id, name: $name, priceTzs: $priceTzs, categorySlug: $categorySlug, inStock: $inStock, stockQuantity: $stockQuantity, lowStock: $lowStock, shopName: $shopName, shopLogoUrl: $shopLogoUrl, thumbnailUrl: $thumbnailUrl, averageRating: $averageRating, reviewCount: $reviewCount)';
  }
}

/// @nodoc
abstract mixin class _$ProductSummaryCopyWith<$Res>
    implements $ProductSummaryCopyWith<$Res> {
  factory _$ProductSummaryCopyWith(
          _ProductSummary value, $Res Function(_ProductSummary) _then) =
      __$ProductSummaryCopyWithImpl;
  @override
  @useResult
  $Res call(
      {int id,
      String name,
      int priceTzs,
      String? categorySlug,
      bool inStock,
      int stockQuantity,
      bool lowStock,
      String shopName,
      String? shopLogoUrl,
      String? thumbnailUrl,
      double? averageRating,
      int reviewCount});
}

/// @nodoc
class __$ProductSummaryCopyWithImpl<$Res>
    implements _$ProductSummaryCopyWith<$Res> {
  __$ProductSummaryCopyWithImpl(this._self, this._then);

  final _ProductSummary _self;
  final $Res Function(_ProductSummary) _then;

  /// Create a copy of ProductSummary
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $Res call({
    Object? id = null,
    Object? name = null,
    Object? priceTzs = null,
    Object? categorySlug = freezed,
    Object? inStock = null,
    Object? stockQuantity = null,
    Object? lowStock = null,
    Object? shopName = null,
    Object? shopLogoUrl = freezed,
    Object? thumbnailUrl = freezed,
    Object? averageRating = freezed,
    Object? reviewCount = null,
  }) {
    return _then(_ProductSummary(
      id: null == id
          ? _self.id
          : id // ignore: cast_nullable_to_non_nullable
              as int,
      name: null == name
          ? _self.name
          : name // ignore: cast_nullable_to_non_nullable
              as String,
      priceTzs: null == priceTzs
          ? _self.priceTzs
          : priceTzs // ignore: cast_nullable_to_non_nullable
              as int,
      categorySlug: freezed == categorySlug
          ? _self.categorySlug
          : categorySlug // ignore: cast_nullable_to_non_nullable
              as String?,
      inStock: null == inStock
          ? _self.inStock
          : inStock // ignore: cast_nullable_to_non_nullable
              as bool,
      stockQuantity: null == stockQuantity
          ? _self.stockQuantity
          : stockQuantity // ignore: cast_nullable_to_non_nullable
              as int,
      lowStock: null == lowStock
          ? _self.lowStock
          : lowStock // ignore: cast_nullable_to_non_nullable
              as bool,
      shopName: null == shopName
          ? _self.shopName
          : shopName // ignore: cast_nullable_to_non_nullable
              as String,
      shopLogoUrl: freezed == shopLogoUrl
          ? _self.shopLogoUrl
          : shopLogoUrl // ignore: cast_nullable_to_non_nullable
              as String?,
      thumbnailUrl: freezed == thumbnailUrl
          ? _self.thumbnailUrl
          : thumbnailUrl // ignore: cast_nullable_to_non_nullable
              as String?,
      averageRating: freezed == averageRating
          ? _self.averageRating
          : averageRating // ignore: cast_nullable_to_non_nullable
              as double?,
      reviewCount: null == reviewCount
          ? _self.reviewCount
          : reviewCount // ignore: cast_nullable_to_non_nullable
              as int,
    ));
  }
}

// dart format on
