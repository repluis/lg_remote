// lib/app/router.dart
// Root router with all app routes.

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../features/devices/presentation/devices_page.dart';
import '../features/devices/presentation/pairing_page.dart';
import '../features/remote_control/presentation/pages/remote_page.dart';
import '../features/remote_control/presentation/providers/wifi_channel_provider.dart';

/// Root router provider for the app.
final routerProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    initialLocation: '/splash',
    routes: [
      GoRoute(
        path: '/splash',
        name: 'splash',
        builder: (context, state) => const _SplashPage(),
      ),
      GoRoute(
        path: '/devices',
        name: 'devices',
        builder: (context, state) => const DevicesPage(),
      ),
      GoRoute(
        path: '/devices/pair/:id',
        name: 'pairing',
        builder: (context, state) =>
            PairingPage(tvId: state.pathParameters['id']!),
      ),
      GoRoute(
        path: '/remote',
        name: 'remote',
        builder: (context, state) => const RemotePage(),
      ),
      GoRoute(
        path: '/settings',
        name: 'settings',
        builder: (context, state) => const _SettingsPlaceholder(),
      ),
    ],
    redirect: (context, state) {
      final location = state.matchedLocation;
      if (location == '/splash') return null;
      return null;
    },
    errorBuilder: (context, state) => const _ErrorPage(),
  );
});

/// Splash page: goes to the remote when a TV is selected, else to devices.
class _SplashPage extends ConsumerWidget {
  const _SplashPage();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selected = ref.watch(selectedTvProvider);
    if (!selected.isLoading) {
      final target = selected.value != null ? '/remote' : '/devices';
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (context.mounted) context.go(target);
      });
    }
    return const Scaffold(body: Center(child: CircularProgressIndicator()));
  }
}

class _SettingsPlaceholder extends ConsumerWidget {
  const _SettingsPlaceholder();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: const Center(child: Text('Settings coming soon')),
    );
  }
}

class _ErrorPage extends ConsumerWidget {
  const _ErrorPage();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return const Scaffold(body: Center(child: Text('Page not found')));
  }
}
