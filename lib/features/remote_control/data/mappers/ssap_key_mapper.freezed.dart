// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'ssap_key_mapper.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$WifiCommand {





@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is WifiCommand);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'WifiCommand()';
}


}

/// @nodoc
class $WifiCommandCopyWith<$Res>  {
$WifiCommandCopyWith(WifiCommand _, $Res Function(WifiCommand) __);
}


/// Adds pattern-matching-related methods to [WifiCommand].
extension WifiCommandPatterns on WifiCommand {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( WifiRequest value)?  request,TResult Function( WifiPointerButton value)?  pointerButton,required TResult orElse(),}){
final _that = this;
switch (_that) {
case WifiRequest() when request != null:
return request(_that);case WifiPointerButton() when pointerButton != null:
return pointerButton(_that);case _:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( WifiRequest value)  request,required TResult Function( WifiPointerButton value)  pointerButton,}){
final _that = this;
switch (_that) {
case WifiRequest():
return request(_that);case WifiPointerButton():
return pointerButton(_that);}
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( WifiRequest value)?  request,TResult? Function( WifiPointerButton value)?  pointerButton,}){
final _that = this;
switch (_that) {
case WifiRequest() when request != null:
return request(_that);case WifiPointerButton() when pointerButton != null:
return pointerButton(_that);case _:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function( String uri,  Map<String, dynamic> payload)?  request,TResult Function( String name)?  pointerButton,required TResult orElse(),}) {final _that = this;
switch (_that) {
case WifiRequest() when request != null:
return request(_that.uri,_that.payload);case WifiPointerButton() when pointerButton != null:
return pointerButton(_that.name);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function( String uri,  Map<String, dynamic> payload)  request,required TResult Function( String name)  pointerButton,}) {final _that = this;
switch (_that) {
case WifiRequest():
return request(_that.uri,_that.payload);case WifiPointerButton():
return pointerButton(_that.name);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function( String uri,  Map<String, dynamic> payload)?  request,TResult? Function( String name)?  pointerButton,}) {final _that = this;
switch (_that) {
case WifiRequest() when request != null:
return request(_that.uri,_that.payload);case WifiPointerButton() when pointerButton != null:
return pointerButton(_that.name);case _:
  return null;

}
}

}

/// @nodoc


class WifiRequest implements WifiCommand {
  const WifiRequest({required this.uri, required  Map<String, dynamic> payload}): _payload = payload;
  

 final  String uri;
 final  Map<String, dynamic> _payload;
 Map<String, dynamic> get payload {
  if (_payload is EqualUnmodifiableMapView) return _payload;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(_payload);
}


/// Create a copy of WifiCommand
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$WifiRequestCopyWith<WifiRequest> get copyWith => _$WifiRequestCopyWithImpl<WifiRequest>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is WifiRequest&&(identical(other.uri, uri) || other.uri == uri)&&const DeepCollectionEquality().equals(other.payload, _payload));
}


@override
int get hashCode {
    return Object.hash(runtimeType,uri,const DeepCollectionEquality().hash(_payload));
}

@override
String toString() {
    return 'WifiCommand.request(uri: $uri, payload: $payload)';
}


}

/// @nodoc
abstract mixin class $WifiRequestCopyWith<$Res> implements $WifiCommandCopyWith<$Res> {
  factory $WifiRequestCopyWith(WifiRequest value, $Res Function(WifiRequest) _then) = _$WifiRequestCopyWithImpl;
@useResult
$Res call({
 String uri, Map<String, dynamic> payload
});




}
/// @nodoc
class _$WifiRequestCopyWithImpl<$Res>
    implements $WifiRequestCopyWith<$Res> {
  _$WifiRequestCopyWithImpl(this._self, this._then);

  final WifiRequest _self;
  final $Res Function(WifiRequest) _then;

/// Create a copy of WifiCommand
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? uri = null,Object? payload = null,}) {
  return _then(WifiRequest(
uri: null == uri ? _self.uri : uri // ignore: cast_nullable_to_non_nullable
as String,payload: null == payload ? _self._payload : payload // ignore: cast_nullable_to_non_nullable
as Map<String, dynamic>,
  ));
}


}

/// @nodoc


class WifiPointerButton implements WifiCommand {
  const WifiPointerButton(this.name);
  

 final  String name;

/// Create a copy of WifiCommand
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$WifiPointerButtonCopyWith<WifiPointerButton> get copyWith => _$WifiPointerButtonCopyWithImpl<WifiPointerButton>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is WifiPointerButton&&(identical(other.name, name) || other.name == name));
}


@override
int get hashCode {
    return Object.hash(runtimeType,name);
}

@override
String toString() {
    return 'WifiCommand.pointerButton(name: $name)';
}


}

/// @nodoc
abstract mixin class $WifiPointerButtonCopyWith<$Res> implements $WifiCommandCopyWith<$Res> {
  factory $WifiPointerButtonCopyWith(WifiPointerButton value, $Res Function(WifiPointerButton) _then) = _$WifiPointerButtonCopyWithImpl;
@useResult
$Res call({
 String name
});




}
/// @nodoc
class _$WifiPointerButtonCopyWithImpl<$Res>
    implements $WifiPointerButtonCopyWith<$Res> {
  _$WifiPointerButtonCopyWithImpl(this._self, this._then);

  final WifiPointerButton _self;
  final $Res Function(WifiPointerButton) _then;

/// Create a copy of WifiCommand
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? name = null,}) {
  return _then(WifiPointerButton(
null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

// dart format on
