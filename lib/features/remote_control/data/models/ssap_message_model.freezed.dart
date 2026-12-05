// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'ssap_message_model.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$SsapMessage {

 String get id;
/// Create a copy of SsapMessage
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SsapMessageCopyWith<SsapMessage> get copyWith => _$SsapMessageCopyWithImpl<SsapMessage>(this as SsapMessage, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as SsapMessage;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SsapMessage&&(identical(other.id, _this.id) || other.id == _this.id));
}


@override
int get hashCode {
  final _this = this as SsapMessage;
  return Object.hash(runtimeType,_this.id);
}

@override
String toString() {
  final _this = this as SsapMessage;
  return 'SsapMessage(id: ${_this.id})';
}


}

/// @nodoc
abstract mixin class $SsapMessageCopyWith<$Res>  {
  factory $SsapMessageCopyWith(SsapMessage value, $Res Function(SsapMessage) _then) = _$SsapMessageCopyWithImpl;
@useResult
$Res call({
 String id
});




}
/// @nodoc
class _$SsapMessageCopyWithImpl<$Res>
    implements $SsapMessageCopyWith<$Res> {
  _$SsapMessageCopyWithImpl(this._self, this._then);

  final SsapMessage _self;
  final $Res Function(SsapMessage) _then;

/// Create a copy of SsapMessage
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,}) {
  return _then(_self.copyWith(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [SsapMessage].
extension SsapMessagePatterns on SsapMessage {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( SsapRequest value)?  request,TResult Function( SsapSubscribe value)?  subscribe,TResult Function( SsapRegister value)?  register,TResult Function( SsapResponse value)?  response,TResult Function( SsapRegistered value)?  registered,TResult Function( SsapError value)?  error,required TResult orElse(),}){
final _that = this;
switch (_that) {
case SsapRequest() when request != null:
return request(_that);case SsapSubscribe() when subscribe != null:
return subscribe(_that);case SsapRegister() when register != null:
return register(_that);case SsapResponse() when response != null:
return response(_that);case SsapRegistered() when registered != null:
return registered(_that);case SsapError() when error != null:
return error(_that);case _:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( SsapRequest value)  request,required TResult Function( SsapSubscribe value)  subscribe,required TResult Function( SsapRegister value)  register,required TResult Function( SsapResponse value)  response,required TResult Function( SsapRegistered value)  registered,required TResult Function( SsapError value)  error,}){
final _that = this;
switch (_that) {
case SsapRequest():
return request(_that);case SsapSubscribe():
return subscribe(_that);case SsapRegister():
return register(_that);case SsapResponse():
return response(_that);case SsapRegistered():
return registered(_that);case SsapError():
return error(_that);}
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( SsapRequest value)?  request,TResult? Function( SsapSubscribe value)?  subscribe,TResult? Function( SsapRegister value)?  register,TResult? Function( SsapResponse value)?  response,TResult? Function( SsapRegistered value)?  registered,TResult? Function( SsapError value)?  error,}){
final _that = this;
switch (_that) {
case SsapRequest() when request != null:
return request(_that);case SsapSubscribe() when subscribe != null:
return subscribe(_that);case SsapRegister() when register != null:
return register(_that);case SsapResponse() when response != null:
return response(_that);case SsapRegistered() when registered != null:
return registered(_that);case SsapError() when error != null:
return error(_that);case _:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function( String id,  String uri,  Map<String, dynamic> payload)?  request,TResult Function( String id,  String uri)?  subscribe,TResult Function( String id,  bool forcePairing,  String pairingType,  String? clientKey,  Map<String, Object> manifest)?  register,TResult Function( String id,  Map<String, dynamic> payload)?  response,TResult Function( String id,  String clientKey)?  registered,TResult Function( String id,  String errorCode,  String errorText)?  error,required TResult orElse(),}) {final _that = this;
switch (_that) {
case SsapRequest() when request != null:
return request(_that.id,_that.uri,_that.payload);case SsapSubscribe() when subscribe != null:
return subscribe(_that.id,_that.uri);case SsapRegister() when register != null:
return register(_that.id,_that.forcePairing,_that.pairingType,_that.clientKey,_that.manifest);case SsapResponse() when response != null:
return response(_that.id,_that.payload);case SsapRegistered() when registered != null:
return registered(_that.id,_that.clientKey);case SsapError() when error != null:
return error(_that.id,_that.errorCode,_that.errorText);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function( String id,  String uri,  Map<String, dynamic> payload)  request,required TResult Function( String id,  String uri)  subscribe,required TResult Function( String id,  bool forcePairing,  String pairingType,  String? clientKey,  Map<String, Object> manifest)  register,required TResult Function( String id,  Map<String, dynamic> payload)  response,required TResult Function( String id,  String clientKey)  registered,required TResult Function( String id,  String errorCode,  String errorText)  error,}) {final _that = this;
switch (_that) {
case SsapRequest():
return request(_that.id,_that.uri,_that.payload);case SsapSubscribe():
return subscribe(_that.id,_that.uri);case SsapRegister():
return register(_that.id,_that.forcePairing,_that.pairingType,_that.clientKey,_that.manifest);case SsapResponse():
return response(_that.id,_that.payload);case SsapRegistered():
return registered(_that.id,_that.clientKey);case SsapError():
return error(_that.id,_that.errorCode,_that.errorText);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function( String id,  String uri,  Map<String, dynamic> payload)?  request,TResult? Function( String id,  String uri)?  subscribe,TResult? Function( String id,  bool forcePairing,  String pairingType,  String? clientKey,  Map<String, Object> manifest)?  register,TResult? Function( String id,  Map<String, dynamic> payload)?  response,TResult? Function( String id,  String clientKey)?  registered,TResult? Function( String id,  String errorCode,  String errorText)?  error,}) {final _that = this;
switch (_that) {
case SsapRequest() when request != null:
return request(_that.id,_that.uri,_that.payload);case SsapSubscribe() when subscribe != null:
return subscribe(_that.id,_that.uri);case SsapRegister() when register != null:
return register(_that.id,_that.forcePairing,_that.pairingType,_that.clientKey,_that.manifest);case SsapResponse() when response != null:
return response(_that.id,_that.payload);case SsapRegistered() when registered != null:
return registered(_that.id,_that.clientKey);case SsapError() when error != null:
return error(_that.id,_that.errorCode,_that.errorText);case _:
  return null;

}
}

}

/// @nodoc


class SsapRequest implements SsapMessage {
  const SsapRequest({required this.id, required this.uri,  Map<String, dynamic> payload = const {}}): _payload = payload;
  

@override final  String id;
 final  String uri;
 final  Map<String, dynamic> _payload;
@JsonKey() Map<String, dynamic> get payload {
  if (_payload is EqualUnmodifiableMapView) return _payload;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(_payload);
}


/// Create a copy of SsapMessage
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SsapRequestCopyWith<SsapRequest> get copyWith => _$SsapRequestCopyWithImpl<SsapRequest>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is SsapRequest&&(identical(other.id, id) || other.id == id)&&(identical(other.uri, uri) || other.uri == uri)&&const DeepCollectionEquality().equals(other.payload, _payload));
}


@override
int get hashCode {
    return Object.hash(runtimeType,id,uri,const DeepCollectionEquality().hash(_payload));
}

@override
String toString() {
    return 'SsapMessage.request(id: $id, uri: $uri, payload: $payload)';
}


}

/// @nodoc
abstract mixin class $SsapRequestCopyWith<$Res> implements $SsapMessageCopyWith<$Res> {
  factory $SsapRequestCopyWith(SsapRequest value, $Res Function(SsapRequest) _then) = _$SsapRequestCopyWithImpl;
@override @useResult
$Res call({
 String id, String uri, Map<String, dynamic> payload
});




}
/// @nodoc
class _$SsapRequestCopyWithImpl<$Res>
    implements $SsapRequestCopyWith<$Res> {
  _$SsapRequestCopyWithImpl(this._self, this._then);

  final SsapRequest _self;
  final $Res Function(SsapRequest) _then;

/// Create a copy of SsapMessage
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? uri = null,Object? payload = null,}) {
  return _then(SsapRequest(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,uri: null == uri ? _self.uri : uri // ignore: cast_nullable_to_non_nullable
as String,payload: null == payload ? _self._payload : payload // ignore: cast_nullable_to_non_nullable
as Map<String, dynamic>,
  ));
}


}

/// @nodoc


class SsapSubscribe implements SsapMessage {
  const SsapSubscribe({required this.id, required this.uri});
  

@override final  String id;
 final  String uri;

/// Create a copy of SsapMessage
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SsapSubscribeCopyWith<SsapSubscribe> get copyWith => _$SsapSubscribeCopyWithImpl<SsapSubscribe>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is SsapSubscribe&&(identical(other.id, id) || other.id == id)&&(identical(other.uri, uri) || other.uri == uri));
}


@override
int get hashCode {
    return Object.hash(runtimeType,id,uri);
}

@override
String toString() {
    return 'SsapMessage.subscribe(id: $id, uri: $uri)';
}


}

/// @nodoc
abstract mixin class $SsapSubscribeCopyWith<$Res> implements $SsapMessageCopyWith<$Res> {
  factory $SsapSubscribeCopyWith(SsapSubscribe value, $Res Function(SsapSubscribe) _then) = _$SsapSubscribeCopyWithImpl;
@override @useResult
$Res call({
 String id, String uri
});




}
/// @nodoc
class _$SsapSubscribeCopyWithImpl<$Res>
    implements $SsapSubscribeCopyWith<$Res> {
  _$SsapSubscribeCopyWithImpl(this._self, this._then);

  final SsapSubscribe _self;
  final $Res Function(SsapSubscribe) _then;

/// Create a copy of SsapMessage
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? uri = null,}) {
  return _then(SsapSubscribe(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,uri: null == uri ? _self.uri : uri // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

/// @nodoc


class SsapRegister implements SsapMessage {
  const SsapRegister({this.id = 'register_0', this.forcePairing = false, this.pairingType = 'PROMPT', this.clientKey, required  Map<String, Object> manifest}): _manifest = manifest;
  

@override@JsonKey() final  String id;
@JsonKey() final  bool forcePairing;
@JsonKey() final  String pairingType;
 final  String? clientKey;
 final  Map<String, Object> _manifest;
 Map<String, Object> get manifest {
  if (_manifest is EqualUnmodifiableMapView) return _manifest;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(_manifest);
}


/// Create a copy of SsapMessage
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SsapRegisterCopyWith<SsapRegister> get copyWith => _$SsapRegisterCopyWithImpl<SsapRegister>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is SsapRegister&&(identical(other.id, id) || other.id == id)&&(identical(other.forcePairing, forcePairing) || other.forcePairing == forcePairing)&&(identical(other.pairingType, pairingType) || other.pairingType == pairingType)&&(identical(other.clientKey, clientKey) || other.clientKey == clientKey)&&const DeepCollectionEquality().equals(other.manifest, _manifest));
}


@override
int get hashCode {
    return Object.hash(runtimeType,id,forcePairing,pairingType,clientKey,const DeepCollectionEquality().hash(_manifest));
}

@override
String toString() {
    return 'SsapMessage.register(id: $id, forcePairing: $forcePairing, pairingType: $pairingType, clientKey: $clientKey, manifest: $manifest)';
}


}

/// @nodoc
abstract mixin class $SsapRegisterCopyWith<$Res> implements $SsapMessageCopyWith<$Res> {
  factory $SsapRegisterCopyWith(SsapRegister value, $Res Function(SsapRegister) _then) = _$SsapRegisterCopyWithImpl;
@override @useResult
$Res call({
 String id, bool forcePairing, String pairingType, String? clientKey, Map<String, Object> manifest
});




}
/// @nodoc
class _$SsapRegisterCopyWithImpl<$Res>
    implements $SsapRegisterCopyWith<$Res> {
  _$SsapRegisterCopyWithImpl(this._self, this._then);

  final SsapRegister _self;
  final $Res Function(SsapRegister) _then;

/// Create a copy of SsapMessage
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? forcePairing = null,Object? pairingType = null,Object? clientKey = freezed,Object? manifest = null,}) {
  return _then(SsapRegister(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,forcePairing: null == forcePairing ? _self.forcePairing : forcePairing // ignore: cast_nullable_to_non_nullable
as bool,pairingType: null == pairingType ? _self.pairingType : pairingType // ignore: cast_nullable_to_non_nullable
as String,clientKey: freezed == clientKey ? _self.clientKey : clientKey // ignore: cast_nullable_to_non_nullable
as String?,manifest: null == manifest ? _self._manifest : manifest // ignore: cast_nullable_to_non_nullable
as Map<String, Object>,
  ));
}


}

/// @nodoc


class SsapResponse implements SsapMessage {
  const SsapResponse({required this.id, required  Map<String, dynamic> payload}): _payload = payload;
  

@override final  String id;
 final  Map<String, dynamic> _payload;
 Map<String, dynamic> get payload {
  if (_payload is EqualUnmodifiableMapView) return _payload;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(_payload);
}


/// Create a copy of SsapMessage
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SsapResponseCopyWith<SsapResponse> get copyWith => _$SsapResponseCopyWithImpl<SsapResponse>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is SsapResponse&&(identical(other.id, id) || other.id == id)&&const DeepCollectionEquality().equals(other.payload, _payload));
}


@override
int get hashCode {
    return Object.hash(runtimeType,id,const DeepCollectionEquality().hash(_payload));
}

@override
String toString() {
    return 'SsapMessage.response(id: $id, payload: $payload)';
}


}

/// @nodoc
abstract mixin class $SsapResponseCopyWith<$Res> implements $SsapMessageCopyWith<$Res> {
  factory $SsapResponseCopyWith(SsapResponse value, $Res Function(SsapResponse) _then) = _$SsapResponseCopyWithImpl;
@override @useResult
$Res call({
 String id, Map<String, dynamic> payload
});




}
/// @nodoc
class _$SsapResponseCopyWithImpl<$Res>
    implements $SsapResponseCopyWith<$Res> {
  _$SsapResponseCopyWithImpl(this._self, this._then);

  final SsapResponse _self;
  final $Res Function(SsapResponse) _then;

/// Create a copy of SsapMessage
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? payload = null,}) {
  return _then(SsapResponse(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,payload: null == payload ? _self._payload : payload // ignore: cast_nullable_to_non_nullable
as Map<String, dynamic>,
  ));
}


}

/// @nodoc


class SsapRegistered implements SsapMessage {
  const SsapRegistered({required this.id, required this.clientKey});
  

@override final  String id;
 final  String clientKey;

/// Create a copy of SsapMessage
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SsapRegisteredCopyWith<SsapRegistered> get copyWith => _$SsapRegisteredCopyWithImpl<SsapRegistered>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is SsapRegistered&&(identical(other.id, id) || other.id == id)&&(identical(other.clientKey, clientKey) || other.clientKey == clientKey));
}


@override
int get hashCode {
    return Object.hash(runtimeType,id,clientKey);
}

@override
String toString() {
    return 'SsapMessage.registered(id: $id, clientKey: $clientKey)';
}


}

/// @nodoc
abstract mixin class $SsapRegisteredCopyWith<$Res> implements $SsapMessageCopyWith<$Res> {
  factory $SsapRegisteredCopyWith(SsapRegistered value, $Res Function(SsapRegistered) _then) = _$SsapRegisteredCopyWithImpl;
@override @useResult
$Res call({
 String id, String clientKey
});




}
/// @nodoc
class _$SsapRegisteredCopyWithImpl<$Res>
    implements $SsapRegisteredCopyWith<$Res> {
  _$SsapRegisteredCopyWithImpl(this._self, this._then);

  final SsapRegistered _self;
  final $Res Function(SsapRegistered) _then;

/// Create a copy of SsapMessage
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? clientKey = null,}) {
  return _then(SsapRegistered(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,clientKey: null == clientKey ? _self.clientKey : clientKey // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

/// @nodoc


class SsapError implements SsapMessage {
  const SsapError({required this.id, required this.errorCode, required this.errorText});
  

@override final  String id;
 final  String errorCode;
 final  String errorText;

/// Create a copy of SsapMessage
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SsapErrorCopyWith<SsapError> get copyWith => _$SsapErrorCopyWithImpl<SsapError>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is SsapError&&(identical(other.id, id) || other.id == id)&&(identical(other.errorCode, errorCode) || other.errorCode == errorCode)&&(identical(other.errorText, errorText) || other.errorText == errorText));
}


@override
int get hashCode {
    return Object.hash(runtimeType,id,errorCode,errorText);
}

@override
String toString() {
    return 'SsapMessage.error(id: $id, errorCode: $errorCode, errorText: $errorText)';
}


}

/// @nodoc
abstract mixin class $SsapErrorCopyWith<$Res> implements $SsapMessageCopyWith<$Res> {
  factory $SsapErrorCopyWith(SsapError value, $Res Function(SsapError) _then) = _$SsapErrorCopyWithImpl;
@override @useResult
$Res call({
 String id, String errorCode, String errorText
});




}
/// @nodoc
class _$SsapErrorCopyWithImpl<$Res>
    implements $SsapErrorCopyWith<$Res> {
  _$SsapErrorCopyWithImpl(this._self, this._then);

  final SsapError _self;
  final $Res Function(SsapError) _then;

/// Create a copy of SsapMessage
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? errorCode = null,Object? errorText = null,}) {
  return _then(SsapError(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,errorCode: null == errorCode ? _self.errorCode : errorCode // ignore: cast_nullable_to_non_nullable
as String,errorText: null == errorText ? _self.errorText : errorText // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

/// @nodoc
mixin _$PairingResult {





@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is PairingResult);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'PairingResult()';
}


}

/// @nodoc
class $PairingResultCopyWith<$Res>  {
$PairingResultCopyWith(PairingResult _, $Res Function(PairingResult) __);
}


/// Adds pattern-matching-related methods to [PairingResult].
extension PairingResultPatterns on PairingResult {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( _PairingConnecting value)?  connecting,TResult Function( _PairingWaitingUser value)?  waitingUser,TResult Function( _PairingRegistered value)?  registered,TResult Function( _PairingRejected value)?  rejected,TResult Function( _PairingTimeout value)?  timeout,TResult Function( _PairingError value)?  error,required TResult orElse(),}){
final _that = this;
switch (_that) {
case _PairingConnecting() when connecting != null:
return connecting(_that);case _PairingWaitingUser() when waitingUser != null:
return waitingUser(_that);case _PairingRegistered() when registered != null:
return registered(_that);case _PairingRejected() when rejected != null:
return rejected(_that);case _PairingTimeout() when timeout != null:
return timeout(_that);case _PairingError() when error != null:
return error(_that);case _:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( _PairingConnecting value)  connecting,required TResult Function( _PairingWaitingUser value)  waitingUser,required TResult Function( _PairingRegistered value)  registered,required TResult Function( _PairingRejected value)  rejected,required TResult Function( _PairingTimeout value)  timeout,required TResult Function( _PairingError value)  error,}){
final _that = this;
switch (_that) {
case _PairingConnecting():
return connecting(_that);case _PairingWaitingUser():
return waitingUser(_that);case _PairingRegistered():
return registered(_that);case _PairingRejected():
return rejected(_that);case _PairingTimeout():
return timeout(_that);case _PairingError():
return error(_that);}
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( _PairingConnecting value)?  connecting,TResult? Function( _PairingWaitingUser value)?  waitingUser,TResult? Function( _PairingRegistered value)?  registered,TResult? Function( _PairingRejected value)?  rejected,TResult? Function( _PairingTimeout value)?  timeout,TResult? Function( _PairingError value)?  error,}){
final _that = this;
switch (_that) {
case _PairingConnecting() when connecting != null:
return connecting(_that);case _PairingWaitingUser() when waitingUser != null:
return waitingUser(_that);case _PairingRegistered() when registered != null:
return registered(_that);case _PairingRejected() when rejected != null:
return rejected(_that);case _PairingTimeout() when timeout != null:
return timeout(_that);case _PairingError() when error != null:
return error(_that);case _:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function()?  connecting,TResult Function()?  waitingUser,TResult Function( String clientKey)?  registered,TResult Function()?  rejected,TResult Function()?  timeout,TResult Function( String message)?  error,required TResult orElse(),}) {final _that = this;
switch (_that) {
case _PairingConnecting() when connecting != null:
return connecting();case _PairingWaitingUser() when waitingUser != null:
return waitingUser();case _PairingRegistered() when registered != null:
return registered(_that.clientKey);case _PairingRejected() when rejected != null:
return rejected();case _PairingTimeout() when timeout != null:
return timeout();case _PairingError() when error != null:
return error(_that.message);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function()  connecting,required TResult Function()  waitingUser,required TResult Function( String clientKey)  registered,required TResult Function()  rejected,required TResult Function()  timeout,required TResult Function( String message)  error,}) {final _that = this;
switch (_that) {
case _PairingConnecting():
return connecting();case _PairingWaitingUser():
return waitingUser();case _PairingRegistered():
return registered(_that.clientKey);case _PairingRejected():
return rejected();case _PairingTimeout():
return timeout();case _PairingError():
return error(_that.message);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function()?  connecting,TResult? Function()?  waitingUser,TResult? Function( String clientKey)?  registered,TResult? Function()?  rejected,TResult? Function()?  timeout,TResult? Function( String message)?  error,}) {final _that = this;
switch (_that) {
case _PairingConnecting() when connecting != null:
return connecting();case _PairingWaitingUser() when waitingUser != null:
return waitingUser();case _PairingRegistered() when registered != null:
return registered(_that.clientKey);case _PairingRejected() when rejected != null:
return rejected();case _PairingTimeout() when timeout != null:
return timeout();case _PairingError() when error != null:
return error(_that.message);case _:
  return null;

}
}

}

/// @nodoc


class _PairingConnecting implements PairingResult {
  const _PairingConnecting();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _PairingConnecting);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'PairingResult.connecting()';
}


}




/// @nodoc


class _PairingWaitingUser implements PairingResult {
  const _PairingWaitingUser();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _PairingWaitingUser);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'PairingResult.waitingUser()';
}


}




/// @nodoc


class _PairingRegistered implements PairingResult {
  const _PairingRegistered(this.clientKey);
  

 final  String clientKey;

/// Create a copy of PairingResult
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PairingRegisteredCopyWith<_PairingRegistered> get copyWith => __$PairingRegisteredCopyWithImpl<_PairingRegistered>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _PairingRegistered&&(identical(other.clientKey, clientKey) || other.clientKey == clientKey));
}


@override
int get hashCode {
    return Object.hash(runtimeType,clientKey);
}

@override
String toString() {
    return 'PairingResult.registered(clientKey: $clientKey)';
}


}

/// @nodoc
abstract mixin class _$PairingRegisteredCopyWith<$Res> implements $PairingResultCopyWith<$Res> {
  factory _$PairingRegisteredCopyWith(_PairingRegistered value, $Res Function(_PairingRegistered) _then) = __$PairingRegisteredCopyWithImpl;
@useResult
$Res call({
 String clientKey
});




}
/// @nodoc
class __$PairingRegisteredCopyWithImpl<$Res>
    implements _$PairingRegisteredCopyWith<$Res> {
  __$PairingRegisteredCopyWithImpl(this._self, this._then);

  final _PairingRegistered _self;
  final $Res Function(_PairingRegistered) _then;

/// Create a copy of PairingResult
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? clientKey = null,}) {
  return _then(_PairingRegistered(
null == clientKey ? _self.clientKey : clientKey // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

/// @nodoc


class _PairingRejected implements PairingResult {
  const _PairingRejected();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _PairingRejected);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'PairingResult.rejected()';
}


}




/// @nodoc


class _PairingTimeout implements PairingResult {
  const _PairingTimeout();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _PairingTimeout);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'PairingResult.timeout()';
}


}




/// @nodoc


class _PairingError implements PairingResult {
  const _PairingError(this.message);
  

 final  String message;

/// Create a copy of PairingResult
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PairingErrorCopyWith<_PairingError> get copyWith => __$PairingErrorCopyWithImpl<_PairingError>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _PairingError&&(identical(other.message, message) || other.message == message));
}


@override
int get hashCode {
    return Object.hash(runtimeType,message);
}

@override
String toString() {
    return 'PairingResult.error(message: $message)';
}


}

/// @nodoc
abstract mixin class _$PairingErrorCopyWith<$Res> implements $PairingResultCopyWith<$Res> {
  factory _$PairingErrorCopyWith(_PairingError value, $Res Function(_PairingError) _then) = __$PairingErrorCopyWithImpl;
@useResult
$Res call({
 String message
});




}
/// @nodoc
class __$PairingErrorCopyWithImpl<$Res>
    implements _$PairingErrorCopyWith<$Res> {
  __$PairingErrorCopyWithImpl(this._self, this._then);

  final _PairingError _self;
  final $Res Function(_PairingError) _then;

/// Create a copy of PairingResult
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? message = null,}) {
  return _then(_PairingError(
null == message ? _self.message : message // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

// dart format on
