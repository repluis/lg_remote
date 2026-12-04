// lib/app/router.dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../features/remote_control/presentation/pages/remote_page.dart';

/// Root router provider for the app.
final routerProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    initialLocation: '/remote',
    routes: [
      GoRoute(
        path: '/remote',
        name: 'remote',
        builder: (context, state) => const RemotePage(),
      ),
    ],
    // Error handling
    errorBuilder: (context, state) => const _ErrorPage(),
  );
});

class _ErrorPage extends ConsumerWidget {
  const _ErrorPage();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return const Scaffold(body: Center(child: Text('Page not found')));
  }
}
