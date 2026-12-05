// lib/features/settings/presentation/settings_page.dart
// Settings screen (PLAN.md §11.6) — control mode and IR diagnostics entry.

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lg_remote/generated/l10n/app_localizations.dart';

import '../../../core/utils/mac_address.dart';
import '../../devices/domain/tv_device.dart';
import '../../devices/presentation/providers/devices_providers.dart'
    show tvDeviceRepositoryProvider;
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
          const _TvSection(),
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

/// Selected TV: name, IP and the editable MAC used for Wake‑on‑LAN.
class _TvSection extends ConsumerWidget {
  const _TvSection();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final tv = ref.watch(selectedTvProvider).value;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ListTile(
          title: Text(
            l10n.settingsTvSection,
            style: Theme.of(context).textTheme.titleSmall,
          ),
        ),
        if (tv == null)
          ListTile(title: Text(l10n.settingsNoTv))
        else ...[
          ListTile(
            leading: const Icon(Icons.tv),
            title: Text(tv.name),
            subtitle: Text('${l10n.settingsTvIp}: ${tv.ip}'),
          ),
          ListTile(
            key: const Key('settings_tv_mac'),
            leading: const Icon(Icons.power_settings_new),
            title: Text(l10n.settingsTvMac),
            subtitle: Text(
              MacAddress.normalize(tv.mac) ?? l10n.settingsTvMacUnknown,
            ),
            trailing: const Icon(Icons.edit),
            onTap: () => _editMac(context, ref, tv),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
            child: Text(
              l10n.settingsTvMacHelp,
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ),
        ],
      ],
    );
  }

  Future<void> _editMac(BuildContext context, WidgetRef ref, TvDevice tv) {
    return showDialog<void>(
      context: context,
      builder: (_) => _MacDialog(
        initial: tv.mac ?? '',
        onSave: (mac) => ref
            .read(tvDeviceRepositoryProvider)
            .updateTv(
              TvDevice(
                id: tv.id,
                name: tv.name,
                ip: tv.ip,
                secure: tv.secure,
                mac: mac,
                lastConnected: tv.lastConnected,
              ),
            ),
      ),
    );
  }
}

class _MacDialog extends StatefulWidget {
  const _MacDialog({required this.initial, required this.onSave});

  final String initial;

  /// Saves the normalized MAC, or null to clear it.
  final Future<void> Function(String? mac) onSave;

  @override
  State<_MacDialog> createState() => _MacDialogState();
}

class _MacDialogState extends State<_MacDialog> {
  late final _controller = TextEditingController(text: widget.initial);
  String? _error;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _save(String? mac) async {
    await widget.onSave(mac);
    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return AlertDialog(
      title: Text(l10n.settingsTvMac),
      content: TextField(
        key: const Key('mac_field'),
        controller: _controller,
        autofocus: true,
        decoration: InputDecoration(
          hintText: l10n.settingsTvMacHint,
          errorText: _error,
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => _save(null),
          child: Text(l10n.settingsTvMacClear),
        ),
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(l10n.cancel),
        ),
        FilledButton(
          onPressed: () {
            final mac = MacAddress.normalize(_controller.text);
            if (mac == null) {
              setState(() => _error = l10n.settingsTvMacInvalid);
              return;
            }
            _save(mac);
          },
          child: Text(l10n.save),
        ),
      ],
    );
  }
}
