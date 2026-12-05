// test/features/remote_control/data/models/webos_manifest_test.dart
// Tests for the webOS signed manifest.

import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';

import 'package:lg_remote/features/remote_control/data/models/webos_manifest.dart';

void main() {
  group('webOsManifest', () {
    test('signed block matches snapshot fixture', () {
      const fixtureString = '''
{
  "manifestVersion": 1,
  "appVersion": "1.1",
  "signed": {
    "appId": "com.lge.test",
    "created": "20140509",
    "localizedAppNames": {
      "": "LG Remote App",
      "ko-KR": "리모컨 앱",
      "zxx-XX": "ЛГ Rэмotэ AПП"
    },
    "localizedVendorNames": {
      "": "LG Electronics"
    },
    "permissions": [
      "TEST_SECURE",
      "CONTROL_INPUT_TEXT",
      "CONTROL_MOUSE_AND_KEYBOARD",
      "READ_INSTALLED_APPS",
      "READ_LGE_SDX",
      "READ_NOTIFICATIONS",
      "SEARCH",
      "WRITE_SETTINGS",
      "WRITE_NOTIFICATION_ALERT",
      "CONTROL_POWER",
      "READ_CURRENT_CHANNEL",
      "READ_RUNNING_APPS",
      "READ_UPDATE_INFO",
      "UPDATE_FROM_REMOTE_APP",
      "READ_LGE_TV_INPUT_EVENTS",
      "READ_TV_CURRENT_TIME"
    ],
    "serial": "2f930e2d2cfe083771f68e4fe7bb07",
    "vendorId": "com.lge"
  },
  "permissions": [
    "LAUNCH",
    "LAUNCH_WEBAPP",
    "APP_TO_APP",
    "CLOSE",
    "TEST_OPEN",
    "TEST_PROTECTED",
    "CONTROL_AUDIO",
    "CONTROL_DISPLAY",
    "CONTROL_INPUT_JOYSTICK",
    "CONTROL_INPUT_MEDIA_RECORDING",
    "CONTROL_INPUT_MEDIA_PLAYBACK",
    "CONTROL_INPUT_TV",
    "CONTROL_POWER",
    "CONTROL_TV_SCREEN",
    "READ_APP_STATUS",
    "READ_CURRENT_CHANNEL",
    "READ_INPUT_DEVICE_LIST",
    "READ_NETWORK_STATE",
    "READ_RUNNING_APPS",
    "READ_TV_CHANNEL_LIST",
    "WRITE_NOTIFICATION_TOAST",
    "READ_POWER_STATE",
    "READ_COUNTRY_INFO",
    "CONTROL_INPUT_TEXT",
    "CONTROL_MOUSE_AND_KEYBOARD",
    "READ_INSTALLED_APPS",
    "READ_SETTINGS"
  ],
  "signatures": [
    {
      "signatureVersion": 1,
      "signature": "eyJhbGdvcml0aG0iOiJSU0EtU0hBMjU2Iiwia2V5SWQiOiJ0ZXN0LXNpZ25pbmctY2VydCIsInNpZ25hdHVyZVZlcnNpb24iOjF9.hrVRgjCwXVvE2OOSpDZ58hR+59aFNwYDyjQgKk3auukd7pcegmE2CzPCa0bJ0ZsRAcKkCTJrWo5iDzNhMBWRyaMOv5zWSrthlf7G128qvIlpMT0YNY+n/FaOHE73uLrS/g7swl3/qH/BGFG2Hu4RlL48eb3lLKqTt2xKHdCs6Cd4RMfJPYnzgvI4BNrFUKsjkcu+WD4OO2A27Pq1n50cMchmcaXadJhGrOqH5YmHdOCj5NSHzJYrsW0HPlpuAx/ECMeIZYDh6RMqaFM2DXzdKX9NmmyqzJ3o/0lkk/N97gfVRLW5hA29yeAwaCViZNCP8iC9aO0q9fQojoa7NQnAtw=="
    }
  ]
}
''';
      final fixture = jsonDecode(fixtureString) as Map<String, dynamic>;

      // Compare the entire manifest
      expect(webOsManifest, equals(fixture));

      // Specifically verify the signed block
      expect(webOsManifest['signed'], equals(fixture['signed']));

      // Specifically verify the signature
      final signatures = webOsManifest['signatures'] as List;
      final fixtureSignatures = fixture['signatures'] as List;
      expect(signatures, equals(fixtureSignatures));
    });

    test('signature constant matches expected value', () {
      // The signature is embedded in the manifest, verify it's the exact string
      final signatures = webOsManifest['signatures'] as List;
      expect(signatures.length, equals(1));
      final sig = signatures.first as Map<String, dynamic>;
      expect(sig['signatureVersion'], equals(1));
      expect(
        sig['signature'],
        isA<String>().having((s) => s.length, 'length', greaterThan(100)),
      );
    });

    test('signed block has all required fields', () {
      final signed = webOsManifest['signed'] as Map<String, dynamic>;
      expect(signed['appId'], equals('com.lge.test'));
      expect(signed['created'], equals('20140509'));
      expect(signed['serial'], equals('2f930e2d2cfe083771f68e4fe7bb07'));
      expect(signed['vendorId'], equals('com.lge'));
      expect(signed['localizedAppNames'], isA<Map>());
      expect(signed['localizedVendorNames'], isA<Map>());
      expect(signed['permissions'], isA<List>());
    });

    test('permissions list includes required permissions', () {
      final permissions = webOsManifest['permissions'] as List;
      // Key permissions from aiowebostv
      expect(permissions, contains('CONTROL_INPUT_TEXT'));
      expect(permissions, contains('CONTROL_MOUSE_AND_KEYBOARD'));
      expect(permissions, contains('READ_INSTALLED_APPS'));
      expect(permissions, contains('CONTROL_POWER'));
      expect(permissions, contains('CONTROL_AUDIO'));
    });
  });
}
