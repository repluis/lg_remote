// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'failures.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$Failure {





@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is Failure);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'Failure()';
}


}

/// @nodoc
class $FailureCopyWith<$Res>  {
$FailureCopyWith(Failure _, $Res Function(Failure) __);
}


/// Adds pattern-matching-related methods to [Failure].
extension FailurePatterns on Failure {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( NoChannelAvailable value)?  noChannelAvailable,TResult Function( IrNotSupported value)?  irNotSupported,TResult Function( TvNotReachable value)?  tvNotReachable,TResult Function( TvRejectedPairing value)?  tvRejectedPairing,TResult Function( NotPaired value)?  notPaired,TResult Function( Timeout value)?  timeout,TResult Function( UnsupportedKey value)?  unsupportedKey,TResult Function( Unexpected value)?  unexpected,required TResult orElse(),}){
final _that = this;
switch (_that) {
case NoChannelAvailable() when noChannelAvailable != null:
return noChannelAvailable(_that);case IrNotSupported() when irNotSupported != null:
return irNotSupported(_that);case TvNotReachable() when tvNotReachable != null:
return tvNotReachable(_that);case TvRejectedPairing() when tvRejectedPairing != null:
return tvRejectedPairing(_that);case NotPaired() when notPaired != null:
return notPaired(_that);case Timeout() when timeout != null:
return timeout(_that);case UnsupportedKey() when unsupportedKey != null:
return unsupportedKey(_that);case Unexpected() when unexpected != null:
return unexpected(_that);case _:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( NoChannelAvailable value)  noChannelAvailable,required TResult Function( IrNotSupported value)  irNotSupported,required TResult Function( TvNotReachable value)  tvNotReachable,required TResult Function( TvRejectedPairing value)  tvRejectedPairing,required TResult Function( NotPaired value)  notPaired,required TResult Function( Timeout value)  timeout,required TResult Function( UnsupportedKey value)  unsupportedKey,required TResult Function( Unexpected value)  unexpected,}){
final _that = this;
switch (_that) {
case NoChannelAvailable():
return noChannelAvailable(_that);case IrNotSupported():
return irNotSupported(_that);case TvNotReachable():
return tvNotReachable(_that);case TvRejectedPairing():
return tvRejectedPairing(_that);case NotPaired():
return notPaired(_that);case Timeout():
return timeout(_that);case UnsupportedKey():
return unsupportedKey(_that);case Unexpected():
return unexpected(_that);}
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( NoChannelAvailable value)?  noChannelAvailable,TResult? Function( IrNotSupported value)?  irNotSupported,TResult? Function( TvNotReachable value)?  tvNotReachable,TResult? Function( TvRejectedPairing value)?  tvRejectedPairing,TResult? Function( NotPaired value)?  notPaired,TResult? Function( Timeout value)?  timeout,TResult? Function( UnsupportedKey value)?  unsupportedKey,TResult? Function( Unexpected value)?  unexpected,}){
final _that = this;
switch (_that) {
case NoChannelAvailable() when noChannelAvailable != null:
return noChannelAvailable(_that);case IrNotSupported() when irNotSupported != null:
return irNotSupported(_that);case TvNotReachable() when tvNotReachable != null:
return tvNotReachable(_that);case TvRejectedPairing() when tvRejectedPairing != null:
return tvRejectedPairing(_that);case NotPaired() when notPaired != null:
return notPaired(_that);case Timeout() when timeout != null:
return timeout(_that);case UnsupportedKey() when unsupportedKey != null:
return unsupportedKey(_that);case Unexpected() when unexpected != null:
return unexpected(_that);case _:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function()?  noChannelAvailable,TResult Function()?  irNotSupported,TResult Function()?  tvNotReachable,TResult Function()?  tvRejectedPairing,TResult Function()?  notPaired,TResult Function( ChannelKind channel)?  timeout,TResult Function( String keyName,  ChannelKind channel)?  unsupportedKey,TResult Function( String message)?  unexpected,required TResult orElse(),}) {final _that = this;
switch (_that) {
case NoChannelAvailable() when noChannelAvailable != null:
return noChannelAvailable();case IrNotSupported() when irNotSupported != null:
return irNotSupported();case TvNotReachable() when tvNotReachable != null:
return tvNotReachable();case TvRejectedPairing() when tvRejectedPairing != null:
return tvRejectedPairing();case NotPaired() when notPaired != null:
return notPaired();case Timeout() when timeout != null:
return timeout(_that.channel);case UnsupportedKey() when unsupportedKey != null:
return unsupportedKey(_that.keyName,_that.channel);case Unexpected() when unexpected != null:
return unexpected(_that.message);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function()  noChannelAvailable,required TResult Function()  irNotSupported,required TResult Function()  tvNotReachable,required TResult Function()  tvRejectedPairing,required TResult Function()  notPaired,required TResult Function( ChannelKind channel)  timeout,required TResult Function( String keyName,  ChannelKind channel)  unsupportedKey,required TResult Function( String message)  unexpected,}) {final _that = this;
switch (_that) {
case NoChannelAvailable():
return noChannelAvailable();case IrNotSupported():
return irNotSupported();case TvNotReachable():
return tvNotReachable();case TvRejectedPairing():
return tvRejectedPairing();case NotPaired():
return notPaired();case Timeout():
return timeout(_that.channel);case UnsupportedKey():
return unsupportedKey(_that.keyName,_that.channel);case Unexpected():
return unexpected(_that.message);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function()?  noChannelAvailable,TResult? Function()?  irNotSupported,TResult? Function()?  tvNotReachable,TResult? Function()?  tvRejectedPairing,TResult? Function()?  notPaired,TResult? Function( ChannelKind channel)?  timeout,TResult? Function( String keyName,  ChannelKind channel)?  unsupportedKey,TResult? Function( String message)?  unexpected,}) {final _that = this;
switch (_that) {
case NoChannelAvailable() when noChannelAvailable != null:
return noChannelAvailable();case IrNotSupported() when irNotSupported != null:
return irNotSupported();case TvNotReachable() when tvNotReachable != null:
return tvNotReachable();case TvRejectedPairing() when tvRejectedPairing != null:
return tvRejectedPairing();case NotPaired() when notPaired != null:
return notPaired();case Timeout() when timeout != null:
return timeout(_that.channel);case UnsupportedKey() when unsupportedKey != null:
return unsupportedKey(_that.keyName,_that.channel);case Unexpected() when unexpected != null:
return unexpected(_that.message);case _:
  return null;

}
}

}

/// @nodoc


class NoChannelAvailable implements Failure {
  const NoChannelAvailable();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is NoChannelAvailable);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'Failure.noChannelAvailable()';
}


}




/// @nodoc


class IrNotSupported implements Failure {
  const IrNotSupported();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is IrNotSupported);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'Failure.irNotSupported()';
}


}




/// @nodoc


class TvNotReachable implements Failure {
  const TvNotReachable();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is TvNotReachable);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'Failure.tvNotReachable()';
}


}




/// @nodoc


class TvRejectedPairing implements Failure {
  const TvRejectedPairing();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is TvRejectedPairing);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'Failure.tvRejectedPairing()';
}


}




/// @nodoc


class NotPaired implements Failure {
  const NotPaired();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is NotPaired);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'Failure.notPaired()';
}


}




/// @nodoc


class Timeout implements Failure {
  const Timeout(this.channel);
  

 final  ChannelKind channel;

/// Create a copy of Failure
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$TimeoutCopyWith<Timeout> get copyWith => _$TimeoutCopyWithImpl<Timeout>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is Timeout&&(identical(other.channel, channel) || other.channel == channel));
}


@override
int get hashCode {
    return Object.hash(runtimeType,channel);
}

@override
String toString() {
    return 'Failure.timeout(channel: $channel)';
}


}

/// @nodoc
abstract mixin class $TimeoutCopyWith<$Res> implements $FailureCopyWith<$Res> {
  factory $TimeoutCopyWith(Timeout value, $Res Function(Timeout) _then) = _$TimeoutCopyWithImpl;
@useResult
$Res call({
 ChannelKind channel
});




}
/// @nodoc
class _$TimeoutCopyWithImpl<$Res>
    implements $TimeoutCopyWith<$Res> {
  _$TimeoutCopyWithImpl(this._self, this._then);

  final Timeout _self;
  final $Res Function(Timeout) _then;

/// Create a copy of Failure
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? channel = null,}) {
  return _then(Timeout(
null == channel ? _self.channel : channel // ignore: cast_nullable_to_non_nullable
as ChannelKind,
  ));
}


}

/// @nodoc


class UnsupportedKey implements Failure {
  const UnsupportedKey(this.keyName, this.channel);
  

 final  String keyName;
 final  ChannelKind channel;

/// Create a copy of Failure
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$UnsupportedKeyCopyWith<UnsupportedKey> get copyWith => _$UnsupportedKeyCopyWithImpl<UnsupportedKey>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is UnsupportedKey&&(identical(other.keyName, keyName) || other.keyName == keyName)&&(identical(other.channel, channel) || other.channel == channel));
}


@override
int get hashCode {
    return Object.hash(runtimeType,keyName,channel);
}

@override
String toString() {
    return 'Failure.unsupportedKey(keyName: $keyName, channel: $channel)';
}


}

/// @nodoc
abstract mixin class $UnsupportedKeyCopyWith<$Res> implements $FailureCopyWith<$Res> {
  factory $UnsupportedKeyCopyWith(UnsupportedKey value, $Res Function(UnsupportedKey) _then) = _$UnsupportedKeyCopyWithImpl;
@useResult
$Res call({
 String keyName, ChannelKind channel
});




}
/// @nodoc
class _$UnsupportedKeyCopyWithImpl<$Res>
    implements $UnsupportedKeyCopyWith<$Res> {
  _$UnsupportedKeyCopyWithImpl(this._self, this._then);

  final UnsupportedKey _self;
  final $Res Function(UnsupportedKey) _then;

/// Create a copy of Failure
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? keyName = null,Object? channel = null,}) {
  return _then(UnsupportedKey(
null == keyName ? _self.keyName : keyName // ignore: cast_nullable_to_non_nullable
as String,null == channel ? _self.channel : channel // ignore: cast_nullable_to_non_nullable
as ChannelKind,
  ));
}


}

/// @nodoc


class Unexpected implements Failure {
  const Unexpected(this.message);
  

 final  String message;

/// Create a copy of Failure
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$UnexpectedCopyWith<Unexpected> get copyWith => _$UnexpectedCopyWithImpl<Unexpected>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is Unexpected&&(identical(other.message, message) || other.message == message));
}


@override
int get hashCode {
    return Object.hash(runtimeType,message);
}

@override
String toString() {
    return 'Failure.unexpected(message: $message)';
}


}

/// @nodoc
abstract mixin class $UnexpectedCopyWith<$Res> implements $FailureCopyWith<$Res> {
  factory $UnexpectedCopyWith(Unexpected value, $Res Function(Unexpected) _then) = _$UnexpectedCopyWithImpl;
@useResult
$Res call({
 String message
});




}
/// @nodoc
class _$UnexpectedCopyWithImpl<$Res>
    implements $UnexpectedCopyWith<$Res> {
  _$UnexpectedCopyWithImpl(this._self, this._then);

  final Unexpected _self;
  final $Res Function(Unexpected) _then;

/// Create a copy of Failure
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? message = null,}) {
  return _then(Unexpected(
null == message ? _self.message : message // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

// dart format on
