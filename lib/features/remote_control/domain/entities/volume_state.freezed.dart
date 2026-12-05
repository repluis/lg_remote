// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'volume_state.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$VolumeState {

 int get volume; bool get muted;
/// Create a copy of VolumeState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$VolumeStateCopyWith<VolumeState> get copyWith => _$VolumeStateCopyWithImpl<VolumeState>(this as VolumeState, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as VolumeState;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is VolumeState&&(identical(other.volume, _this.volume) || other.volume == _this.volume)&&(identical(other.muted, _this.muted) || other.muted == _this.muted));
}


@override
int get hashCode {
  final _this = this as VolumeState;
  return Object.hash(runtimeType,_this.volume,_this.muted);
}

@override
String toString() {
  final _this = this as VolumeState;
  return 'VolumeState(volume: ${_this.volume}, muted: ${_this.muted})';
}


}

/// @nodoc
abstract mixin class $VolumeStateCopyWith<$Res>  {
  factory $VolumeStateCopyWith(VolumeState value, $Res Function(VolumeState) _then) = _$VolumeStateCopyWithImpl;
@useResult
$Res call({
 int volume, bool muted
});




}
/// @nodoc
class _$VolumeStateCopyWithImpl<$Res>
    implements $VolumeStateCopyWith<$Res> {
  _$VolumeStateCopyWithImpl(this._self, this._then);

  final VolumeState _self;
  final $Res Function(VolumeState) _then;

/// Create a copy of VolumeState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? volume = null,Object? muted = null,}) {
  return _then(VolumeState(
volume: null == volume ? _self.volume : volume // ignore: cast_nullable_to_non_nullable
as int,muted: null == muted ? _self.muted : muted // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [VolumeState].
extension VolumeStatePatterns on VolumeState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _VolumeState value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _VolumeState() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _VolumeState value)  $default,){
final _that = this;
switch (_that) {
case _VolumeState():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _VolumeState value)?  $default,){
final _that = this;
switch (_that) {
case _VolumeState() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int volume,  bool muted)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _VolumeState() when $default != null:
return $default(_that.volume,_that.muted);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int volume,  bool muted)  $default,) {final _that = this;
switch (_that) {
case _VolumeState():
return $default(_that.volume,_that.muted);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int volume,  bool muted)?  $default,) {final _that = this;
switch (_that) {
case _VolumeState() when $default != null:
return $default(_that.volume,_that.muted);case _:
  return null;

}
}

}

/// @nodoc


class _VolumeState implements VolumeState {
  const _VolumeState({this.volume = 0, this.muted = false});
  

@override@JsonKey() final  int volume;
@override@JsonKey() final  bool muted;

/// Create a copy of VolumeState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$VolumeStateCopyWith<_VolumeState> get copyWith => __$VolumeStateCopyWithImpl<_VolumeState>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _VolumeState&&(identical(other.volume, volume) || other.volume == volume)&&(identical(other.muted, muted) || other.muted == muted));
}


@override
int get hashCode {
    return Object.hash(runtimeType,volume,muted);
}

@override
String toString() {
    return 'VolumeState(volume: $volume, muted: $muted)';
}


}

/// @nodoc
abstract mixin class _$VolumeStateCopyWith<$Res> implements $VolumeStateCopyWith<$Res> {
  factory _$VolumeStateCopyWith(_VolumeState value, $Res Function(_VolumeState) _then) = __$VolumeStateCopyWithImpl;
@override @useResult
$Res call({
 int volume, bool muted
});




}
/// @nodoc
class __$VolumeStateCopyWithImpl<$Res>
    implements _$VolumeStateCopyWith<$Res> {
  __$VolumeStateCopyWithImpl(this._self, this._then);

  final _VolumeState _self;
  final $Res Function(_VolumeState) _then;

/// Create a copy of VolumeState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? volume = null,Object? muted = null,}) {
  return _then(_VolumeState(
volume: null == volume ? _self.volume : volume // ignore: cast_nullable_to_non_nullable
as int,muted: null == muted ? _self.muted : muted // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

// dart format on
