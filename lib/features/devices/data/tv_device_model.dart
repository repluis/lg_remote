// lib/features/devices/data/tv_device_model.dart
// TV device model for persistence (JSON serialization).

import 'package:freezed_annotation/freezed_annotation.dart';

import '../domain/tv_device.dart';

part 'tv_device_model.freezed.dart';
part 'tv_device_model.g.dart';

/// TV device model for JSON persistence.
@freezed
sealed class TvDeviceModel with _$TvDeviceModel {
  const factory TvDeviceModel({
    required String id,
    required String name,
    required String ip,
    bool? secure,
    String? mac,
    @JsonKey(fromJson: _dateTimeFromJson, toJson: _dateTimeToJson)
    DateTime? lastConnected,
  }) = _TvDeviceModel;

  factory TvDeviceModel.fromJson(Map<String, dynamic> json) =>
      _$TvDeviceModelFromJson(json);
}

/// Converts DateTime to ISO8601 string for JSON.
String? _dateTimeToJson(DateTime? date) => date?.toIso8601String();

/// Converts ISO8601 string to DateTime from JSON.
DateTime? _dateTimeFromJson(String? date) =>
    date != null ? DateTime.parse(date) : null;

/// Extension for converting between entity and model.
extension TvDeviceModelX on TvDeviceModel {
  /// Converts to domain entity.
  TvDevice toEntity() {
    return TvDevice(
      id: id,
      name: name,
      ip: ip,
      secure: secure,
      mac: mac,
      lastConnected: lastConnected,
    );
  }

  /// Creates model from domain entity.
  static TvDeviceModel fromEntity(TvDevice device) {
    return TvDeviceModel(
      id: device.id,
      name: device.name,
      ip: device.ip,
      secure: device.secure,
      mac: device.mac,
      lastConnected: device.lastConnected,
    );
  }
}
