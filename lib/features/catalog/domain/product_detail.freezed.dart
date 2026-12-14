// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'product_detail.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$ProductImage {
  int get id;
  String get url;
  int get position;

  /// Create a copy of ProductImage
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $ProductImageCopyWith<ProductImage> get copyWith =>
      _$ProductImageCopyWithImpl<ProductImage>(
          this as ProductImage, _$identity);

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is ProductImage &&
            (identical(other.id, id) || other.id == id) &&
            (identical(other.url, url) || other.url == url) &&
            (identical(other.position, position) ||
                other.position == position));
  }

  @override
  int get hashCode => Object.hash(runtimeType, id, url, position);

  @override
  String toString() {
    return 'ProductImage(id: $id, url: $url, position: $position)';
  }
}

/// @nodoc
abstract mixin class $ProductImageCopyWith<$Res> {
  factory $ProductImageCopyWith(
          ProductImage value, $Res Function(ProductImage) _then) =
      _$ProductImageCopyWithImpl;
  @useResult
  $Res call({int id, String url, int position});
}

/// @nodoc
class _$ProductImageCopyWithImpl<$Res> implements $ProductImageCopyWith<$Res> {
  _$ProductImageCopyWithImpl(this._self, this._then);

  final ProductImage _self;
  final $Res Function(ProductImage) _then;

  /// Create a copy of ProductImage
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? url = null,
    Object? position = null,
  }) {
    return _then(ProductImage(
      id: null == id
          ? _self.id
          : id // ignore: cast_nullable_to_non_nullable
              as int,
      url: null == url
          ? _self.url
          : url // ignore: cast_nullable_to_non_nullable
              as String,
      position: null == position
          ? _self.position
          : position // ignore: cast_nullable_to_non_nullable
              as int,
    ));
  }
}

/// Adds pattern-matching-related methods to [ProductImage].
extension ProductImagePatterns on ProductImage {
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
    TResult Function(_ProductImage value)? $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _ProductImage() when $default != null:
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
    TResult Function(_ProductImage value) $default,
  ) {
    final _that = this;
    switch (_that) {
      case _ProductImage():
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
    TResult? Function(_ProductImage value)? $default,
  ) {
    final _that = this;
    switch (_that) {
      case _ProductImage() when $default != null:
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
    TResult Function(int id, String url, int position)? $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _ProductImage() when $default != null:
        return $default(_that.id, _that.url, _that.position);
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
    TResult Function(int id, String url, int position) $default,
  ) {
    final _that = this;
    switch (_that) {
      case _ProductImage():
        return $default(_that.id, _that.url, _that.position);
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
    TResult? Function(int id, String url, int position)? $default,
  ) {
    final _that = this;
    switch (_that) {
      case _ProductImage() when $default != null:
        return $default(_that.id, _that.url, _that.position);
      case _:
        return null;
    }
  }
}

/// @nodoc

class _ProductImage implements ProductImage {
  const _ProductImage(
      {required this.id, required this.url, required this.position});

  @override
  final int id;
  @override
  final String url;
  @override
  final int position;

  /// Create a copy of ProductImage
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  _$ProductImageCopyWith<_ProductImage> get copyWith =>
      __$ProductImageCopyWithImpl<_ProductImage>(this, _$identity);

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _ProductImage &&
            (identical(other.id, id) || other.id == id) &&
            (identical(other.url, url) || other.url == url) &&
            (identical(other.position, position) ||
                other.position == position));
  }

  @override
  int get hashCode => Object.hash(runtimeType, id, url, position);

  @override
  String toString() {
    return 'ProductImage(id: $id, url: $url, position: $position)';
  }
}

/// @nodoc
abstract mixin class _$ProductImageCopyWith<$Res>
    implements $ProductImageCopyWith<$Res> {
  factory _$ProductImageCopyWith(
          _ProductImage value, $Res Function(_ProductImage) _then) =
      __$ProductImageCopyWithImpl;
  @override
  @useResult
  $Res call({int id, String url, int position});
}

/// @nodoc
class __$ProductImageCopyWithImpl<$Res>
    implements _$ProductImageCopyWith<$Res> {
  __$ProductImageCopyWithImpl(this._self, this._then);

  final _ProductImage _self;
  final $Res Function(_ProductImage) _then;

  /// Create a copy of ProductImage
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $Res call({
    Object? id = null,
    Object? url = null,
    Object? position = null,
  }) {
    return _then(_ProductImage(
      id: null == id
          ? _self.id
          : id // ignore: cast_nullable_to_non_nullable
              as int,
      url: null == url
          ? _self.url
          : url // ignore: cast_nullable_to_non_nullable
              as String,
      position: null == position
          ? _self.position
          : position // ignore: cast_nullable_to_non_nullable
              as int,
    ));
  }
}

/// @nodoc
mixin _$ProductDetail {
  int get id;
  String get name;
  String get description;
  int get priceTzs;
  CategoryRef? get category;
  bool get inStock;
  ShopRef get shop;
  List<ProductImage> get images;
  double? get averageRating;
  int get reviewCount;
  List<Review> get reviews;

  /// Create a copy of ProductDetail
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $ProductDetailCopyWith<ProductDetail> get copyWith =>
      _$ProductDetailCopyWithImpl<ProductDetail>(
          this as ProductDetail, _$identity);

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is ProductDetail &&
            (identical(other.id, id) || other.id == id) &&
            (identical(other.name, name) || other.name == name) &&
            (identical(other.description, description) ||
                other.description == description) &&
            (identical(other.priceTzs, priceTzs) ||
                other.priceTzs == priceTzs) &&
            (identical(other.category, category) ||
                other.category == category) &&
            (identical(other.inStock, inStock) || other.inStock == inStock) &&
            (identical(other.shop, shop) || other.shop == shop) &&
            const DeepCollectionEquality().equals(other.images, images) &&
            (identical(other.averageRating, averageRating) ||
                other.averageRating == averageRating) &&
            (identical(other.reviewCount, reviewCount) ||
                other.reviewCount == reviewCount) &&
            const DeepCollectionEquality().equals(other.reviews, reviews));
  }

  @override
  int get hashCode => Object.hash(
      runtimeType,
      id,
      name,
      description,
      priceTzs,
      category,
      inStock,
      shop,
      const DeepCollectionEquality().hash(images),
      averageRating,
      reviewCount,
      const DeepCollectionEquality().hash(reviews));

  @override
  String toString() {
    return 'ProductDetail(id: $id, name: $name, description: $description, priceTzs: $priceTzs, category: $category, inStock: $inStock, shop: $shop, images: $images, averageRating: $averageRating, reviewCount: $reviewCount, reviews: $reviews)';
  }
}

/// @nodoc
abstract mixin class $ProductDetailCopyWith<$Res> {
  factory $ProductDetailCopyWith(
          ProductDetail value, $Res Function(ProductDetail) _then) =
      _$ProductDetailCopyWithImpl;
  @useResult
  $Res call(
      {int id,
      String name,
      String description,
      int priceTzs,
      CategoryRef? category,
      bool inStock,
      ShopRef shop,
      List<ProductImage> images,
      double? averageRating,
      int reviewCount,
      List<Review> reviews});

  $CategoryRefCopyWith<$Res>? get category;
  $ShopRefCopyWith<$Res> get shop;
}

/// @nodoc
class _$ProductDetailCopyWithImpl<$Res>
    implements $ProductDetailCopyWith<$Res> {
  _$ProductDetailCopyWithImpl(this._self, this._then);

  final ProductDetail _self;
  final $Res Function(ProductDetail) _then;

  /// Create a copy of ProductDetail
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? name = null,
    Object? description = null,
    Object? priceTzs = null,
    Object? category = freezed,
    Object? inStock = null,
    Object? shop = null,
    Object? images = null,
    Object? averageRating = freezed,
    Object? reviewCount = null,
    Object? reviews = null,
  }) {
    return _then(ProductDetail(
      id: null == id
          ? _self.id
          : id // ignore: cast_nullable_to_non_nullable
              as int,
      name: null == name
          ? _self.name
          : name // ignore: cast_nullable_to_non_nullable
              as String,
      description: null == description
          ? _self.description
          : description // ignore: cast_nullable_to_non_nullable
              as String,
      priceTzs: null == priceTzs
          ? _self.priceTzs
          : priceTzs // ignore: cast_nullable_to_non_nullable
              as int,
      category: freezed == category
          ? _self.category
          : category // ignore: cast_nullable_to_non_nullable
              as CategoryRef?,
      inStock: null == inStock
          ? _self.inStock
          : inStock // ignore: cast_nullable_to_non_nullable
              as bool,
      shop: null == shop
          ? _self.shop
          : shop // ignore: cast_nullable_to_non_nullable
              as ShopRef,
      images: null == images
          ? _self.images
          : images // ignore: cast_nullable_to_non_nullable
              as List<ProductImage>,
      averageRating: freezed == averageRating
          ? _self.averageRating
          : averageRating // ignore: cast_nullable_to_non_nullable
              as double?,
      reviewCount: null == reviewCount
          ? _self.reviewCount
          : reviewCount // ignore: cast_nullable_to_non_nullable
              as int,
      reviews: null == reviews
          ? _self.reviews
          : reviews // ignore: cast_nullable_to_non_nullable
              as List<Review>,
    ));
  }

  /// Create a copy of ProductDetail
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $CategoryRefCopyWith<$Res>? get category {
    if (_self.category == null) {
      return null;
    }

    return $CategoryRefCopyWith<$Res>(_self.category!, (value) {
      return _then(_self.copyWith(category: value));
    });
  }

  /// Create a copy of ProductDetail
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $ShopRefCopyWith<$Res> get shop {
    return $ShopRefCopyWith<$Res>(_self.shop, (value) {
      return _then(_self.copyWith(shop: value));
    });
  }
}

/// Adds pattern-matching-related methods to [ProductDetail].
extension ProductDetailPatterns on ProductDetail {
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
    TResult Function(_ProductDetail value)? $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _ProductDetail() when $default != null:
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
    TResult Function(_ProductDetail value) $default,
  ) {
    final _that = this;
    switch (_that) {
      case _ProductDetail():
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
    TResult? Function(_ProductDetail value)? $default,
  ) {
    final _that = this;
    switch (_that) {
      case _ProductDetail() when $default != null:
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
            String description,
            int priceTzs,
            CategoryRef? category,
            bool inStock,
            ShopRef shop,
            List<ProductImage> images,
            double? averageRating,
            int reviewCount,
            List<Review> reviews)?
        $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _ProductDetail() when $default != null:
        return $default(
            _that.id,
            _that.name,
            _that.description,
            _that.priceTzs,
            _that.category,
            _that.inStock,
            _that.shop,
            _that.images,
            _that.averageRating,
            _that.reviewCount,
            _that.reviews);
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
            String description,
            int priceTzs,
            CategoryRef? category,
            bool inStock,
            ShopRef shop,
            List<ProductImage> images,
            double? averageRating,
            int reviewCount,
            List<Review> reviews)
        $default,
  ) {
    final _that = this;
    switch (_that) {
      case _ProductDetail():
        return $default(
            _that.id,
            _that.name,
            _that.description,
            _that.priceTzs,
            _that.category,
            _that.inStock,
            _that.shop,
            _that.images,
            _that.averageRating,
            _that.reviewCount,
            _that.reviews);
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
            String description,
            int priceTzs,
            CategoryRef? category,
            bool inStock,
            ShopRef shop,
            List<ProductImage> images,
            double? averageRating,
            int reviewCount,
            List<Review> reviews)?
        $default,
  ) {
    final _that = this;
    switch (_that) {
      case _ProductDetail() when $default != null:
        return $default(
            _that.id,
            _that.name,
            _that.description,
            _that.priceTzs,
            _that.category,
            _that.inStock,
            _that.shop,
            _that.images,
            _that.averageRating,
            _that.reviewCount,
            _that.reviews);
      case _:
        return null;
    }
  }
}

/// @nodoc

class _ProductDetail implements ProductDetail {
  const _ProductDetail(
      {required this.id,
      required this.name,
      this.description = '',
      required this.priceTzs,
      this.category,
      required this.inStock,
      required this.shop,
      List<ProductImage> images = const <ProductImage>[],
      this.averageRating,
      this.reviewCount = 0,
      List<Review> reviews = const <Review>[]})
      : _images = images,
        _reviews = reviews;

  @override
  final int id;
  @override
  final String name;
  @override
  @JsonKey()
  final String description;
  @override
  final int priceTzs;
  @override
  final CategoryRef? category;
  @override
  final bool inStock;
  @override
  final ShopRef shop;
  final List<ProductImage> _images;
  @override
  @JsonKey()
  List<ProductImage> get images {
    if (_images is EqualUnmodifiableListView) return _images;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_images);
  }

  @override
  final double? averageRating;
  @override
  @JsonKey()
  final int reviewCount;
  final List<Review> _reviews;
  @override
  @JsonKey()
  List<Review> get reviews {
    if (_reviews is EqualUnmodifiableListView) return _reviews;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_reviews);
  }

  /// Create a copy of ProductDetail
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  _$ProductDetailCopyWith<_ProductDetail> get copyWith =>
      __$ProductDetailCopyWithImpl<_ProductDetail>(this, _$identity);

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _ProductDetail &&
            (identical(other.id, id) || other.id == id) &&
            (identical(other.name, name) || other.name == name) &&
            (identical(other.description, description) ||
                other.description == description) &&
            (identical(other.priceTzs, priceTzs) ||
                other.priceTzs == priceTzs) &&
            (identical(other.category, category) ||
                other.category == category) &&
            (identical(other.inStock, inStock) || other.inStock == inStock) &&
            (identical(other.shop, shop) || other.shop == shop) &&
            const DeepCollectionEquality().equals(other._images, _images) &&
            (identical(other.averageRating, averageRating) ||
                other.averageRating == averageRating) &&
            (identical(other.reviewCount, reviewCount) ||
                other.reviewCount == reviewCount) &&
            const DeepCollectionEquality().equals(other._reviews, _reviews));
  }

  @override
  int get hashCode => Object.hash(
      runtimeType,
      id,
      name,
      description,
      priceTzs,
      category,
      inStock,
      shop,
      const DeepCollectionEquality().hash(_images),
      averageRating,
      reviewCount,
      const DeepCollectionEquality().hash(_reviews));

  @override
  String toString() {
    return 'ProductDetail(id: $id, name: $name, description: $description, priceTzs: $priceTzs, category: $category, inStock: $inStock, shop: $shop, images: $images, averageRating: $averageRating, reviewCount: $reviewCount, reviews: $reviews)';
  }
}

/// @nodoc
abstract mixin class _$ProductDetailCopyWith<$Res>
    implements $ProductDetailCopyWith<$Res> {
  factory _$ProductDetailCopyWith(
          _ProductDetail value, $Res Function(_ProductDetail) _then) =
      __$ProductDetailCopyWithImpl;
  @override
  @useResult
  $Res call(
      {int id,
      String name,
      String description,
      int priceTzs,
      CategoryRef? category,
      bool inStock,
      ShopRef shop,
      List<ProductImage> images,
      double? averageRating,
      int reviewCount,
      List<Review> reviews});

  @override
  $CategoryRefCopyWith<$Res>? get category;
  @override
  $ShopRefCopyWith<$Res> get shop;
}

/// @nodoc
class __$ProductDetailCopyWithImpl<$Res>
    implements _$ProductDetailCopyWith<$Res> {
  __$ProductDetailCopyWithImpl(this._self, this._then);

  final _ProductDetail _self;
  final $Res Function(_ProductDetail) _then;

  /// Create a copy of ProductDetail
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $Res call({
    Object? id = null,
    Object? name = null,
    Object? description = null,
    Object? priceTzs = null,
    Object? category = freezed,
    Object? inStock = null,
    Object? shop = null,
    Object? images = null,
    Object? averageRating = freezed,
    Object? reviewCount = null,
    Object? reviews = null,
  }) {
    return _then(_ProductDetail(
      id: null == id
          ? _self.id
          : id // ignore: cast_nullable_to_non_nullable
              as int,
      name: null == name
          ? _self.name
          : name // ignore: cast_nullable_to_non_nullable
              as String,
      description: null == description
          ? _self.description
          : description // ignore: cast_nullable_to_non_nullable
              as String,
      priceTzs: null == priceTzs
          ? _self.priceTzs
          : priceTzs // ignore: cast_nullable_to_non_nullable
              as int,
      category: freezed == category
          ? _self.category
          : category // ignore: cast_nullable_to_non_nullable
              as CategoryRef?,
      inStock: null == inStock
          ? _self.inStock
          : inStock // ignore: cast_nullable_to_non_nullable
              as bool,
      shop: null == shop
          ? _self.shop
          : shop // ignore: cast_nullable_to_non_nullable
              as ShopRef,
      images: null == images
          ? _self._images
          : images // ignore: cast_nullable_to_non_nullable
              as List<ProductImage>,
      averageRating: freezed == averageRating
          ? _self.averageRating
          : averageRating // ignore: cast_nullable_to_non_nullable
              as double?,
      reviewCount: null == reviewCount
          ? _self.reviewCount
          : reviewCount // ignore: cast_nullable_to_non_nullable
              as int,
      reviews: null == reviews
          ? _self._reviews
          : reviews // ignore: cast_nullable_to_non_nullable
              as List<Review>,
    ));
  }

  /// Create a copy of ProductDetail
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $CategoryRefCopyWith<$Res>? get category {
    if (_self.category == null) {
      return null;
    }

    return $CategoryRefCopyWith<$Res>(_self.category!, (value) {
      return _then(_self.copyWith(category: value));
    });
  }

  /// Create a copy of ProductDetail
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $ShopRefCopyWith<$Res> get shop {
    return $ShopRefCopyWith<$Res>(_self.shop, (value) {
      return _then(_self.copyWith(shop: value));
    });
  }
}

// dart format on
