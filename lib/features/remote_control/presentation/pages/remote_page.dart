// lib/features/remote_control/presentation/pages/remote_page.dart
// Main remote control page with Control, Touchpad, and Apps tabs.

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:lg_remote/core/error/failures.dart';
import 'package:lg_remote/features/remote_control/domain/entities/channel_kind.dart';
import 'package:lg_remote/features/remote_control/domain/entities/control_mode.dart';
import 'package:lg_remote/features/remote_control/domain/entities/remote_key.dart';
import 'package:lg_remote/features/remote_control/domain/entities/volume_state.dart';
import 'package:lg_remote/features/remote_control/domain/services/command_routing_policy.dart';
import 'package:lg_remote/features/remote_control/domain/usecases/send_remote_key.dart';
import 'package:lg_remote/features/remote_control/presentation/providers/remote_providers.dart';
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
    final theme = Theme.of(context);
    final controlMode = ref.watch(controlModeProvider);
    final irUp = ref.watch(irUpProvider);
    final wifiUp = ref.watch(wifiUpProvider);
    final volumeAsync = ref.watch(volumeStateProvider);
    final selectedTv = ref.watch(selectedTvProvider).value;

    return DefaultTabController(
      length: 3,
      child: Scaffold(
        appBar: AppBar(
          title: Text(selectedTv?.name ?? l10n.remotePageTitle),
          leading: IconButton(
            icon: const Icon(Icons.arrow_back),
            onPressed: () => context.go('/devices'),
            tooltip: l10n.devicesPageTitle,
          ),
          actions: [
            IconButton(
              icon: const Icon(Icons.settings),
              tooltip: l10n.settingsTitle,
              onPressed: () => context.push('/settings'),
            ),
            // Control mode selector
            PopupMenuButton<ControlMode>(
              initialValue: controlMode,
              onSelected: (mode) =>
                  ref.read(controlModeProvider.notifier).setMode(mode),
              itemBuilder: (context) => [
                PopupMenuItem(
                  value: ControlMode.auto,
                  child: Text(l10n.controlModeAuto),
                ),
                PopupMenuItem(
                  value: ControlMode.irOnly,
                  child: Text(l10n.controlModeIrOnly),
                ),
                PopupMenuItem(
                  value: ControlMode.wifiOnly,
                  child: Text(l10n.controlModeWifiOnly),
                ),
              ],
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                child: Center(
                  child: Text(switch (controlMode) {
                    ControlMode.auto => l10n.controlModeAuto,
                    ControlMode.irOnly => l10n.controlModeIrOnly,
                    ControlMode.wifiOnly => l10n.controlModeWifiOnly,
                  }, style: theme.textTheme.labelLarge),
                ),
              ),
            ),
            // Status chips
            _StatusChips(irUp: irUp, wifiUp: wifiUp),
            const SizedBox(width: 8),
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

/// Status chips for IR and Wi‑Fi.
class _StatusChips extends ConsumerWidget {
  const _StatusChips({required this.irUp, required this.wifiUp});

  final bool irUp;
  final bool wifiUp;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        // IR chip
        _ChannelChip(
          label: l10n.irStatus,
          isActive: irUp,
          color: Colors.amber,
          onTap: () => _showChannelInfo(context, l10n, true),
        ),
        const SizedBox(width: 8),
        // Wi‑Fi chip
        _ChannelChip(
          label: l10n.wifiStatus,
          isActive: wifiUp,
          color: Colors.blue,
          onTap: () => _showChannelInfo(context, l10n, false),
        ),
      ],
    );
  }

  void _showChannelInfo(
    BuildContext context,
    AppLocalizations l10n,
    bool isIr,
  ) {
    showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(isIr ? l10n.irStatus : l10n.wifiStatus),
        content: Text(isIr ? l10n.irInfo : l10n.wifiInfo),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(l10n.ok),
          ),
        ],
      ),
    );
  }
}

class _ChannelChip extends StatelessWidget {
  const _ChannelChip({
    required this.label,
    required this.isActive,
    required this.color,
    this.onTap,
  });

  final String label;
  final bool isActive;
  final Color color;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: isActive
              ? color.withValues(alpha: 0.2)
              : theme.colorScheme.surfaceContainerHighest,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isActive ? color : theme.colorScheme.outline,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 8,
              height: 8,
              decoration: BoxDecoration(
                color: isActive ? color : theme.colorScheme.onSurfaceVariant,
                shape: BoxShape.circle,
              ),
            ),
            const SizedBox(width: 6),
            Text(
              label,
              style: theme.textTheme.labelSmall?.copyWith(
                color: isActive ? color : theme.colorScheme.onSurfaceVariant,
                fontWeight: isActive ? FontWeight.w600 : FontWeight.normal,
              ),
            ),
          ],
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
    final controlMode = ref.watch(controlModeProvider);
    final irUp = ref.watch(irUpProvider);
    final wifiUp = ref.watch(wifiUpProvider);
    final policy = ref.watch(commandRoutingPolicyProvider);
    final sendRemoteKey = ref.watch(sendRemoteKeyProvider);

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
                    controlMode: controlMode,
                    irUp: irUp,
                    wifiUp: wifiUp,
                    policy: policy,
                    sendRemoteKey: sendRemoteKey,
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
class _RemoteButton extends ConsumerWidget {
  const _RemoteButton({
    required this.remoteKey,
    required this.controlMode,
    required this.irUp,
    required this.wifiUp,
    required this.policy,
    required this.sendRemoteKey,
  });

  final RemoteKey remoteKey;
  final ControlMode controlMode;
  final bool irUp;
  final bool wifiUp;
  final CommandRoutingPolicy policy;
  final SendRemoteKey sendRemoteKey;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);

    // Determine if the button should be enabled
    final channels = policy.orderFor(
      remoteKey,
      controlMode,
      irUp: irUp,
      wifiUp: wifiUp,
    );
    final enabled = channels.isNotEmpty;
    final channelLabel = enabled
        ? channels
              .map(
                (c) => c == ChannelKind.ir ? l10n.channelIr : l10n.channelWifi,
              )
              .join(' → ')
        : l10n.noChannelAvailable;

    return Semantics(
      label: remoteKey.label,
      button: true,
      enabled: enabled,
      child: FilledButton(
        onPressed: enabled
            ? () async {
                final result = await sendRemoteKey(
                  SendRemoteKeyParams(
                    key: remoteKey,
                    mode: controlMode,
                    irUp: irUp,
                    wifiUp: wifiUp,
                  ),
                );

                if (context.mounted) {
                  result.fold(
                    (failure) => ScaffoldMessenger.of(
                      context,
                    ).showSnackBar(SnackBar(content: Text(failure.toString()))),
                    (success) => ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                          l10n.sentVia(
                            success.channelUsed == ChannelKind.ir
                                ? l10n.channelIr
                                : l10n.channelWifi,
                          ),
                        ),
                        duration: const Duration(milliseconds: 800),
                      ),
                    ),
                  );
                }
              }
            : null,
        style: FilledButton.styleFrom(
          padding: EdgeInsets.zero,
          backgroundColor: remoteKey == const RemoteKey.power()
              ? theme.colorScheme.errorContainer
              : null,
          foregroundColor: remoteKey == const RemoteKey.power()
              ? theme.colorScheme.onErrorContainer
              : null,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (remoteKey.icon != null)
              Icon(remoteKey.icon, size: 28)
            else
              Text(
                remoteKey.label,
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
            const SizedBox(height: 4),
            Text(
              remoteKey.label,
              style: theme.textTheme.labelSmall?.copyWith(fontSize: 10),
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            if (!enabled) ...[
              const SizedBox(height: 2),
              Text(
                channelLabel,
                style: theme.textTheme.labelSmall?.copyWith(
                  fontSize: 8,
                  color: theme.colorScheme.outline,
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ],
        ),
      ),
    );
  }
}
