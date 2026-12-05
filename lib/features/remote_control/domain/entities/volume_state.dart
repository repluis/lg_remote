// lib/features/remote_control/domain/entities/volume_state.dart
// Volume state entity for TV volume and mute status.

import 'package:freezed_annotation/freezed_annotation.dart';

part 'volume_state.freezed.dart';

/// Represents the volume state of the TV.
@freezed
sealed class VolumeState with _$VolumeState {
  const factory VolumeState({
    @Default(0) int volume,
    @Default(false) bool muted,
  }) = _VolumeState;
}
