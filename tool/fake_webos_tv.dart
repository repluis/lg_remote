// tool/fake_webos_tv.dart
// Fake webOS TV server for development and testing.
// Run with: dart run tool/fake_webos_tv.dart
// Listens on ws://0.0.0.0:3000 (plain WebSocket, no TLS)
// ignore_for_file: avoid_print

import 'dart:async';
import 'dart:convert';
import 'dart:io';

/// MAC reported by `getinfo` and accepted by the Wake‑on‑LAN listener.
const _fakeMac = 'aa:bb:cc:dd:ee:ff';

/// Simulated TV state.
class _TvState {
  int volume = 15;
  bool mute = false;

  /// False after `ssap://system/turnOff` until a magic packet arrives.
  bool poweredOn = true;
  final Set<WebSocket> sockets = {};

  /// Turns the TV off: drops every connection and refuses new ones.
  void turnOff() {
    poweredOn = false;
    print('TV OFF (send Wake‑on‑LAN to $_fakeMac to turn it on)');
    for (final s in sockets.toList()) {
      s.close();
    }
    sockets.clear();
    _volumeSubscribers.clear();
  }

  /// Turns the TV on after a short boot.
  void wake() {
    if (poweredOn) return;
    print('Magic packet received, booting…');
    Timer(const Duration(seconds: 3), () {
      poweredOn = true;
      print('TV ON');
    });
  }

  final Set<WebSocket> _volumeSubscribers = {};

  void addVolumeSubscriber(WebSocket socket) {
    _volumeSubscribers.add(socket);
    // Send initial volume state
    _sendVolumeEvent(socket);
  }

  void removeVolumeSubscriber(WebSocket socket) {
    _volumeSubscribers.remove(socket);
  }

  void _sendVolumeEvent(WebSocket socket) {
    final event = {
      'type': 'response',
      'id': 'volume_event_${DateTime.now().millisecondsSinceEpoch}',
      'payload': {
        'returnValue': true,
        'subscribed': true,
        'volume': volume,
        'muted': mute,
      },
    };
    socket.add(jsonEncode(event));
  }

  void notifyVolumeSubscribers() {
    for (final socket in _volumeSubscribers) {
      _sendVolumeEvent(socket);
    }
  }

  void volumeUp() {
    volume = (volume + 1).clamp(0, 100);
    notifyVolumeSubscribers();
  }

  void volumeDown() {
    volume = (volume - 1).clamp(0, 100);
    notifyVolumeSubscribers();
  }

  void setMute(bool muted) {
    mute = muted;
    notifyVolumeSubscribers();
  }

  void setVolume(int vol) {
    volume = vol.clamp(0, 100);
    notifyVolumeSubscribers();
  }
}

void main() async {
  final server = await HttpServer.bind(InternetAddress.anyIPv4, 3000);
  print('Fake webOS TV server listening on ws://0.0.0.0:3000');

  final tvState = _TvState();
  const clientKey = 'fake-client-key';
  await _listenWakeOnLan(tvState);

  // Main WebSocket handler
  await for (final request in server) {
    if (!tvState.poweredOn) {
      // A TV in standby does not answer.
      request.response.statusCode = HttpStatus.serviceUnavailable;
      await request.response.close();
      continue;
    }
    if (WebSocketTransformer.isUpgradeRequest(request)) {
      final wsUrl =
          '${request.uri.scheme}://${request.headers.host}${request.uri.path}';
      final tvHost =
          request.headers.host ?? InternetAddress.loopbackIPv4.address;
      final remoteIp = request.connectionInfo?.remoteAddress;
      final webSocket = await WebSocketTransformer.upgrade(request);
      tvState.sockets.add(webSocket);
      print('New WebSocket connection from $remoteIp');

      webSocket.listen(
        (message) => _handleMessage(
          webSocket,
          message,
          tvState,
          clientKey,
          wsUrl,
          tvHost,
        ),
        onDone: () {
          print('WebSocket closed');
          tvState.sockets.remove(webSocket);
          tvState.removeVolumeSubscriber(webSocket);
        },
        onError: (error) {
          print('WebSocket error: $error');
          tvState.removeVolumeSubscriber(webSocket);
        },
      );
    } else {
      // Handle HTTP requests (for SSDP discovery XML, etc.)
      request.response
        ..statusCode = 404
        ..close();
    }
  }
}

/// Listens for Wake‑on‑LAN magic packets (UDP 9) for [_fakeMac].
Future<void> _listenWakeOnLan(_TvState tvState) async {
  final RawDatagramSocket udp;
  try {
    udp = await RawDatagramSocket.bind(InternetAddress.anyIPv4, 9);
  } on SocketException catch (e) {
    print('Wake‑on‑LAN listener disabled (UDP 9 busy?): $e');
    return;
  }
  print('Wake‑on‑LAN listener on udp://0.0.0.0:9 for $_fakeMac');
  final mac = [for (final p in _fakeMac.split(':')) int.parse(p, radix: 16)];
  udp.listen((event) {
    if (event != RawSocketEvent.read) return;
    for (var d = udp.receive(); d != null; d = udp.receive()) {
      final data = d.data;
      if (data.length < 102 || data.take(6).any((b) => b != 0xFF)) continue;
      final matches =
          List.generate(6, (i) => data[6 + i]).toString() == mac.toString();
      if (matches) tvState.wake();
    }
  });
}

/// Handles incoming WebSocket messages for the main socket.
void _handleMessage(
  WebSocket socket,
  dynamic message,
  _TvState tvState,
  String clientKey,
  String socketPath,
  String tvHost,
) {
  print('Received: $message');
  try {
    final Map<String, dynamic> data = jsonDecode(message);
    final type = data['type'] as String?;
    final id = data['id'] as String?;
    final payload = data['payload'] as Map<String, dynamic>?;

    switch (type) {
      case 'register':
        _handleRegister(socket, id, payload, clientKey);
        break;
      case 'request':
        _handleRequest(socket, id, payload, tvState, tvHost);
        break;
      case 'subscribe':
        _handleSubscribe(socket, id, payload, tvState);
        break;
      default:
        _sendResponse(socket, id, {
          'returnValue': false,
          'errorText': 'Unknown type',
        });
    }
  } catch (e) {
    print('Error handling message: $e');
    _sendResponse(socket, null, {
      'returnValue': false,
      'errorText': 'Invalid JSON',
    });
  }
}

/// Handles register messages.
void _handleRegister(
  WebSocket socket,
  String? id,
  Map<String, dynamic>? payload,
  String clientKey,
) {
  final providedKey = payload?['client-key'] as String?;

  if (providedKey == clientKey) {
    // Already paired, send registered immediately
    print('Client key matches, sending registered immediately');
    _sendRegistered(socket, id, clientKey);
  } else {
    // First time pairing, send PROMPT then registered after 2s
    print('New pairing request, sending PROMPT');
    _sendResponse(socket, id, {'pairingType': 'PROMPT'});

    Timer(const Duration(seconds: 2), () {
      if (socket.closeCode == null) {
        print('Sending registered after 2s delay');
        _sendRegistered(socket, id, clientKey);
      }
    });
  }
}

/// Sends the registered response with client key.
void _sendRegistered(WebSocket socket, String? id, String clientKey) {
  final response = {
    'type': 'registered',
    'id': id ?? 'register_0',
    'payload': {'client-key': clientKey},
  };
  socket.add(jsonEncode(response));
}

/// Handles request messages.
void _handleRequest(
  WebSocket socket,
  String? id,
  Map<String, dynamic>? payload,
  _TvState tvState,
  String tvHost,
) {
  final uri = payload?['uri'] as String?;

  switch (uri) {
    case 'ssap://audio/volumeUp':
      tvState.volumeUp();
      _sendResponse(socket, id, {'returnValue': true});
      break;
    case 'ssap://audio/volumeDown':
      tvState.volumeDown();
      _sendResponse(socket, id, {'returnValue': true});
      break;
    case 'ssap://audio/setMute':
      final mute = payload?['mute'] as bool? ?? false;
      tvState.setMute(mute);
      _sendResponse(socket, id, {'returnValue': true});
      break;
    case 'ssap://audio/setVolume':
      final volume = payload?['volume'] as int? ?? 0;
      tvState.setVolume(volume);
      _sendResponse(socket, id, {'returnValue': true});
      break;
    case 'ssap://audio/getVolume':
      _sendResponse(socket, id, {
        'returnValue': true,
        'volume': tvState.volume,
        'muted': tvState.mute,
      });
      break;
    case 'ssap://com.webos.service.networkinput/getPointerInputSocket':
      // Return the pointer socket path
      _sendResponse(socket, id, {
        'returnValue': true,
        'socketPath': 'ws://$tvHost:3000/pointer',
      });
      break;
    case 'ssap://com.webos.applicationManager/listApps':
      _sendResponse(socket, id, {
        'returnValue': true,
        'apps': _getFixedAppList(),
      });
      break;
    case 'ssap://tv/getExternalInputList':
      _sendResponse(socket, id, {
        'returnValue': true,
        'devices': _getFixedInputList(),
      });
      break;
    case 'ssap://com.webos.service.connectionmanager/getinfo':
      _sendResponse(socket, id, {
        'returnValue': true,
        'wiredInfo': {'macAddress': _fakeMac, 'state': 'connected'},
        'wifiInfo': {
          'macAddress': '00:00:00:00:00:00',
          'state': 'disconnected',
        },
      });
      break;
    case 'ssap://system/turnOff':
      _sendResponse(socket, id, {'returnValue': true});
      Timer(const Duration(milliseconds: 300), tvState.turnOff);
      break;
    case 'ssap://system.launcher/launch':
      _sendResponse(socket, id, {'returnValue': true});
      break;
    case 'ssap://media.controls/play':
    case 'ssap://media.controls/pause':
    case 'ssap://media.controls/stop':
    case 'ssap://media.controls/rewind':
    case 'ssap://media.controls/fastForward':
      _sendResponse(socket, id, {'returnValue': true});
      break;
    case 'ssap://tv/channelUp':
    case 'ssap://tv/channelDown':
      _sendResponse(socket, id, {'returnValue': true});
      break;
    case 'ssap://tv/switchInput':
      _sendResponse(socket, id, {'returnValue': true});
      break;
    case 'ssap://com.webos.service.ime/insertText':
    case 'ssap://com.webos.service.ime/deleteCharacters':
    case 'ssap://com.webos.service.ime/sendEnterKey':
      _sendResponse(socket, id, {'returnValue': true});
      break;
    case 'ssap://system.notifications/createToast':
      _sendResponse(socket, id, {'returnValue': true});
      break;
    case 'ssap://system/getSystemInfo':
      _sendResponse(socket, id, {
        'returnValue': true,
        'modelName': 'LG Fake TV',
        'firmwareVersion': '1.0.0',
      });
      break;
    default:
      print('Unknown request URI: $uri');
      _sendResponse(socket, id, {
        'returnValue': false,
        'errorText': 'Unknown URI: $uri',
      });
  }
}

/// Handles subscribe messages.
void _handleSubscribe(
  WebSocket socket,
  String? id,
  Map<String, dynamic>? payload,
  _TvState tvState,
) {
  final uri = payload?['uri'] as String?;

  if (uri == 'ssap://audio/getVolume') {
    tvState.addVolumeSubscriber(socket);
    // Send initial confirmation
    _sendResponse(socket, id, {'returnValue': true, 'subscribed': true});
  } else {
    _sendResponse(socket, id, {
      'returnValue': false,
      'errorText': 'Unknown subscription: $uri',
    });
  }
}

/// Sends a standard response.
void _sendResponse(WebSocket socket, String? id, Map<String, dynamic> payload) {
  final response = {
    'type': 'response',
    'id': id ?? 'unknown',
    'payload': payload,
  };
  socket.add(jsonEncode(response));
  print('Sent response: ${jsonEncode(response)}');
}

/// Fixed app list for listApps.
List<Map<String, dynamic>> _getFixedAppList() {
  return [
    {
      'id': 'com.webos.app.livetv',
      'title': 'Live TV',
      'largeIcon': 'http://fake.tv/icon/livetv.png',
      'icon': 'http://fake.tv/icon/livetv.png',
    },
    {
      'id': 'netflix',
      'title': 'Netflix',
      'largeIcon': 'http://fake.tv/icon/netflix.png',
      'icon': 'http://fake.tv/icon/netflix.png',
    },
    {
      'id': 'youtube.leanback.v4',
      'title': 'YouTube',
      'largeIcon': 'http://fake.tv/icon/youtube.png',
      'icon': 'http://fake.tv/icon/youtube.png',
    },
    {
      'id': 'amazon',
      'title': 'Prime Video',
      'largeIcon': 'http://fake.tv/icon/prime.png',
      'icon': 'http://fake.tv/icon/prime.png',
    },
  ];
}

/// Fixed external input list for getExternalInputList.
List<Map<String, dynamic>> _getFixedInputList() {
  return [
    {'id': 'HDMI_1', 'label': 'HDMI 1', 'icon': 'HDMI_1'},
    {'id': 'HDMI_2', 'label': 'HDMI 2', 'icon': 'HDMI_2'},
    {'id': 'HDMI_3', 'label': 'HDMI 3', 'icon': 'HDMI_3'},
    {'id': 'AV_1', 'label': 'AV', 'icon': 'AV_1'},
  ];
}
