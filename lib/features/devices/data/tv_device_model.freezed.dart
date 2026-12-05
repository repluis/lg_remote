// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'tv_device_model.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$TvDeviceModel {

 String get id; String get name; String get ip; bool? get secure; String? get mac;@JsonKey(fromJson: _dateTimeFromJson, toJson: _dateTimeToJson) DateTime? get lastConnected;
/// Create a copy of TvDeviceModel
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$TvDeviceModelCopyWith<TvDeviceModel> get copyWith => _$TvDeviceModelCopyWithImpl<TvDeviceModel>(this as TvDeviceModel, _$identity);

  /// Serializes this TvDeviceModel to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as TvDeviceModel;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is TvDeviceModel&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.ip, _this.ip) || other.ip == _this.ip)&&(identical(other.secure, _this.secure) || other.secure == _this.secure)&&(identical(other.mac, _this.mac) || other.mac == _this.mac)&&(identical(other.lastConnected, _this.lastConnected) || other.lastConnected == _this.lastConnected));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as TvDeviceModel;
  return Object.hash(runtimeType,_this.id,_this.name,_this.ip,_this.secure,_this.mac,_this.lastConnected);
}

@override
String toString() {
  final _this = this as TvDeviceModel;
  return 'TvDeviceModel(id: ${_this.id}, name: ${_this.name}, ip: ${_this.ip}, secure: ${_this.secure}, mac: ${_this.mac}, lastConnected: ${_this.lastConnected})';
}


}

/// @nodoc
abstract mixin class $TvDeviceModelCopyWith<$Res>  {
  factory $TvDeviceModelCopyWith(TvDeviceModel value, $Res Function(TvDeviceModel) _then) = _$TvDeviceModelCopyWithImpl;
@useResult
$Res call({
 String id, String name, String ip, bool? secure, String? mac,@JsonKey(fromJson: _dateTimeFromJson, toJson: _dateTimeToJson) DateTime? lastConnected
});




}
/// @nodoc
class _$TvDeviceModelCopyWithImpl<$Res>
    implements $TvDeviceModelCopyWith<$Res> {
  _$TvDeviceModelCopyWithImpl(this._self, this._then);

  final TvDeviceModel _self;
  final $Res Function(TvDeviceModel) _then;

/// Create a copy of TvDeviceModel
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? name = null,Object? ip = null,Object? secure = freezed,Object? mac = freezed,Object? lastConnected = freezed,}) {
  return _then(TvDeviceModel(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,ip: null == ip ? _self.ip : ip // ignore: cast_nullable_to_non_nullable
as String,secure: freezed == secure ? _self.secure : secure // ignore: cast_nullable_to_non_nullable
as bool?,mac: freezed == mac ? _self.mac : mac // ignore: cast_nullable_to_non_nullable
as String?,lastConnected: freezed == lastConnected ? _self.lastConnected : lastConnected // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}

}


/// Adds pattern-matching-related methods to [TvDeviceModel].
extension TvDeviceModelPatterns on TvDeviceModel {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _TvDeviceModel value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _TvDeviceModel() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _TvDeviceModel value)  $default,){
final _that = this;
switch (_that) {
case _TvDeviceModel():
return $default(_that);}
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _TvDeviceModel value)?  $default,){
final _that = this;
switch (_that) {
case _TvDeviceModel() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String name,  String ip,  bool? secure,  String? mac, @JsonKey(fromJson: _dateTimeFromJson, toJson: _dateTimeToJson)  DateTime? lastConnected)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _TvDeviceModel() when $default != null:
return $default(_that.id,_that.name,_that.ip,_that.secure,_that.mac,_that.lastConnected);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String name,  String ip,  bool? secure,  String? mac, @JsonKey(fromJson: _dateTimeFromJson, toJson: _dateTimeToJson)  DateTime? lastConnected)  $default,) {final _that = this;
switch (_that) {
case _TvDeviceModel():
return $default(_that.id,_that.name,_that.ip,_that.secure,_that.mac,_that.lastConnected);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String name,  String ip,  bool? secure,  String? mac, @JsonKey(fromJson: _dateTimeFromJson, toJson: _dateTimeToJson)  DateTime? lastConnected)?  $default,) {final _that = this;
switch (_that) {
case _TvDeviceModel() when $default != null:
return $default(_that.id,_that.name,_that.ip,_that.secure,_that.mac,_that.lastConnected);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _TvDeviceModel implements TvDeviceModel {
  const _TvDeviceModel({required this.id, required this.name, required this.ip, this.secure, this.mac, @JsonKey(fromJson: _dateTimeFromJson, toJson: _dateTimeToJson) this.lastConnected});
  factory _TvDeviceModel.fromJson(Map<String, dynamic> json) => _$TvDeviceModelFromJson(json);

@override final  String id;
@override final  String name;
@override final  String ip;
@override final  bool? secure;
@override final  String? mac;
@override@JsonKey(fromJson: _dateTimeFromJson, toJson: _dateTimeToJson) final  DateTime? lastConnected;

/// Create a copy of TvDeviceModel
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$TvDeviceModelCopyWith<_TvDeviceModel> get copyWith => __$TvDeviceModelCopyWithImpl<_TvDeviceModel>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$TvDeviceModelToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _TvDeviceModel&&(identical(other.id, id) || other.id == id)&&(identical(other.name, name) || other.name == name)&&(identical(other.ip, ip) || other.ip == ip)&&(identical(other.secure, secure) || other.secure == secure)&&(identical(other.mac, mac) || other.mac == mac)&&(identical(other.lastConnected, lastConnected) || other.lastConnected == lastConnected));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,name,ip,secure,mac,lastConnected);
}

@override
String toString() {
    return 'TvDeviceModel(id: $id, name: $name, ip: $ip, secure: $secure, mac: $mac, lastConnected: $lastConnected)';
}


}

/// @nodoc
abstract mixin class _$TvDeviceModelCopyWith<$Res> implements $TvDeviceModelCopyWith<$Res> {
  factory _$TvDeviceModelCopyWith(_TvDeviceModel value, $Res Function(_TvDeviceModel) _then) = __$TvDeviceModelCopyWithImpl;
@override @useResult
$Res call({
 String id, String name, String ip, bool? secure, String? mac,@JsonKey(fromJson: _dateTimeFromJson, toJson: _dateTimeToJson) DateTime? lastConnected
});




}
/// @nodoc
class __$TvDeviceModelCopyWithImpl<$Res>
    implements _$TvDeviceModelCopyWith<$Res> {
  __$TvDeviceModelCopyWithImpl(this._self, this._then);

  final _TvDeviceModel _self;
  final $Res Function(_TvDeviceModel) _then;

/// Create a copy of TvDeviceModel
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? name = null,Object? ip = null,Object? secure = freezed,Object? mac = freezed,Object? lastConnected = freezed,}) {
  return _then(_TvDeviceModel(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,ip: null == ip ? _self.ip : ip // ignore: cast_nullable_to_non_nullable
as String,secure: freezed == secure ? _self.secure : secure // ignore: cast_nullable_to_non_nullable
as bool?,mac: freezed == mac ? _self.mac : mac // ignore: cast_nullable_to_non_nullable
as String?,lastConnected: freezed == lastConnected ? _self.lastConnected : lastConnected // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}


}

// dart format on
