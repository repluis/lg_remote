// lib/features/remote_control/presentation/pages/remote_page.dart
// Main remote control page with Control, Touchpad, and Apps tabs.

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fpdart/fpdart.dart' show Left, Right;
import 'package:go_router/go_router.dart';

import 'package:lg_remote/core/error/failures.dart';
import 'package:lg_remote/features/remote_control/data/repositories/webos_remote_channel.dart';
import 'package:lg_remote/features/remote_control/domain/entities/channel_status.dart';
import 'package:lg_remote/features/remote_control/domain/entities/remote_key.dart';
import 'package:lg_remote/features/remote_control/domain/entities/route_step.dart';
import 'package:lg_remote/features/remote_control/domain/entities/routing_context.dart';
import 'package:lg_remote/features/remote_control/domain/entities/volume_state.dart';
import 'package:lg_remote/features/remote_control/domain/usecases/send_remote_key.dart';
import 'package:lg_remote/features/remote_control/presentation/providers/remote_providers.dart';
import 'package:lg_remote/features/remote_control/presentation/providers/wifi_channel_provider.dart';
import 'package:lg_remote/generated/l10n/app_localizations.dart';

/// Main remote control page with three tabs.
class RemotePage extends ConsumerWidget {
  const RemotePage({super.key});

  static const _controlKeys = [
    // Row 1
    RemoteKey.power(),
    RemoteKey.input(),
    // Row 2
    RemoteKey.home(),
    RemoteKey.settings(),
    RemoteKey.quickMenu(),
    // D-pad
    RemoteKey.up(),
    RemoteKey.left(),
    RemoteKey.ok(),
    RemoteKey.right(),
    RemoteKey.down(),
    // Row 3
    RemoteKey.back(),
    RemoteKey.exit(),
    // Volume rocker
    RemoteKey.volumeUp(),
    RemoteKey.mute(),
    RemoteKey.volumeDown(),
    // Channel rocker
    RemoteKey.channelUp(),
    RemoteKey.channelDown(),
    // Media row
    RemoteKey.rewind(),
    RemoteKey.play(),
    RemoteKey.pause(),
    RemoteKey.stop(),
    RemoteKey.fastForward(),
    // Color keys
    RemoteKey.red(),
    RemoteKey.green(),
    RemoteKey.yellow(),
    RemoteKey.blue(),
    // App shortcuts
    RemoteKey.netflix(),
    RemoteKey.primeVideo(),
    RemoteKey.youtube(),
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final wifiUp = ref.watch(wifiUpProvider);
    final volumeAsync = ref.watch(volumeStateProvider);
    final selectedTv = ref.watch(selectedTvProvider).value;
    // Stores the MAC reported by the TV for Wake‑on‑LAN.
    ref.watch(tvMacAutoFillProvider);

    return DefaultTabController(
      length: 3,
      child: Scaffold(
        appBar: AppBar(
          title: InkWell(
            onTap: () => context.go('/devices'),
            child: Text(selectedTv?.name ?? l10n.remotePageTitle),
          ),
          leading: IconButton(
            icon: const Icon(Icons.arrow_back),
            onPressed: () => context.go('/devices'),
            tooltip: l10n.devicesPageTitle,
          ),
          actions: [
            const _StatusChips(),
            IconButton(
              icon: const Icon(Icons.settings),
              tooltip: l10n.settingsTitle,
              onPressed: () => context.push('/settings'),
            ),
          ],
          bottom: TabBar(
            tabs: [
              Tab(text: l10n.remoteTabControl),
              Tab(text: l10n.remoteTabTouchpad),
              Tab(text: l10n.remoteTabApps),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            _ControlTab(
              keys: _controlKeys,
              volumeAsync: volumeAsync,
              wifiAvailable: wifiUp,
            ),
            _TouchpadTab(wifiAvailable: wifiUp),
            _AppsTab(wifiAvailable: wifiUp),
          ],
        ),
      ),
    );
  }
}

/// Live state of a channel chip.
enum _ChipState { active, connecting, inactive }

_ChipState _chipState(AsyncValue<ChannelStatus> status) =>
    switch (status.value) {
      ChannelStatusAvailable() => _ChipState.active,
      ChannelStatusConnecting() => _ChipState.connecting,
      _ when status.isLoading => _ChipState.connecting,
      _ => _ChipState.inactive,
    };

/// Live status chips for IR and Wi‑Fi (PLAN.md §11.5).
class _StatusChips extends ConsumerWidget {
  const _StatusChips();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final ir = _chipState(ref.watch(irStatusProvider));
    final wifi = _chipState(ref.watch(wifiStatusProvider));

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        _ChannelChip(
          label: l10n.irStatus,
          state: ir,
          onTap: () => _showChannelInfo(context, ref, isIr: true, state: ir),
        ),
        const SizedBox(width: 6),
        _ChannelChip(
          label: l10n.wifiStatus,
          state: wifi,
          onTap: () => _showChannelInfo(context, ref, isIr: false, state: wifi),
        ),
      ],
    );
  }

  void _showChannelInfo(
    BuildContext context,
    WidgetRef ref, {
    required bool isIr,
    required _ChipState state,
  }) {
    final l10n = AppLocalizations.of(context);
    final statusText = switch (state) {
      _ChipState.active => l10n.statusAvailable,
      _ChipState.connecting => l10n.statusConnecting,
      _ChipState.inactive => l10n.statusUnavailable,
    };
    final canRetry =
        !isIr &&
        state == _ChipState.inactive &&
        ref.read(wifiChannelProvider) is WebOsRemoteChannel;

    showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text('${isIr ? l10n.irStatus : l10n.wifiStatus} · $statusText'),
        content: Text(isIr ? l10n.irInfo : l10n.wifiInfo),
        actions: [
          if (canRetry)
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext);
                final channel = ref.read(wifiChannelProvider);
                if (channel is WebOsRemoteChannel) channel.connect();
              },
              child: Text(l10n.wifiRetry),
            ),
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: Text(l10n.ok),
          ),
        ],
      ),
    );
  }
}

/// Chip with a dot: green = active, grey = unavailable, blinking amber =
/// connecting.
class _ChannelChip extends StatefulWidget {
  const _ChannelChip({required this.label, required this.state, this.onTap});

  final String label;
  final _ChipState state;
  final VoidCallback? onTap;

  @override
  State<_ChannelChip> createState() => _ChannelChipState();
}

class _ChannelChipState extends State<_ChannelChip>
    with SingleTickerProviderStateMixin {
  late final AnimationController _blink = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 700),
    lowerBound: 0.3,
  );

  @override
  void initState() {
    super.initState();
    _syncBlink();
  }

  @override
  void didUpdateWidget(covariant _ChannelChip oldWidget) {
    super.didUpdateWidget(oldWidget);
    _syncBlink();
  }

  void _syncBlink() {
    if (widget.state == _ChipState.connecting) {
      if (!_blink.isAnimating) _blink.repeat(reverse: true);
    } else {
      _blink.stop();
      _blink.value = 1;
    }
  }

  @override
  void dispose() {
    _blink.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final color = switch (widget.state) {
      _ChipState.active => Colors.green,
      _ChipState.connecting => Colors.amber.shade700,
      _ChipState.inactive => theme.colorScheme.onSurfaceVariant,
    };
    final active = widget.state == _ChipState.active;

    return Semantics(
      button: true,
      label: widget.label,
      child: InkWell(
        onTap: widget.onTap,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          decoration: BoxDecoration(
            color: active
                ? color.withValues(alpha: 0.15)
                : theme.colorScheme.surfaceContainerHighest,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: active ? color : theme.colorScheme.outline,
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              FadeTransition(
                opacity: _blink,
                child: Container(
                  width: 8,
                  height: 8,
                  decoration: BoxDecoration(
                    color: color,
                    shape: BoxShape.circle,
                  ),
                ),
              ),
              const SizedBox(width: 6),
              Text(
                widget.label,
                style: theme.textTheme.labelSmall?.copyWith(
                  color: active ? color : theme.colorScheme.onSurfaceVariant,
                  fontWeight: active ? FontWeight.w600 : FontWeight.normal,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Control tab with button grid.
class _ControlTab extends ConsumerWidget {
  const _ControlTab({
    required this.keys,
    required this.volumeAsync,
    required this.wifiAvailable,
  });

  final List<RemoteKey> keys;
  final AsyncValue<VolumeState> volumeAsync;
  final bool wifiAvailable;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final routing = ref.watch(routingContextProvider);
    final policy = ref.watch(commandRoutingPolicyProvider);

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          // Volume indicator (only when Wi‑Fi is available)
          if (wifiAvailable) ...[
            volumeAsync.when(
              data: (volume) => _VolumeIndicator(volume: volume),
              loading: () => const _VolumeIndicator(volume: null),
              error: (_, _) => const _VolumeIndicator(volume: null),
            ),
            const SizedBox(height: 16),
          ],
          // Button grid
          LayoutBuilder(
            builder: (context, constraints) {
              final crossAxisCount = constraints.maxWidth > 600 ? 5 : 4;
              return GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: crossAxisCount,
                  crossAxisSpacing: 12,
                  mainAxisSpacing: 12,
                  childAspectRatio: 1,
                ),
                itemCount: keys.length,
                itemBuilder: (context, index) {
                  final key = keys[index];
                  return _RemoteButton(
                    remoteKey: key,
                    disabledReason: policy.disabledReason(key, routing),
                  );
                },
              );
            },
          ),
        ],
      ),
    );
  }
}

/// Volume indicator widget.
class _VolumeIndicator extends StatelessWidget {
  const _VolumeIndicator({this.volume});

  final VolumeState? volume;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final vol = volume?.volume ?? 0;
    final muted = volume?.muted ?? false;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          Icon(
            muted ? Icons.volume_off : Icons.volume_up,
            color: theme.colorScheme.onSurfaceVariant,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '$vol',
                  style: theme.textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 4),
                LinearProgressIndicator(
                  value: vol / 100,
                  minHeight: 6,
                  borderRadius: BorderRadius.circular(3),
                ),
              ],
            ),
          ),
          if (muted) Icon(Icons.volume_off, color: theme.colorScheme.primary),
        ],
      ),
    );
  }
}

/// Touchpad tab (placeholder for Phase 5).
class _TouchpadTab extends StatelessWidget {
  const _TouchpadTab({required this.wifiAvailable});

  final bool wifiAvailable;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);

    if (!wifiAvailable) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.touch_app,
              size: 64,
              color: theme.colorScheme.onSurfaceVariant.withValues(alpha: 0.5),
            ),
            const SizedBox(height: 16),
            Text(
              l10n.remoteTouchpadRequiresWifi,
              style: theme.textTheme.titleMedium,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              l10n.remoteTouchpadRequiresWifiDescription,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      );
    }

    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 300,
            height: 400,
            decoration: BoxDecoration(
              color: theme.colorScheme.surfaceContainerHighest,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Center(
              child: Text(
                l10n.remoteTouchpadComingSoon,
                style: theme.textTheme.bodyLarge,
              ),
            ),
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              IconButton(
                icon: const Icon(Icons.arrow_back),
                onPressed: () {},
                tooltip: l10n.keyBack,
              ),
              const SizedBox(width: 24),
              IconButton(
                icon: const Icon(Icons.home),
                onPressed: () {},
                tooltip: l10n.keyHome,
              ),
              const SizedBox(width: 24),
              IconButton(
                icon: const Icon(Icons.keyboard),
                onPressed: () {},
                tooltip: l10n.remoteKeyboardTitle,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Apps tab (placeholder for Phase 5).
class _AppsTab extends StatelessWidget {
  const _AppsTab({required this.wifiAvailable});

  final bool wifiAvailable;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);

    if (!wifiAvailable) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.apps,
              size: 64,
              color: theme.colorScheme.onSurfaceVariant.withValues(alpha: 0.5),
            ),
            const SizedBox(height: 16),
            Text(
              l10n.remoteAppsRequiresWifi,
              style: theme.textTheme.titleMedium,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              l10n.remoteAppsRequiresWifiDescription,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      );
    }

    return Center(
      child: Text(l10n.remoteAppsComingSoon, style: theme.textTheme.bodyLarge),
    );
  }
}

/// Individual remote button widget.
///
/// Disabled buttons are dimmed (0.38) and explain why on tap (PLAN.md §10).
class _RemoteButton extends ConsumerWidget {
  const _RemoteButton({required this.remoteKey, required this.disabledReason});

  final RemoteKey remoteKey;
  final DisabledReason? disabledReason;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final enabled = disabledReason == null;
    final isPower = remoteKey == const RemoteKey.power();

    final button = FilledButton(
      onPressed: enabled ? () => _press(context, ref) : null,
      style: FilledButton.styleFrom(
        padding: EdgeInsets.zero,
        backgroundColor: isPower ? theme.colorScheme.errorContainer : null,
        foregroundColor: isPower ? theme.colorScheme.onErrorContainer : null,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          if (remoteKey.icon != null)
            Icon(remoteKey.icon, size: 28)
          else
            Text(
              remoteKey.label,
              style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
            ),
          const SizedBox(height: 4),
          Text(
            remoteKey.label,
            style: theme.textTheme.labelSmall?.copyWith(fontSize: 10),
            textAlign: TextAlign.center,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );

    if (enabled) {
      return Semantics(label: remoteKey.label, button: true, child: button);
    }

    final reason = _reasonText(l10n, disabledReason!);
    return Semantics(
      label: '${remoteKey.label}. $reason',
      button: true,
      enabled: false,
      child: Tooltip(
        message: reason,
        triggerMode: TooltipTriggerMode.tap,
        child: Opacity(opacity: 0.38, child: button),
      ),
    );
  }

  Future<void> _press(BuildContext context, WidgetRef ref) async {
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    HapticFeedback.lightImpact();

    final result = await ref
        .read(sendRemoteKeyProvider)
        .call(
          SendRemoteKeyParams(
            key: remoteKey,
            context: ref.read(routingContextProvider),
          ),
        );

    void show(String text) => messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(content: Text(text), duration: const Duration(seconds: 2)),
      );

    switch (result) {
      case Left(value: final failure):
        show(_failureText(l10n, failure));
      case Right(value: final sent):
        if (sent.powerIntent == PowerIntent.on ||
            sent.powerIntent == PowerIntent.toggle) {
          show(sent.step is WakeOnLanStep ? l10n.wolSent : l10n.powerOnSent);
          // The TV needs some seconds to boot before Wi‑Fi answers.
          unawaited(reconnectWifiAfterPowerOn(ref));
        } else if (sent.usedFallback &&
            !ref.read(fallbackNoticeShownProvider)) {
          ref.read(fallbackNoticeShownProvider.notifier).markShown();
          final channel = sent.channelUsed == ChannelKind.ir
              ? l10n.channelIr
              : l10n.channelWifi;
          show(l10n.fallbackUsed(channel));
        }
    }
  }
}

String _reasonText(AppLocalizations l10n, DisabledReason reason) =>
    switch (reason) {
      DisabledReason.requiresWifi => l10n.reasonRequiresWifi,
      DisabledReason.requiresIr => l10n.reasonRequiresIr,
      DisabledReason.requiresWifiOrIr => l10n.reasonRequiresWifiOrIr,
      DisabledReason.requiresIrOrMac => l10n.reasonRequiresIrOrMac,
      DisabledReason.requiresMac => l10n.reasonRequiresMac,
    };

String _failureText(AppLocalizations l10n, Failure failure) =>
    switch (failure) {
      NoChannelAvailable() => l10n.noChannelAvailable,
      IrNotSupported() => l10n.failureIrNotSupported,
      TvNotReachable() => l10n.failureTvNotReachable,
      Timeout() => l10n.failureTimeout,
      NotPaired() || TvRejectedPairing() => l10n.failureNotPaired,
      UnsupportedKey() => l10n.failureUnsupportedKey,
      Unexpected() => l10n.failureUnexpected,
    };
