// lib/features/diagnostics/presentation/ir_diagnostics_page.dart
// IR diagnostics (PLAN.md §11.7): emitter status, test every LG code, mark
// results, send custom codes and save per-key overrides.

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lg_remote/generated/l10n/app_localizations.dart';

import '../../remote_control/data/encoders/lg_ir_code_table.dart';
import '../../remote_control/data/encoders/nec_encoder.dart';
import '../../remote_control/domain/entities/remote_key.dart';
import '../../remote_control/presentation/providers/remote_providers.dart';
import '../../settings/presentation/settings_providers.dart';

/// Carrier frequency ranges reported by the IR emitter.
final _irFrequenciesProvider = FutureProvider<List<Map<String, int>>>((ref) {
  return ref.watch(irPlatformDataSourceProvider).getCarrierFrequencies();
});

String _hex(int v) => v.toRadixString(16).toUpperCase().padLeft(2, '0');

int? _parseHex(String text) {
  final v = int.tryParse(text.trim(), radix: 16);
  return (v != null && v >= 0 && v <= 0xFF) ? v : null;
}

/// IR diagnostics page.
class IrDiagnosticsPage extends ConsumerWidget {
  const IrDiagnosticsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final irUp = ref.watch(irUpProvider);
    final frequencies = ref.watch(_irFrequenciesProvider).value ?? const [];
    final table = ref.watch(irCodeTableProvider);
    final results = ref.watch(irTestResultsProvider);
    final overrides = ref.watch(irOverridesProvider);
    final keys = LgIrCodeTable.defaults.keys.toList();

    return Scaffold(
      appBar: AppBar(title: Text(l10n.irDiagTitle)),
      body: ListView(
        padding: const EdgeInsets.only(bottom: 24),
        children: [
          Card(
            margin: const EdgeInsets.all(16),
            child: Column(
              children: [
                ListTile(
                  leading: Icon(irUp ? Icons.check_circle : Icons.cancel),
                  title: Text(l10n.irDiagEmitter),
                  trailing: Text(irUp ? l10n.irDiagYes : l10n.irDiagNo),
                ),
                ListTile(
                  leading: const Icon(Icons.graphic_eq),
                  title: Text(l10n.irDiagFrequencies),
                  subtitle: Text(
                    frequencies.isEmpty
                        ? '—'
                        : frequencies
                              .map((f) => '${f['min']}–${f['max']} Hz')
                              .join(', '),
                  ),
                ),
              ],
            ),
          ),
          _CustomCodeCard(enabled: irUp),
          ListTile(
            title: Text(
              l10n.irDiagCodes,
              style: Theme.of(context).textTheme.titleSmall,
            ),
          ),
          for (final key in keys)
            _KeyTile(
              remoteKey: key,
              command: table.commandFor(key)!,
              overridden: overrides.containsKey(irKeyId(key)),
              works: results[irKeyId(key)],
              enabled: irUp,
            ),
        ],
      ),
    );
  }
}

class _KeyTile extends ConsumerWidget {
  const _KeyTile({
    required this.remoteKey,
    required this.command,
    required this.overridden,
    required this.works,
    required this.enabled,
  });

  final RemoteKey remoteKey;
  final int command;
  final bool overridden;
  final bool? works;
  final bool enabled;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final id = irKeyId(remoteKey);
    final results = ref.read(irTestResultsProvider.notifier);

    return ListTile(
      title: Text(remoteKey.label),
      subtitle: Text(
        '0x${_hex(command)}  ·  '
        '0x${NecEncoder.toMsbFirst32(LgIrCodeTable.address, command).toRadixString(16).toUpperCase()}'
        '${overridden ? '  ✎' : ''}',
      ),
      onLongPress: () => _editOverride(context, ref),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          IconButton(
            tooltip: l10n.irDiagWorks,
            isSelected: works ?? false,
            icon: const Icon(Icons.check),
            selectedIcon: const Icon(Icons.check_circle, color: Colors.green),
            onPressed: () => results.mark(id, works: true),
          ),
          IconButton(
            tooltip: l10n.irDiagFails,
            isSelected: works == false,
            icon: const Icon(Icons.close),
            selectedIcon: const Icon(Icons.cancel, color: Colors.red),
            onPressed: () => results.mark(id, works: false),
          ),
          FilledButton.tonal(
            onPressed: enabled
                ? () async {
                    final res = await ref
                        .read(irChannelProvider)
                        .send(remoteKey);
                    if (!context.mounted) return;
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                          res.fold((f) => f.toString(), (_) => l10n.irDiagSent),
                        ),
                      ),
                    );
                  }
                : null,
            child: Text(l10n.irDiagTest),
          ),
        ],
      ),
    );
  }

  Future<void> _editOverride(BuildContext context, WidgetRef ref) async {
    final l10n = AppLocalizations.of(context);
    final controller = TextEditingController(text: _hex(command));
    final id = irKeyId(remoteKey);
    final result = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('${l10n.irDiagOverride}: ${remoteKey.label}'),
        content: TextField(
          controller: controller,
          decoration: InputDecoration(labelText: l10n.irDiagCommand),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, ''),
            child: Text(l10n.irDiagReset),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(l10n.irDiagCancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, controller.text),
            child: Text(l10n.irDiagSave),
          ),
        ],
      ),
    );
    controller.dispose();
    if (result == null) return;
    final notifier = ref.read(irOverridesProvider.notifier);
    if (result.isEmpty) {
      await notifier.set(id, null);
    } else {
      final value = _parseHex(result);
      if (value == null) {
        if (context.mounted) {
          ScaffoldMessenger.of(context)
              .showSnackBar(SnackBar(content: Text(l10n.irDiagInvalidHex)));
        }
        return;
      }
      await notifier.set(id, value);
    }
    if (context.mounted) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(l10n.irDiagOverrideSaved)));
    }
  }
}

class _CustomCodeCard extends ConsumerStatefulWidget {
  const _CustomCodeCard({required this.enabled});

  final bool enabled;

  @override
  ConsumerState<_CustomCodeCard> createState() => _CustomCodeCardState();
}

class _CustomCodeCardState extends ConsumerState<_CustomCodeCard> {
  final _address = TextEditingController(text: '04');
  final _command = TextEditingController();

  @override
  void dispose() {
    _address.dispose();
    _command.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    final l10n = AppLocalizations.of(context);
    final address = _parseHex(_address.text);
    final command = _parseHex(_command.text);
    final messenger = ScaffoldMessenger.of(context);
    if (address == null || command == null) {
      messenger.showSnackBar(SnackBar(content: Text(l10n.irDiagInvalidHex)));
      return;
    }
    final pattern = NecEncoder().encode(address: address, command: command);
    try {
      await ref
          .read(irPlatformDataSourceProvider)
          .transmit(frequency: NecEncoder.carrierHz, pattern: pattern);
      messenger.showSnackBar(SnackBar(content: Text(l10n.irDiagSent)));
    } on Exception catch (e) {
      messenger.showSnackBar(SnackBar(content: Text(e.toString())));
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              l10n.irDiagCustomTitle,
              style: Theme.of(context).textTheme.titleSmall,
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _address,
                    decoration: InputDecoration(labelText: l10n.irDiagAddress),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: TextField(
                    controller: _command,
                    decoration: InputDecoration(labelText: l10n.irDiagCommand),
                  ),
                ),
                const SizedBox(width: 12),
                FilledButton(
                  onPressed: widget.enabled ? _send : null,
                  child: Text(l10n.irDiagSend),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
