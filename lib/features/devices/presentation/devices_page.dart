// lib/features/devices/presentation/devices_page.dart
// Devices page: list of saved TVs and allowing adding new ones.

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:lg_remote/generated/l10n/app_localizations.dart';

import '../domain/tv_device.dart';
import 'providers/devices_providers.dart';
import 'add_tv_sheet.dart';

/// Devices page showing saved TVs and allowing adding new ones.
class DevicesPage extends ConsumerWidget {
  const DevicesPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final devicesAsync = ref.watch(localStorageDataSourceProvider).watchDevices;

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.devicesPageTitle),
        actions: [
          IconButton(
            icon: const Icon(Icons.settings),
            onPressed: () => context.go('/settings'),
            tooltip: l10n.settingsTitle,
          ),
        ],
      ),
      body: SafeArea(
        child: StreamBuilder<List<TvDevice>>(
          stream: devicesAsync,
          builder: (context, snapshot) {
            final devices = snapshot.data ?? [];

            if (devices.isEmpty) {
              return _buildEmptyState(context, l10n, theme);
            }

            return ListView(
              padding: const EdgeInsets.all(16),
              children: [
                Text(
                  l10n.devicesSavedTitle,
                  style: theme.textTheme.titleMedium,
                ),
                const SizedBox(height: 8),
                ...devices.map(
                  (device) =>
                      _buildDeviceTile(context, ref, l10n, theme, device),
                ),
                const SizedBox(height: 24),
                _buildAddTvButton(context, l10n),
              ],
            );
          },
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => showAddTvSheet(context),
        icon: const Icon(Icons.add),
        label: Text(l10n.devicesAddTvButton),
      ),
    );
  }

  Widget _buildEmptyState(
    BuildContext context,
    AppLocalizations l10n,
    ThemeData theme,
  ) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.tv_off,
              size: 80,
              color: theme.colorScheme.onSurfaceVariant.withValues(alpha: 0.5),
            ),
            const SizedBox(height: 24),
            Text(
              l10n.devicesEmptyTitle,
              style: theme.textTheme.headlineSmall,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              l10n.devicesEmptyDescription,
              style: theme.textTheme.bodyLarge?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 32),
            FilledButton.icon(
              onPressed: () => showAddTvSheet(context),
              icon: const Icon(Icons.add),
              label: Text(l10n.devicesAddTvButton),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDeviceTile(
    BuildContext context,
    WidgetRef ref,
    AppLocalizations l10n,
    ThemeData theme,
    TvDevice device,
  ) {
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: theme.colorScheme.surfaceContainerHighest,
          child: Icon(Icons.tv, color: theme.colorScheme.onSurfaceVariant),
        ),
        title: Text(device.name),
        subtitle: Text(device.ip),
        trailing: PopupMenuButton<String>(
          onSelected: (value) => _handleMenuAction(context, ref, device, value),
          itemBuilder: (context) => [
            PopupMenuItem(
              value: 'rename',
              child: Row(
                children: [
                  const Icon(Icons.edit, size: 20),
                  const SizedBox(width: 8),
                  Text(l10n.devicesRename),
                ],
              ),
            ),
            PopupMenuItem(
              value: 'forget',
              child: Row(
                children: [
                  Icon(
                    Icons.delete_outline,
                    size: 20,
                    color: theme.colorScheme.error,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    l10n.devicesForget,
                    style: TextStyle(color: theme.colorScheme.error),
                  ),
                ],
              ),
            ),
          ],
        ),
        onTap: () => _selectDevice(context, ref, device),
      ),
    );
  }

  Future<void> _selectDevice(
    BuildContext context,
    WidgetRef ref,
    TvDevice device,
  ) async {
    await ref.read(selectTvProvider)(device.id);
    if (context.mounted) {
      context.go('/remote');
    }
  }

  Future<void> _handleMenuAction(
    BuildContext context,
    WidgetRef ref,
    TvDevice device,
    String action,
  ) async {
    switch (action) {
      case 'rename':
        _showRenameDialog(context, ref, device);
        break;
      case 'forget':
        _showForgetDialog(context, ref, device);
        break;
    }
  }

  void _showRenameDialog(BuildContext context, WidgetRef ref, TvDevice device) {
    final controller = TextEditingController(text: device.name);
    final l10n = AppLocalizations.of(context);

    showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.devicesRenameDialogTitle),
        content: TextField(
          controller: controller,
          decoration: InputDecoration(labelText: l10n.devicesRenameDialogLabel),
          autofocus: true,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(l10n.cancel),
          ),
          FilledButton(
            onPressed: () async {
              final newName = controller.text.trim();
              if (newName.isNotEmpty && newName != device.name) {
                final updated = device.copyWith(name: newName);
                await ref.read(tvDeviceRepositoryProvider).updateTv(updated);
              }
              if (context.mounted) Navigator.pop(context);
            },
            child: Text(l10n.save),
          ),
        ],
      ),
    );
  }

  void _showForgetDialog(BuildContext context, WidgetRef ref, TvDevice device) {
    final l10n = AppLocalizations.of(context);

    showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.devicesForgetDialogTitle),
        content: Text(l10n.devicesForgetDialogDescription(device.name)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(l10n.cancel),
          ),
          FilledButton(
            onPressed: () async {
              await ref.read(removeTvProvider)(device.id);
              if (context.mounted) Navigator.pop(context);
            },
            style: FilledButton.styleFrom(
              backgroundColor: Theme.of(context).colorScheme.errorContainer,
              foregroundColor: Theme.of(context).colorScheme.onErrorContainer,
            ),
            child: Text(l10n.devicesForget),
          ),
        ],
      ),
    );
  }

  Widget _buildAddTvButton(BuildContext context, AppLocalizations l10n) {
    return OutlinedButton.icon(
      onPressed: () => showAddTvSheet(context),
      icon: const Icon(Icons.add),
      label: Text(l10n.devicesAddTvButton),
      style: OutlinedButton.styleFrom(
        padding: const EdgeInsets.symmetric(vertical: 16),
      ),
    );
  }
}
