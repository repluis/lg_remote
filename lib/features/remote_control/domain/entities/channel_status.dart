// lib/features/remote_control/domain/entities/channel_status.dart
import 'package:freezed_annotation/freezed_annotation.dart';

part 'channel_status.freezed.dart';

/// Status of a communication channel.
@freezed
sealed class ChannelStatus with _$ChannelStatus {
  const factory ChannelStatus.available() = ChannelStatusAvailable;
  const factory ChannelStatus.connecting() = ChannelStatusConnecting;
  const factory ChannelStatus.unavailable(String reason) =
      ChannelStatusUnavailable;
}
