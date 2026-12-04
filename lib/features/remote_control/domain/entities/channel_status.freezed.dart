// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'channel_status.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$ChannelStatus {





@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is ChannelStatus);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'ChannelStatus()';
}


}

/// @nodoc
class $ChannelStatusCopyWith<$Res>  {
$ChannelStatusCopyWith(ChannelStatus _, $Res Function(ChannelStatus) __);
}


/// Adds pattern-matching-related methods to [ChannelStatus].
extension ChannelStatusPatterns on ChannelStatus {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( ChannelStatusAvailable value)?  available,TResult Function( ChannelStatusConnecting value)?  connecting,TResult Function( ChannelStatusUnavailable value)?  unavailable,required TResult orElse(),}){
final _that = this;
switch (_that) {
case ChannelStatusAvailable() when available != null:
return available(_that);case ChannelStatusConnecting() when connecting != null:
return connecting(_that);case ChannelStatusUnavailable() when unavailable != null:
return unavailable(_that);case _:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( ChannelStatusAvailable value)  available,required TResult Function( ChannelStatusConnecting value)  connecting,required TResult Function( ChannelStatusUnavailable value)  unavailable,}){
final _that = this;
switch (_that) {
case ChannelStatusAvailable():
return available(_that);case ChannelStatusConnecting():
return connecting(_that);case ChannelStatusUnavailable():
return unavailable(_that);}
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( ChannelStatusAvailable value)?  available,TResult? Function( ChannelStatusConnecting value)?  connecting,TResult? Function( ChannelStatusUnavailable value)?  unavailable,}){
final _that = this;
switch (_that) {
case ChannelStatusAvailable() when available != null:
return available(_that);case ChannelStatusConnecting() when connecting != null:
return connecting(_that);case ChannelStatusUnavailable() when unavailable != null:
return unavailable(_that);case _:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function()?  available,TResult Function()?  connecting,TResult Function( String reason)?  unavailable,required TResult orElse(),}) {final _that = this;
switch (_that) {
case ChannelStatusAvailable() when available != null:
return available();case ChannelStatusConnecting() when connecting != null:
return connecting();case ChannelStatusUnavailable() when unavailable != null:
return unavailable(_that.reason);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function()  available,required TResult Function()  connecting,required TResult Function( String reason)  unavailable,}) {final _that = this;
switch (_that) {
case ChannelStatusAvailable():
return available();case ChannelStatusConnecting():
return connecting();case ChannelStatusUnavailable():
return unavailable(_that.reason);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function()?  available,TResult? Function()?  connecting,TResult? Function( String reason)?  unavailable,}) {final _that = this;
switch (_that) {
case ChannelStatusAvailable() when available != null:
return available();case ChannelStatusConnecting() when connecting != null:
return connecting();case ChannelStatusUnavailable() when unavailable != null:
return unavailable(_that.reason);case _:
  return null;

}
}

}

/// @nodoc


class ChannelStatusAvailable implements ChannelStatus {
  const ChannelStatusAvailable();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is ChannelStatusAvailable);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'ChannelStatus.available()';
}


}




/// @nodoc


class ChannelStatusConnecting implements ChannelStatus {
  const ChannelStatusConnecting();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is ChannelStatusConnecting);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'ChannelStatus.connecting()';
}


}




/// @nodoc


class ChannelStatusUnavailable implements ChannelStatus {
  const ChannelStatusUnavailable(this.reason);
  

 final  String reason;

/// Create a copy of ChannelStatus
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ChannelStatusUnavailableCopyWith<ChannelStatusUnavailable> get copyWith => _$ChannelStatusUnavailableCopyWithImpl<ChannelStatusUnavailable>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is ChannelStatusUnavailable&&(identical(other.reason, reason) || other.reason == reason));
}


@override
int get hashCode {
    return Object.hash(runtimeType,reason);
}

@override
String toString() {
    return 'ChannelStatus.unavailable(reason: $reason)';
}


}

/// @nodoc
abstract mixin class $ChannelStatusUnavailableCopyWith<$Res> implements $ChannelStatusCopyWith<$Res> {
  factory $ChannelStatusUnavailableCopyWith(ChannelStatusUnavailable value, $Res Function(ChannelStatusUnavailable) _then) = _$ChannelStatusUnavailableCopyWithImpl;
@useResult
$Res call({
 String reason
});




}
/// @nodoc
class _$ChannelStatusUnavailableCopyWithImpl<$Res>
    implements $ChannelStatusUnavailableCopyWith<$Res> {
  _$ChannelStatusUnavailableCopyWithImpl(this._self, this._then);

  final ChannelStatusUnavailable _self;
  final $Res Function(ChannelStatusUnavailable) _then;

/// Create a copy of ChannelStatus
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? reason = null,}) {
  return _then(ChannelStatusUnavailable(
null == reason ? _self.reason : reason // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

// dart format on
