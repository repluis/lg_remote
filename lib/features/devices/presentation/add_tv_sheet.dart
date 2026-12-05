// lib/features/devices/presentation/add_tv_sheet.dart
// Add TV sheet for manual IP entry.

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:lg_remote/generated/l10n/app_localizations.dart';

import 'providers/devices_providers.dart';

/// Sheet for adding a TV manually by IP.
class AddTvSheet extends ConsumerStatefulWidget {
  const AddTvSheet({super.key});

  @override
  ConsumerState<AddTvSheet> createState() => _AddTvSheetState();
}

class _AddTvSheetState extends ConsumerState<AddTvSheet> {
  final _formKey = GlobalKey<FormState>();
  final _ipController = TextEditingController();
  final _nameController = TextEditingController();

  @override
  void dispose() {
    _ipController.dispose();
    _nameController.dispose();
    super.dispose();
  }

  void _validateIp(String value) {
    // Rebuild so the submit button reacts to any text change.
    setState(() {});
  }

  bool _isValidIpv4(String ip) {
    final parts = ip.split('.');
    if (parts.length != 4) return false;
    for (final part in parts) {
      final num = int.tryParse(part);
      if (num == null || num < 0 || num > 255) return false;
      if (part.length > 1 && part.startsWith('0')) return false;
    }
    return true;
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    final addTvSheet = ref.read(addTvSheetProvider.notifier);
    await addTvSheet.addTv(
      ip: _ipController.text.trim(),
      name: _nameController.text.trim().isEmpty
          ? null
          : _nameController.text.trim(),
    );

    if (!context.mounted) return;

    final state = ref.read(addTvSheetProvider);
    state.when(
      data: (_) {
        // Pop the sheet after successful add
        context.pop();
      },
      error: (error, _) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(error.toString())));
      },
      loading: () {},
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);

    return Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
        left: 16,
        right: 16,
        top: 16,
      ),
      child: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              l10n.addTvTitle,
              style: theme.textTheme.headlineSmall,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              l10n.addTvDescription,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            TextFormField(
              controller: _ipController,
              decoration: InputDecoration(
                labelText: l10n.addTvIpLabel,
                hintText: '192.168.1.100',
                prefixIcon: const Icon(Icons.tv),
                border: const OutlineInputBorder(),
              ),
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              textInputAction: TextInputAction.next,
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return l10n.addTvIpRequired;
                }
                if (!_isValidIpv4(value.trim())) {
                  return l10n.addTvIpInvalid;
                }
                return null;
              },
              onChanged: _validateIp,
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _nameController,
              decoration: InputDecoration(
                labelText: l10n.addTvNameLabel,
                hintText: l10n.addTvNameHint,
                prefixIcon: const Icon(Icons.edit),
                border: const OutlineInputBorder(),
              ),
              textInputAction: TextInputAction.done,
              onFieldSubmitted: (_) => _submit(),
            ),
            const SizedBox(height: 24),
            FilledButton(
              onPressed: _ipController.text.trim().isNotEmpty ? _submit : null,
              child: Text(l10n.addTvConnectButton),
            ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }
}

/// Shows the AddTvSheet as a modal bottom sheet.
Future<void> showAddTvSheet(BuildContext context) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (context) => const AddTvSheet(),
  );
}
