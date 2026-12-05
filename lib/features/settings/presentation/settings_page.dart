// lib/features/settings/presentation/settings_page.dart
// Settings screen (PLAN.md §11.6) — control mode and IR diagnostics entry.

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lg_remote/generated/l10n/app_localizations.dart';

import '../../remote_control/domain/entities/control_mode.dart';
import '../../remote_control/presentation/providers/remote_providers.dart';

/// Settings page.
class SettingsPage extends ConsumerWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final mode = ref.watch(controlModeProvider);
    final irUp = ref.watch(irUpProvider);

    String label(ControlMode m) => switch (m) {
      ControlMode.auto => l10n.controlModeAuto,
      ControlMode.irOnly => l10n.controlModeIrOnly,
      ControlMode.wifiOnly => l10n.controlModeWifiOnly,
    };

    return Scaffold(
      appBar: AppBar(title: Text(l10n.settingsTitle)),
      body: ListView(
        children: [
          ListTile(
            title: Text(
              l10n.settingsControlSection,
              style: Theme.of(context).textTheme.titleSmall,
            ),
          ),
          RadioGroup<ControlMode>(
            groupValue: mode,
            onChanged: (value) {
              if (value != null) {
                ref.read(controlModeProvider.notifier).setMode(value);
              }
            },
            child: Column(
              children: [
                for (final m in ControlMode.values)
                  RadioListTile<ControlMode>(value: m, title: Text(label(m))),
              ],
            ),
          ),
          const Divider(),
          if (irUp)
            ListTile(
              leading: const Icon(Icons.settings_remote),
              title: Text(l10n.settingsIrDiagnostics),
              subtitle: Text(l10n.settingsIrDiagnosticsSubtitle),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => context.push('/settings/ir-diagnostics'),
            )
          else
            ListTile(
              leading: const Icon(Icons.portable_wifi_off),
              title: Text(l10n.settingsNoIr),
            ),
        ],
      ),
    );
  }
}
