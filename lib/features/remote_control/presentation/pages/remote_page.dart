// lib/features/remote_control/presentation/pages/remote_page.dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lg_remote/core/error/failures.dart';
import 'package:lg_remote/features/remote_control/domain/entities/control_mode.dart';
import 'package:lg_remote/features/remote_control/domain/entities/remote_key.dart';
import 'package:lg_remote/features/remote_control/domain/usecases/send_remote_key.dart';
import 'package:lg_remote/features/remote_control/presentation/providers/remote_providers.dart';
import 'package:lg_remote/generated/l10n/app_localizations.dart';

/// Provisional RemotePage for Phase 0.
/// Shows a grid of buttons for a handful of keys, a ControlMode selector,
/// and IR/Wi‑Fi availability switches.
class RemotePage extends ConsumerWidget {
  const RemotePage({super.key});

  static const _demoKeys = [
    RemoteKey.power(),
    RemoteKey.volumeUp(),
    RemoteKey.volumeDown(),
    RemoteKey.up(),
    RemoteKey.down(),
    RemoteKey.left(),
    RemoteKey.right(),
    RemoteKey.ok(),
    RemoteKey.back(),
    RemoteKey.home(),
    RemoteKey.youtube(),
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final controlMode = ref.watch(controlModeProvider);
    final irUp = ref.watch(irUpProvider);
    final wifiUp = ref.watch(wifiUpProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.remotePageTitle),
        actions: [
          // ControlMode selector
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
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Center(
                child: Text(switch (controlMode) {
                  ControlMode.auto => l10n.controlModeAuto,
                  ControlMode.irOnly => l10n.controlModeIrOnly,
                  ControlMode.wifiOnly => l10n.controlModeWifiOnly,
                }, style: Theme.of(context).textTheme.titleMedium),
              ),
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            // Channel status switches
            Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  // IR switch
                  Expanded(
                    child: SwitchListTile(
                      title: Text(l10n.irStatus),
                      subtitle: Text(irUp ? l10n.irUp : l10n.irDown),
                      value: irUp,
                      onChanged: (value) =>
                          ref.read(irUpProvider.notifier).setUp(value),
                      activeThumbColor: Colors.green,
                    ),
                  ),
                  // Wi‑Fi switch
                  Expanded(
                    child: SwitchListTile(
                      title: Text(l10n.wifiStatus),
                      subtitle: Text(wifiUp ? l10n.wifiUp : l10n.wifiDown),
                      value: wifiUp,
                      onChanged: (value) =>
                          ref.read(wifiUpProvider.notifier).setUp(value),
                      activeThumbColor: Colors.blue,
                    ),
                  ),
                ],
              ),
            ),
            const Divider(),
            // Buttons grid
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: GridView.builder(
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 3,
                    crossAxisSpacing: 12,
                    mainAxisSpacing: 12,
                    childAspectRatio: 1,
                  ),
                  itemCount: _demoKeys.length,
                  itemBuilder: (context, index) {
                    final key = _demoKeys[index];
                    return _RemoteButton(remoteKey: key);
                  },
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Individual remote button widget.
class _RemoteButton extends ConsumerWidget {
  final RemoteKey remoteKey;

  const _RemoteButton({required this.remoteKey});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final controlMode = ref.read(controlModeProvider);
    final irUp = ref.read(irUpProvider);
    final wifiUp = ref.read(wifiUpProvider);
    final policy = ref.read(commandRoutingPolicyProvider);
    final sendRemoteKey = ref.read(sendRemoteKeyProvider);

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
              ? Theme.of(context).colorScheme.errorContainer
              : null,
          foregroundColor: remoteKey == const RemoteKey.power()
              ? Theme.of(context).colorScheme.onErrorContainer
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
              style: Theme.of(context).textTheme.labelSmall
                  ?.copyWith(fontSize: 10),
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            if (!enabled) ...[
              const SizedBox(height: 2),
              Text(
                channelLabel,
                style: Theme.of(context).textTheme.labelSmall?.copyWith(
                  fontSize: 8,
                  color: Theme.of(context).colorScheme.outline,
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
