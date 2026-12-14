// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'shop.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$ShopRef {
  int get id;
  String get name;
  BusinessType get businessType;
  String? get logoUrl;
  Color? get primaryColor;
  Color? get accentColor;

  /// Create a copy of ShopRef
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $ShopRefCopyWith<ShopRef> get copyWith =>
      _$ShopRefCopyWithImpl<ShopRef>(this as ShopRef, _$identity);

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is ShopRef &&
            (identical(other.id, id) || other.id == id) &&
            (identical(other.name, name) || other.name == name) &&
            (identical(other.businessType, businessType) ||
                other.businessType == businessType) &&
            (identical(other.logoUrl, logoUrl) || other.logoUrl == logoUrl) &&
            (identical(other.primaryColor, primaryColor) ||
                other.primaryColor == primaryColor) &&
            (identical(other.accentColor, accentColor) ||
                other.accentColor == accentColor));
  }

  @override
  int get hashCode => Object.hash(
      runtimeType, id, name, businessType, logoUrl, primaryColor, accentColor);

  @override
  String toString() {
    return 'ShopRef(id: $id, name: $name, businessType: $businessType, logoUrl: $logoUrl, primaryColor: $primaryColor, accentColor: $accentColor)';
  }
}

/// @nodoc
abstract mixin class $ShopRefCopyWith<$Res> {
  factory $ShopRefCopyWith(ShopRef value, $Res Function(ShopRef) _then) =
      _$ShopRefCopyWithImpl;
  @useResult
  $Res call(
      {int id,
      String name,
      BusinessType businessType,
      String? logoUrl,
      Color? primaryColor,
      Color? accentColor});
}

/// @nodoc
class _$ShopRefCopyWithImpl<$Res> implements $ShopRefCopyWith<$Res> {
  _$ShopRefCopyWithImpl(this._self, this._then);

  final ShopRef _self;
  final $Res Function(ShopRef) _then;

  /// Create a copy of ShopRef
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? name = null,
    Object? businessType = null,
    Object? logoUrl = freezed,
    Object? primaryColor = freezed,
    Object? accentColor = freezed,
  }) {
    return _then(ShopRef(
      id: null == id
          ? _self.id
          : id // ignore: cast_nullable_to_non_nullable
              as int,
      name: null == name
          ? _self.name
          : name // ignore: cast_nullable_to_non_nullable
              as String,
      businessType: null == businessType
          ? _self.businessType
          : businessType // ignore: cast_nullable_to_non_nullable
              as BusinessType,
      logoUrl: freezed == logoUrl
          ? _self.logoUrl
          : logoUrl // ignore: cast_nullable_to_non_nullable
              as String?,
      primaryColor: freezed == primaryColor
          ? _self.primaryColor
          : primaryColor // ignore: cast_nullable_to_non_nullable
              as Color?,
      accentColor: freezed == accentColor
          ? _self.accentColor
          : accentColor // ignore: cast_nullable_to_non_nullable
              as Color?,
    ));
  }
}

/// Adds pattern-matching-related methods to [ShopRef].
extension ShopRefPatterns on ShopRef {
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
    TResult Function(_ShopRef value)? $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _ShopRef() when $default != null:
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
    TResult Function(_ShopRef value) $default,
  ) {
    final _that = this;
    switch (_that) {
      case _ShopRef():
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
    TResult? Function(_ShopRef value)? $default,
  ) {
    final _that = this;
    switch (_that) {
      case _ShopRef() when $default != null:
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
    TResult Function(int id, String name, BusinessType businessType,
            String? logoUrl, Color? primaryColor, Color? accentColor)?
        $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _ShopRef() when $default != null:
        return $default(_that.id, _that.name, _that.businessType, _that.logoUrl,
            _that.primaryColor, _that.accentColor);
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
    TResult Function(int id, String name, BusinessType businessType,
            String? logoUrl, Color? primaryColor, Color? accentColor)
        $default,
  ) {
    final _that = this;
    switch (_that) {
      case _ShopRef():
        return $default(_that.id, _that.name, _that.businessType, _that.logoUrl,
            _that.primaryColor, _that.accentColor);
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
    TResult? Function(int id, String name, BusinessType businessType,
            String? logoUrl, Color? primaryColor, Color? accentColor)?
        $default,
  ) {
    final _that = this;
    switch (_that) {
      case _ShopRef() when $default != null:
        return $default(_that.id, _that.name, _that.businessType, _that.logoUrl,
            _that.primaryColor, _that.accentColor);
      case _:
        return null;
    }
  }
}

/// @nodoc

class _ShopRef extends ShopRef {
  const _ShopRef(
      {required this.id,
      required this.name,
      this.businessType = BusinessType.goods,
      this.logoUrl,
      this.primaryColor,
      this.accentColor})
      : super._();

  @override
  final int id;
  @override
  final String name;
  @override
  @JsonKey()
  final BusinessType businessType;
  @override
  final String? logoUrl;
  @override
  final Color? primaryColor;
  @override
  final Color? accentColor;

  /// Create a copy of ShopRef
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  _$ShopRefCopyWith<_ShopRef> get copyWith =>
      __$ShopRefCopyWithImpl<_ShopRef>(this, _$identity);

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _ShopRef &&
            (identical(other.id, id) || other.id == id) &&
            (identical(other.name, name) || other.name == name) &&
            (identical(other.businessType, businessType) ||
                other.businessType == businessType) &&
            (identical(other.logoUrl, logoUrl) || other.logoUrl == logoUrl) &&
            (identical(other.primaryColor, primaryColor) ||
                other.primaryColor == primaryColor) &&
            (identical(other.accentColor, accentColor) ||
                other.accentColor == accentColor));
  }

  @override
  int get hashCode => Object.hash(
      runtimeType, id, name, businessType, logoUrl, primaryColor, accentColor);

  @override
  String toString() {
    return 'ShopRef(id: $id, name: $name, businessType: $businessType, logoUrl: $logoUrl, primaryColor: $primaryColor, accentColor: $accentColor)';
  }
}

/// @nodoc
abstract mixin class _$ShopRefCopyWith<$Res> implements $ShopRefCopyWith<$Res> {
  factory _$ShopRefCopyWith(_ShopRef value, $Res Function(_ShopRef) _then) =
      __$ShopRefCopyWithImpl;
  @override
  @useResult
  $Res call(
      {int id,
      String name,
      BusinessType businessType,
      String? logoUrl,
      Color? primaryColor,
      Color? accentColor});
}

/// @nodoc
class __$ShopRefCopyWithImpl<$Res> implements _$ShopRefCopyWith<$Res> {
  __$ShopRefCopyWithImpl(this._self, this._then);

  final _ShopRef _self;
  final $Res Function(_ShopRef) _then;

  /// Create a copy of ShopRef
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $Res call({
    Object? id = null,
    Object? name = null,
    Object? businessType = null,
    Object? logoUrl = freezed,
    Object? primaryColor = freezed,
    Object? accentColor = freezed,
  }) {
    return _then(_ShopRef(
      id: null == id
          ? _self.id
          : id // ignore: cast_nullable_to_non_nullable
              as int,
      name: null == name
          ? _self.name
          : name // ignore: cast_nullable_to_non_nullable
              as String,
      businessType: null == businessType
          ? _self.businessType
          : businessType // ignore: cast_nullable_to_non_nullable
              as BusinessType,
      logoUrl: freezed == logoUrl
          ? _self.logoUrl
          : logoUrl // ignore: cast_nullable_to_non_nullable
              as String?,
      primaryColor: freezed == primaryColor
          ? _self.primaryColor
          : primaryColor // ignore: cast_nullable_to_non_nullable
              as Color?,
      accentColor: freezed == accentColor
          ? _self.accentColor
          : accentColor // ignore: cast_nullable_to_non_nullable
              as Color?,
    ));
  }
}

/// @nodoc
mixin _$ShopProfile {
  int get id;
  String get name;
  BusinessType get businessType;
  String? get logoUrl;
  Color? get primaryColor;
  Color? get accentColor;
  String get description;

  /// Create a copy of ShopProfile
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $ShopProfileCopyWith<ShopProfile> get copyWith =>
      _$ShopProfileCopyWithImpl<ShopProfile>(this as ShopProfile, _$identity);

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is ShopProfile &&
            (identical(other.id, id) || other.id == id) &&
            (identical(other.name, name) || other.name == name) &&
            (identical(other.businessType, businessType) ||
                other.businessType == businessType) &&
            (identical(other.logoUrl, logoUrl) || other.logoUrl == logoUrl) &&
            (identical(other.primaryColor, primaryColor) ||
                other.primaryColor == primaryColor) &&
            (identical(other.accentColor, accentColor) ||
                other.accentColor == accentColor) &&
            (identical(other.description, description) ||
                other.description == description));
  }

  @override
  int get hashCode => Object.hash(runtimeType, id, name, businessType, logoUrl,
      primaryColor, accentColor, description);

  @override
  String toString() {
    return 'ShopProfile(id: $id, name: $name, businessType: $businessType, logoUrl: $logoUrl, primaryColor: $primaryColor, accentColor: $accentColor, description: $description)';
  }
}

/// @nodoc
abstract mixin class $ShopProfileCopyWith<$Res> {
  factory $ShopProfileCopyWith(
          ShopProfile value, $Res Function(ShopProfile) _then) =
      _$ShopProfileCopyWithImpl;
  @useResult
  $Res call(
      {int id,
      String name,
      BusinessType businessType,
      String? logoUrl,
      Color? primaryColor,
      Color? accentColor,
      String description});
}

/// @nodoc
class _$ShopProfileCopyWithImpl<$Res> implements $ShopProfileCopyWith<$Res> {
  _$ShopProfileCopyWithImpl(this._self, this._then);

  final ShopProfile _self;
  final $Res Function(ShopProfile) _then;

  /// Create a copy of ShopProfile
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? name = null,
    Object? businessType = null,
    Object? logoUrl = freezed,
    Object? primaryColor = freezed,
    Object? accentColor = freezed,
    Object? description = null,
  }) {
    return _then(ShopProfile(
      id: null == id
          ? _self.id
          : id // ignore: cast_nullable_to_non_nullable
              as int,
      name: null == name
          ? _self.name
          : name // ignore: cast_nullable_to_non_nullable
              as String,
      businessType: null == businessType
          ? _self.businessType
          : businessType // ignore: cast_nullable_to_non_nullable
              as BusinessType,
      logoUrl: freezed == logoUrl
          ? _self.logoUrl
          : logoUrl // ignore: cast_nullable_to_non_nullable
              as String?,
      primaryColor: freezed == primaryColor
          ? _self.primaryColor
          : primaryColor // ignore: cast_nullable_to_non_nullable
              as Color?,
      accentColor: freezed == accentColor
          ? _self.accentColor
          : accentColor // ignore: cast_nullable_to_non_nullable
              as Color?,
      description: null == description
          ? _self.description
          : description // ignore: cast_nullable_to_non_nullable
              as String,
    ));
  }
}

/// Adds pattern-matching-related methods to [ShopProfile].
extension ShopProfilePatterns on ShopProfile {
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
    TResult Function(_ShopProfile value)? $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _ShopProfile() when $default != null:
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
    TResult Function(_ShopProfile value) $default,
  ) {
    final _that = this;
    switch (_that) {
      case _ShopProfile():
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
    TResult? Function(_ShopProfile value)? $default,
  ) {
    final _that = this;
    switch (_that) {
      case _ShopProfile() when $default != null:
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
            BusinessType businessType,
            String? logoUrl,
            Color? primaryColor,
            Color? accentColor,
            String description)?
        $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _ShopProfile() when $default != null:
        return $default(_that.id, _that.name, _that.businessType, _that.logoUrl,
            _that.primaryColor, _that.accentColor, _that.description);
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
            BusinessType businessType,
            String? logoUrl,
            Color? primaryColor,
            Color? accentColor,
            String description)
        $default,
  ) {
    final _that = this;
    switch (_that) {
      case _ShopProfile():
        return $default(_that.id, _that.name, _that.businessType, _that.logoUrl,
            _that.primaryColor, _that.accentColor, _that.description);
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
            BusinessType businessType,
            String? logoUrl,
            Color? primaryColor,
            Color? accentColor,
            String description)?
        $default,
  ) {
    final _that = this;
    switch (_that) {
      case _ShopProfile() when $default != null:
        return $default(_that.id, _that.name, _that.businessType, _that.logoUrl,
            _that.primaryColor, _that.accentColor, _that.description);
      case _:
        return null;
    }
  }
}

/// @nodoc

class _ShopProfile extends ShopProfile {
  const _ShopProfile(
      {required this.id,
      required this.name,
      this.businessType = BusinessType.goods,
      this.logoUrl,
      this.primaryColor,
      this.accentColor,
      this.description = ''})
      : super._();

  @override
  final int id;
  @override
  final String name;
  @override
  @JsonKey()
  final BusinessType businessType;
  @override
  final String? logoUrl;
  @override
  final Color? primaryColor;
  @override
  final Color? accentColor;
  @override
  @JsonKey()
  final String description;

  /// Create a copy of ShopProfile
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  _$ShopProfileCopyWith<_ShopProfile> get copyWith =>
      __$ShopProfileCopyWithImpl<_ShopProfile>(this, _$identity);

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _ShopProfile &&
            (identical(other.id, id) || other.id == id) &&
            (identical(other.name, name) || other.name == name) &&
            (identical(other.businessType, businessType) ||
                other.businessType == businessType) &&
            (identical(other.logoUrl, logoUrl) || other.logoUrl == logoUrl) &&
            (identical(other.primaryColor, primaryColor) ||
                other.primaryColor == primaryColor) &&
            (identical(other.accentColor, accentColor) ||
                other.accentColor == accentColor) &&
            (identical(other.description, description) ||
                other.description == description));
  }

  @override
  int get hashCode => Object.hash(runtimeType, id, name, businessType, logoUrl,
      primaryColor, accentColor, description);

  @override
  String toString() {
    return 'ShopProfile(id: $id, name: $name, businessType: $businessType, logoUrl: $logoUrl, primaryColor: $primaryColor, accentColor: $accentColor, description: $description)';
  }
}

/// @nodoc
abstract mixin class _$ShopProfileCopyWith<$Res>
    implements $ShopProfileCopyWith<$Res> {
  factory _$ShopProfileCopyWith(
          _ShopProfile value, $Res Function(_ShopProfile) _then) =
      __$ShopProfileCopyWithImpl;
  @override
  @useResult
  $Res call(
      {int id,
      String name,
      BusinessType businessType,
      String? logoUrl,
      Color? primaryColor,
      Color? accentColor,
      String description});
}

/// @nodoc
class __$ShopProfileCopyWithImpl<$Res> implements _$ShopProfileCopyWith<$Res> {
  __$ShopProfileCopyWithImpl(this._self, this._then);

  final _ShopProfile _self;
  final $Res Function(_ShopProfile) _then;

  /// Create a copy of ShopProfile
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $Res call({
    Object? id = null,
    Object? name = null,
    Object? businessType = null,
    Object? logoUrl = freezed,
    Object? primaryColor = freezed,
    Object? accentColor = freezed,
    Object? description = null,
  }) {
    return _then(_ShopProfile(
      id: null == id
          ? _self.id
          : id // ignore: cast_nullable_to_non_nullable
              as int,
      name: null == name
          ? _self.name
          : name // ignore: cast_nullable_to_non_nullable
              as String,
      businessType: null == businessType
          ? _self.businessType
          : businessType // ignore: cast_nullable_to_non_nullable
              as BusinessType,
      logoUrl: freezed == logoUrl
          ? _self.logoUrl
          : logoUrl // ignore: cast_nullable_to_non_nullable
              as String?,
      primaryColor: freezed == primaryColor
          ? _self.primaryColor
          : primaryColor // ignore: cast_nullable_to_non_nullable
              as Color?,
      accentColor: freezed == accentColor
          ? _self.accentColor
          : accentColor // ignore: cast_nullable_to_non_nullable
              as Color?,
      description: null == description
          ? _self.description
          : description // ignore: cast_nullable_to_non_nullable
              as String,
    ));
  }
}

/// @nodoc
mixin _$ShopSummary {
  int get id;
  String get name;
  BusinessType get businessType;
  String? get logoUrl;
  Color? get primaryColor;
  Color? get accentColor;
  String get description;
  int get productCount;
  int get serviceCount;

  /// Create a copy of ShopSummary
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $ShopSummaryCopyWith<ShopSummary> get copyWith =>
      _$ShopSummaryCopyWithImpl<ShopSummary>(this as ShopSummary, _$identity);

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is ShopSummary &&
            (identical(other.id, id) || other.id == id) &&
            (identical(other.name, name) || other.name == name) &&
            (identical(other.businessType, businessType) ||
                other.businessType == businessType) &&
            (identical(other.logoUrl, logoUrl) || other.logoUrl == logoUrl) &&
            (identical(other.primaryColor, primaryColor) ||
                other.primaryColor == primaryColor) &&
            (identical(other.accentColor, accentColor) ||
                other.accentColor == accentColor) &&
            (identical(other.description, description) ||
                other.description == description) &&
            (identical(other.productCount, productCount) ||
                other.productCount == productCount) &&
            (identical(other.serviceCount, serviceCount) ||
                other.serviceCount == serviceCount));
  }

  @override
  int get hashCode => Object.hash(runtimeType, id, name, businessType, logoUrl,
      primaryColor, accentColor, description, productCount, serviceCount);

  @override
  String toString() {
    return 'ShopSummary(id: $id, name: $name, businessType: $businessType, logoUrl: $logoUrl, primaryColor: $primaryColor, accentColor: $accentColor, description: $description, productCount: $productCount, serviceCount: $serviceCount)';
  }
}

/// @nodoc
abstract mixin class $ShopSummaryCopyWith<$Res> {
  factory $ShopSummaryCopyWith(
          ShopSummary value, $Res Function(ShopSummary) _then) =
      _$ShopSummaryCopyWithImpl;
  @useResult
  $Res call(
      {int id,
      String name,
      BusinessType businessType,
      String? logoUrl,
      Color? primaryColor,
      Color? accentColor,
      String description,
      int productCount,
      int serviceCount});
}

/// @nodoc
class _$ShopSummaryCopyWithImpl<$Res> implements $ShopSummaryCopyWith<$Res> {
  _$ShopSummaryCopyWithImpl(this._self, this._then);

  final ShopSummary _self;
  final $Res Function(ShopSummary) _then;

  /// Create a copy of ShopSummary
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? name = null,
    Object? businessType = null,
    Object? logoUrl = freezed,
    Object? primaryColor = freezed,
    Object? accentColor = freezed,
    Object? description = null,
    Object? productCount = null,
    Object? serviceCount = null,
  }) {
    return _then(ShopSummary(
      id: null == id
          ? _self.id
          : id // ignore: cast_nullable_to_non_nullable
              as int,
      name: null == name
          ? _self.name
          : name // ignore: cast_nullable_to_non_nullable
              as String,
      businessType: null == businessType
          ? _self.businessType
          : businessType // ignore: cast_nullable_to_non_nullable
              as BusinessType,
      logoUrl: freezed == logoUrl
          ? _self.logoUrl
          : logoUrl // ignore: cast_nullable_to_non_nullable
              as String?,
      primaryColor: freezed == primaryColor
          ? _self.primaryColor
          : primaryColor // ignore: cast_nullable_to_non_nullable
              as Color?,
      accentColor: freezed == accentColor
          ? _self.accentColor
          : accentColor // ignore: cast_nullable_to_non_nullable
              as Color?,
      description: null == description
          ? _self.description
          : description // ignore: cast_nullable_to_non_nullable
              as String,
      productCount: null == productCount
          ? _self.productCount
          : productCount // ignore: cast_nullable_to_non_nullable
              as int,
      serviceCount: null == serviceCount
          ? _self.serviceCount
          : serviceCount // ignore: cast_nullable_to_non_nullable
              as int,
    ));
  }
}

/// Adds pattern-matching-related methods to [ShopSummary].
extension ShopSummaryPatterns on ShopSummary {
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
    TResult Function(_ShopSummary value)? $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _ShopSummary() when $default != null:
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
    TResult Function(_ShopSummary value) $default,
  ) {
    final _that = this;
    switch (_that) {
      case _ShopSummary():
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
    TResult? Function(_ShopSummary value)? $default,
  ) {
    final _that = this;
    switch (_that) {
      case _ShopSummary() when $default != null:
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
            BusinessType businessType,
            String? logoUrl,
            Color? primaryColor,
            Color? accentColor,
            String description,
            int productCount,
            int serviceCount)?
        $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _ShopSummary() when $default != null:
        return $default(
            _that.id,
            _that.name,
            _that.businessType,
            _that.logoUrl,
            _that.primaryColor,
            _that.accentColor,
            _that.description,
            _that.productCount,
            _that.serviceCount);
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
            BusinessType businessType,
            String? logoUrl,
            Color? primaryColor,
            Color? accentColor,
            String description,
            int productCount,
            int serviceCount)
        $default,
  ) {
    final _that = this;
    switch (_that) {
      case _ShopSummary():
        return $default(
            _that.id,
            _that.name,
            _that.businessType,
            _that.logoUrl,
            _that.primaryColor,
            _that.accentColor,
            _that.description,
            _that.productCount,
            _that.serviceCount);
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
            BusinessType businessType,
            String? logoUrl,
            Color? primaryColor,
            Color? accentColor,
            String description,
            int productCount,
            int serviceCount)?
        $default,
  ) {
    final _that = this;
    switch (_that) {
      case _ShopSummary() when $default != null:
        return $default(
            _that.id,
            _that.name,
            _that.businessType,
            _that.logoUrl,
            _that.primaryColor,
            _that.accentColor,
            _that.description,
            _that.productCount,
            _that.serviceCount);
      case _:
        return null;
    }
  }
}

/// @nodoc

class _ShopSummary extends ShopSummary {
  const _ShopSummary(
      {required this.id,
      required this.name,
      this.businessType = BusinessType.goods,
      this.logoUrl,
      this.primaryColor,
      this.accentColor,
      this.description = '',
      this.productCount = 0,
      this.serviceCount = 0})
      : super._();

  @override
  final int id;
  @override
  final String name;
  @override
  @JsonKey()
  final BusinessType businessType;
  @override
  final String? logoUrl;
  @override
  final Color? primaryColor;
  @override
  final Color? accentColor;
  @override
  @JsonKey()
  final String description;
  @override
  @JsonKey()
  final int productCount;
  @override
  @JsonKey()
  final int serviceCount;

  /// Create a copy of ShopSummary
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  _$ShopSummaryCopyWith<_ShopSummary> get copyWith =>
      __$ShopSummaryCopyWithImpl<_ShopSummary>(this, _$identity);

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _ShopSummary &&
            (identical(other.id, id) || other.id == id) &&
            (identical(other.name, name) || other.name == name) &&
            (identical(other.businessType, businessType) ||
                other.businessType == businessType) &&
            (identical(other.logoUrl, logoUrl) || other.logoUrl == logoUrl) &&
            (identical(other.primaryColor, primaryColor) ||
                other.primaryColor == primaryColor) &&
            (identical(other.accentColor, accentColor) ||
                other.accentColor == accentColor) &&
            (identical(other.description, description) ||
                other.description == description) &&
            (identical(other.productCount, productCount) ||
                other.productCount == productCount) &&
            (identical(other.serviceCount, serviceCount) ||
                other.serviceCount == serviceCount));
  }

  @override
  int get hashCode => Object.hash(runtimeType, id, name, businessType, logoUrl,
      primaryColor, accentColor, description, productCount, serviceCount);

  @override
  String toString() {
    return 'ShopSummary(id: $id, name: $name, businessType: $businessType, logoUrl: $logoUrl, primaryColor: $primaryColor, accentColor: $accentColor, description: $description, productCount: $productCount, serviceCount: $serviceCount)';
  }
}

/// @nodoc
abstract mixin class _$ShopSummaryCopyWith<$Res>
    implements $ShopSummaryCopyWith<$Res> {
  factory _$ShopSummaryCopyWith(
          _ShopSummary value, $Res Function(_ShopSummary) _then) =
      __$ShopSummaryCopyWithImpl;
  @override
  @useResult
  $Res call(
      {int id,
      String name,
      BusinessType businessType,
      String? logoUrl,
      Color? primaryColor,
      Color? accentColor,
      String description,
      int productCount,
      int serviceCount});
}

/// @nodoc
class __$ShopSummaryCopyWithImpl<$Res> implements _$ShopSummaryCopyWith<$Res> {
  __$ShopSummaryCopyWithImpl(this._self, this._then);

  final _ShopSummary _self;
  final $Res Function(_ShopSummary) _then;

  /// Create a copy of ShopSummary
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $Res call({
    Object? id = null,
    Object? name = null,
    Object? businessType = null,
    Object? logoUrl = freezed,
    Object? primaryColor = freezed,
    Object? accentColor = freezed,
    Object? description = null,
    Object? productCount = null,
    Object? serviceCount = null,
  }) {
    return _then(_ShopSummary(
      id: null == id
          ? _self.id
          : id // ignore: cast_nullable_to_non_nullable
              as int,
      name: null == name
          ? _self.name
          : name // ignore: cast_nullable_to_non_nullable
              as String,
      businessType: null == businessType
          ? _self.businessType
          : businessType // ignore: cast_nullable_to_non_nullable
              as BusinessType,
      logoUrl: freezed == logoUrl
          ? _self.logoUrl
          : logoUrl // ignore: cast_nullable_to_non_nullable
              as String?,
      primaryColor: freezed == primaryColor
          ? _self.primaryColor
          : primaryColor // ignore: cast_nullable_to_non_nullable
              as Color?,
      accentColor: freezed == accentColor
          ? _self.accentColor
          : accentColor // ignore: cast_nullable_to_non_nullable
              as Color?,
      description: null == description
          ? _self.description
          : description // ignore: cast_nullable_to_non_nullable
              as String,
      productCount: null == productCount
          ? _self.productCount
          : productCount // ignore: cast_nullable_to_non_nullable
              as int,
      serviceCount: null == serviceCount
          ? _self.serviceCount
          : serviceCount // ignore: cast_nullable_to_non_nullable
              as int,
    ));
  }
}

// dart format on
