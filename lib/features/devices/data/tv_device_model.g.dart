// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'tv_device_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_TvDeviceModel _$TvDeviceModelFromJson(Map<String, dynamic> json) =>
    _TvDeviceModel(
      id: json['id'] as String,
      name: json['name'] as String,
      ip: json['ip'] as String,
      secure: json['secure'] as bool?,
      mac: json['mac'] as String?,
      lastConnected: _dateTimeFromJson(json['lastConnected'] as String?),
    );

Map<String, dynamic> _$TvDeviceModelToJson(_TvDeviceModel instance) =>
    <String, dynamic>{
      'id': instance.id,
      'name': instance.name,
      'ip': instance.ip,
      'secure': instance.secure,
      'mac': instance.mac,
      'lastConnected': _dateTimeToJson(instance.lastConnected),
    };
