// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'shop_summary.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$ShopSummary {

 int get id; String get name;@JsonKey(unknownEnumValue: ShopStatus.unknown) ShopStatus get status; String? get statusReason;@JsonKey(unknownEnumValue: BusinessType.unknown) BusinessType get businessType; String? get logoUrl;
/// Create a copy of ShopSummary
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ShopSummaryCopyWith<ShopSummary> get copyWith => _$ShopSummaryCopyWithImpl<ShopSummary>(this as ShopSummary, _$identity);

  /// Serializes this ShopSummary to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ShopSummary&&(identical(other.id, id) || other.id == id)&&(identical(other.name, name) || other.name == name)&&(identical(other.status, status) || other.status == status)&&(identical(other.statusReason, statusReason) || other.statusReason == statusReason)&&(identical(other.businessType, businessType) || other.businessType == businessType)&&(identical(other.logoUrl, logoUrl) || other.logoUrl == logoUrl));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,name,status,statusReason,businessType,logoUrl);

@override
String toString() {
  return 'ShopSummary(id: $id, name: $name, status: $status, statusReason: $statusReason, businessType: $businessType, logoUrl: $logoUrl)';
}


}

/// @nodoc
abstract mixin class $ShopSummaryCopyWith<$Res>  {
  factory $ShopSummaryCopyWith(ShopSummary value, $Res Function(ShopSummary) _then) = _$ShopSummaryCopyWithImpl;
@useResult
$Res call({
 int id, String name,@JsonKey(unknownEnumValue: ShopStatus.unknown) ShopStatus status, String? statusReason,@JsonKey(unknownEnumValue: BusinessType.unknown) BusinessType businessType, String? logoUrl
});




}
/// @nodoc
class _$ShopSummaryCopyWithImpl<$Res>
    implements $ShopSummaryCopyWith<$Res> {
  _$ShopSummaryCopyWithImpl(this._self, this._then);

  final ShopSummary _self;
  final $Res Function(ShopSummary) _then;

/// Create a copy of ShopSummary
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? name = null,Object? status = null,Object? statusReason = freezed,Object? businessType = null,Object? logoUrl = freezed,}) {
  return _then(ShopSummary(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as ShopStatus,statusReason: freezed == statusReason ? _self.statusReason : statusReason // ignore: cast_nullable_to_non_nullable
as String?,businessType: null == businessType ? _self.businessType : businessType // ignore: cast_nullable_to_non_nullable
as BusinessType,logoUrl: freezed == logoUrl ? _self.logoUrl : logoUrl // ignore: cast_nullable_to_non_nullable
as String?,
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ShopSummary value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ShopSummary() when $default != null:
return $default(_that);case _:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ShopSummary value)  $default,){
final _that = this;
switch (_that) {
case _ShopSummary():
return $default(_that);case _:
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ShopSummary value)?  $default,){
final _that = this;
switch (_that) {
case _ShopSummary() when $default != null:
return $default(_that);case _:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int id,  String name, @JsonKey(unknownEnumValue: ShopStatus.unknown)  ShopStatus status,  String? statusReason, @JsonKey(unknownEnumValue: BusinessType.unknown)  BusinessType businessType,  String? logoUrl)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ShopSummary() when $default != null:
return $default(_that.id,_that.name,_that.status,_that.statusReason,_that.businessType,_that.logoUrl);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int id,  String name, @JsonKey(unknownEnumValue: ShopStatus.unknown)  ShopStatus status,  String? statusReason, @JsonKey(unknownEnumValue: BusinessType.unknown)  BusinessType businessType,  String? logoUrl)  $default,) {final _that = this;
switch (_that) {
case _ShopSummary():
return $default(_that.id,_that.name,_that.status,_that.statusReason,_that.businessType,_that.logoUrl);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int id,  String name, @JsonKey(unknownEnumValue: ShopStatus.unknown)  ShopStatus status,  String? statusReason, @JsonKey(unknownEnumValue: BusinessType.unknown)  BusinessType businessType,  String? logoUrl)?  $default,) {final _that = this;
switch (_that) {
case _ShopSummary() when $default != null:
return $default(_that.id,_that.name,_that.status,_that.statusReason,_that.businessType,_that.logoUrl);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _ShopSummary implements ShopSummary {
  const _ShopSummary({required this.id, required this.name, @JsonKey(unknownEnumValue: ShopStatus.unknown) required this.status, this.statusReason, @JsonKey(unknownEnumValue: BusinessType.unknown) this.businessType = BusinessType.goods, this.logoUrl});
  factory _ShopSummary.fromJson(Map<String, dynamic> json) => _$ShopSummaryFromJson(json);

@override final  int id;
@override final  String name;
@override@JsonKey(unknownEnumValue: ShopStatus.unknown) final  ShopStatus status;
@override final  String? statusReason;
@override@JsonKey(unknownEnumValue: BusinessType.unknown) final  BusinessType businessType;
@override final  String? logoUrl;

/// Create a copy of ShopSummary
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ShopSummaryCopyWith<_ShopSummary> get copyWith => __$ShopSummaryCopyWithImpl<_ShopSummary>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ShopSummaryToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _ShopSummary&&(identical(other.id, id) || other.id == id)&&(identical(other.name, name) || other.name == name)&&(identical(other.status, status) || other.status == status)&&(identical(other.statusReason, statusReason) || other.statusReason == statusReason)&&(identical(other.businessType, businessType) || other.businessType == businessType)&&(identical(other.logoUrl, logoUrl) || other.logoUrl == logoUrl));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,name,status,statusReason,businessType,logoUrl);

@override
String toString() {
  return 'ShopSummary(id: $id, name: $name, status: $status, statusReason: $statusReason, businessType: $businessType, logoUrl: $logoUrl)';
}


}

/// @nodoc
abstract mixin class _$ShopSummaryCopyWith<$Res> implements $ShopSummaryCopyWith<$Res> {
  factory _$ShopSummaryCopyWith(_ShopSummary value, $Res Function(_ShopSummary) _then) = __$ShopSummaryCopyWithImpl;
@override @useResult
$Res call({
 int id, String name,@JsonKey(unknownEnumValue: ShopStatus.unknown) ShopStatus status, String? statusReason,@JsonKey(unknownEnumValue: BusinessType.unknown) BusinessType businessType, String? logoUrl
});




}
/// @nodoc
class __$ShopSummaryCopyWithImpl<$Res>
    implements _$ShopSummaryCopyWith<$Res> {
  __$ShopSummaryCopyWithImpl(this._self, this._then);

  final _ShopSummary _self;
  final $Res Function(_ShopSummary) _then;

/// Create a copy of ShopSummary
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? name = null,Object? status = null,Object? statusReason = freezed,Object? businessType = null,Object? logoUrl = freezed,}) {
  return _then(_ShopSummary(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as ShopStatus,statusReason: freezed == statusReason ? _self.statusReason : statusReason // ignore: cast_nullable_to_non_nullable
as String?,businessType: null == businessType ? _self.businessType : businessType // ignore: cast_nullable_to_non_nullable
as BusinessType,logoUrl: freezed == logoUrl ? _self.logoUrl : logoUrl // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

// dart format on
