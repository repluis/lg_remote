// lib/features/devices/presentation/pairing_page.dart
// Pairing page with all states: connecting, waitingUser, success, rejected/timeout/error.

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:lg_remote/generated/l10n/app_localizations.dart';

import '../../../../core/utils/logger.dart';

import 'package:lg_remote/features/remote_control/data/models/ssap_message_model.dart';

import '../domain/tv_device.dart';
import 'providers/devices_providers.dart';

import 'package:lg_remote/features/remote_control/data/repositories/webos_remote_channel.dart'
    show WebOsRemoteChannel;

/// Pairing page states.
enum PairingUiState { connecting, waitingUser, success, error }

/// Pairing page for a specific TV.
class PairingPage extends ConsumerStatefulWidget {
  const PairingPage({super.key, required this.tvId});

  final String tvId;

  @override
  ConsumerState<PairingPage> createState() => _PairingPageState();
}

class _PairingPageState extends ConsumerState<PairingPage>
    with TickerProviderStateMixin {
  late final AnimationController _pulseController;
  late final Animation<double> _pulseAnimation;
  Timer? _countdownTimer;
  int _countdown = 60;
  PairingUiState _uiState = PairingUiState.connecting;
  String? _errorMessage;
  TvDevice? _device;
  WebOsRemoteChannel? _channel;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      duration: const Duration(seconds: 1),
      vsync: this,
    )..repeat(reverse: true);
    _pulseAnimation = Tween<double>(begin: 0.8, end: 1.2).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );
    _loadDeviceAndPair();
  }

  @override
  void dispose() {
    _pulseController.dispose();
    _countdownTimer?.cancel();
    _channel?.dispose();
    super.dispose();
  }

  Future<void> _loadDeviceAndPair() async {
    final repo = ref.read(tvDeviceRepositoryProvider);
    _device = await repo.getTv(widget.tvId);

    if (_device == null) {
      setState(() {
        _uiState = PairingUiState.error;
        _errorMessage = 'TV not found';
      });
      return;
    }

    await _startPairing();
  }

  Future<void> _startPairing() async {
    if (_device == null) return;

    // Create the WebOS channel through the injectable factory.
    _channel = ref.read(pairingChannelFactoryProvider)(_device!.ip);

    // Try to get stored client key
    final secureStorage = ref.read(secureStorageDataSourceProvider);
    final storedKey = await secureStorage.getClientKey(widget.tvId);
    storedKey.fold(
      (error) => AppLogger.warning(
        'No stored client key: $error',
        name: 'PairingPage',
      ),
      (key) {
        // The channel will use this key if provided
      },
    );

    // Start pairing flow
    setState(() => _uiState = PairingUiState.connecting);

    try {
      // Connect first
      final connectResult = await _channel!.socketDataSource.connect();
      if (connectResult.isLeft()) {
        throw connectResult.fold((l) => l, (r) => Exception('Unknown error'));
      }

      // Start pairing - this will show PROMPT on TV
      final pairingStream = _channel!.socketDataSource.register();
      bool waitingUserShown = false;

      await for (final state in pairingStream) {
        if (!mounted) break;

        state.maybeMap<void>(
          connecting: (_) {
            setState(() => _uiState = PairingUiState.connecting);
          },
          waitingUser: (_) {
            setState(() {
              _uiState = PairingUiState.waitingUser;
              _countdown = 60;
            });
            _startCountdown();
            waitingUserShown = true;
          },
          registered: (value) async {
            _countdownTimer?.cancel();
            // Store client key
            final storeResult = await secureStorage.setClientKey(
              widget.tvId,
              value.clientKey,
            );
            storeResult.fold(
              (error) => AppLogger.error(
                'Failed to store client key: $error',
                name: 'PairingPage',
              ),
              (_) => AppLogger.info('Client key stored', name: 'PairingPage'),
            );
            setState(() => _uiState = PairingUiState.success);
            // Navigate to remote after 800ms
            Future.delayed(const Duration(milliseconds: 800), () {
              if (mounted) {
                context.go('/remote');
              }
            });
          },
          rejected: (_) {
            _countdownTimer?.cancel();
            setState(() {
              _uiState = PairingUiState.error;
              _errorMessage = 'Pairing rejected by user';
            });
          },
          timeout: (_) {
            _countdownTimer?.cancel();
            setState(() {
              _uiState = PairingUiState.error;
              _errorMessage = 'Pairing timed out (60s)';
            });
          },
          error: (value) {
            _countdownTimer?.cancel();
            setState(() {
              _uiState = PairingUiState.error;
              _errorMessage = value.message;
            });
          },
          orElse: () {},
        );

        if (_uiState == PairingUiState.success || !mounted) break;
      }

      // If stream ends without registered
      if (!waitingUserShown && mounted) {
        setState(() {
          _uiState = PairingUiState.error;
          _errorMessage = 'Pairing failed: no response from TV';
        });
      }
    } catch (e) {
      AppLogger.error('Pairing error: $e', name: 'PairingPage');
      if (mounted) {
        setState(() {
          _uiState = PairingUiState.error;
          _errorMessage = e.toString();
        });
      }
    }
  }

  void _startCountdown() {
    _countdownTimer?.cancel();
    _countdownTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }
      setState(() {
        _countdown--;
        if (_countdown <= 0) {
          timer.cancel();
        }
      });
    });
  }

  void _retry() {
    setState(() {
      _uiState = PairingUiState.connecting;
      _errorMessage = null;
    });
    _loadDeviceAndPair();
  }

  void _goBack() {
    context.pop();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.pairingTitle),
        leading:
            _uiState == PairingUiState.waitingUser ||
                _uiState == PairingUiState.connecting
            ? null
            : IconButton(
                icon: const Icon(Icons.arrow_back),
                onPressed: _goBack,
              ),
        automaticallyImplyLeading:
            _uiState != PairingUiState.waitingUser &&
            _uiState != PairingUiState.connecting,
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                _buildStateContent(l10n, theme),
                const SizedBox(height: 32),
                _buildActions(l10n),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildStateContent(AppLocalizations l10n, ThemeData theme) {
    return switch (_uiState) {
      PairingUiState.connecting => Column(
        children: [
          const CircularProgressIndicator(),
          const SizedBox(height: 24),
          Text(
            l10n.pairingConnecting(_device?.ip ?? ''),
            style: theme.textTheme.titleMedium,
            textAlign: TextAlign.center,
          ),
        ],
      ),
      PairingUiState.waitingUser => Column(
        children: [
          ScaleTransition(
            scale: _pulseAnimation,
            child: Container(
              width: 120,
              height: 120,
              decoration: BoxDecoration(
                color: theme.colorScheme.primaryContainer,
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.tv,
                size: 64,
                color: theme.colorScheme.onPrimaryContainer,
              ),
            ),
          ),
          const SizedBox(height: 24),
          Text(
            l10n.pairingWaitingTitle,
            style: theme.textTheme.headlineSmall,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 8),
          Text(
            l10n.pairingWaitingDescription,
            style: theme.textTheme.bodyLarge?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 16),
          Text(
            l10n.pairingCountdown(_countdown),
            style: theme.textTheme.displayMedium?.copyWith(
              color: theme.colorScheme.primary,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
      PairingUiState.success => Column(
        children: [
          Icon(Icons.check_circle, size: 80, color: theme.colorScheme.primary),
          const SizedBox(height: 24),
          Text(
            l10n.pairingSuccessTitle,
            style: theme.textTheme.headlineSmall,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 8),
          Text(
            l10n.pairingSuccessDescription,
            style: theme.textTheme.bodyLarge?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
      PairingUiState.error => Column(
        children: [
          Icon(Icons.error_outline, size: 80, color: theme.colorScheme.error),
          const SizedBox(height: 24),
          Text(
            l10n.pairingErrorTitle,
            style: theme.textTheme.headlineSmall,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 8),
          Text(
            _errorMessage ?? l10n.pairingErrorUnknown,
            style: theme.textTheme.bodyLarge?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    };
  }

  Widget _buildActions(AppLocalizations l10n) {
    return switch (_uiState) {
      PairingUiState.connecting ||
      PairingUiState.waitingUser => const SizedBox.shrink(),
      PairingUiState.success => const SizedBox.shrink(),
      PairingUiState.error => Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          TextButton(onPressed: _goBack, child: Text(l10n.pairingBackButton)),
          const SizedBox(width: 16),
          FilledButton(onPressed: _retry, child: Text(l10n.pairingRetryButton)),
        ],
      ),
    };
  }
}
