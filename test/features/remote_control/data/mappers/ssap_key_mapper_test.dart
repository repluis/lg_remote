// test/features/remote_control/data/mappers/ssap_key_mapper_test.dart
// Tests for the SSAP key mapper.

import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';

import 'package:lg_remote/features/remote_control/data/mappers/ssap_key_mapper.dart';
import 'package:lg_remote/features/remote_control/domain/entities/remote_key.dart';

void main() {
  group('SsapKeyMapper', () {
    late SsapKeyMapper mapper;

    setUp(() {
      mapper = const SsapKeyMapper();
    });

    group('Power keys', () {
      test('powerOff maps to system/turnOff', () {
        final result = mapper.map(const RemoteKey.powerOff());
        expect(result.isRight(), isTrue);
        result.fold(
          (l) => fail('Expected Right'),
          (r) => expect(
            r,
            isA<WifiRequest>().having(
              (w) => w.uri,
              'uri',
              equals('ssap://system/turnOff'),
            ),
          ),
        );
      });

      test('power returns unsupported (handled specially)', () {
        final result = mapper.map(const RemoteKey.power());
        expect(result.isLeft(), isTrue);
      });

      test('powerOn returns unsupported (WoL handled separately)', () {
        final result = mapper.map(const RemoteKey.powerOn());
        expect(result.isLeft(), isTrue);
      });
    });

    group('Volume & Channel keys', () {
      test('volumeUp maps to audio/volumeUp', () {
        final result = mapper.map(const RemoteKey.volumeUp());
        _expectRequest(result, 'ssap://audio/volumeUp', {});
      });

      test('volumeDown maps to audio/volumeDown', () {
        final result = mapper.map(const RemoteKey.volumeDown());
        _expectRequest(result, 'ssap://audio/volumeDown', {});
      });

      test('mute maps to audio/setMute', () {
        final result = mapper.map(const RemoteKey.mute());
        _expectRequest(result, 'ssap://audio/setMute', {'mute': true});
      });

      test('channelUp maps to tv/channelUp', () {
        final result = mapper.map(const RemoteKey.channelUp());
        _expectRequest(result, 'ssap://tv/channelUp', {});
      });

      test('channelDown maps to tv/channelDown', () {
        final result = mapper.map(const RemoteKey.channelDown());
        _expectRequest(result, 'ssap://tv/channelDown', {});
      });
    });

    group('Navigation keys (pointer socket)', () {
      test('up maps to ptr:UP', () {
        _expectPointer(
          result: mapper.map(const RemoteKey.up()),
          expected: 'UP',
        );
      });

      test('down maps to ptr:DOWN', () {
        _expectPointer(
          result: mapper.map(const RemoteKey.down()),
          expected: 'DOWN',
        );
      });

      test('left maps to ptr:LEFT', () {
        _expectPointer(
          result: mapper.map(const RemoteKey.left()),
          expected: 'LEFT',
        );
      });

      test('right maps to ptr:RIGHT', () {
        _expectPointer(
          result: mapper.map(const RemoteKey.right()),
          expected: 'RIGHT',
        );
      });

      test('ok maps to ptr:ENTER', () {
        _expectPointer(
          result: mapper.map(const RemoteKey.ok()),
          expected: 'ENTER',
        );
      });

      test('back maps to ptr:BACK', () {
        _expectPointer(
          result: mapper.map(const RemoteKey.back()),
          expected: 'BACK',
        );
      });

      test('home maps to ptr:HOME', () {
        _expectPointer(
          result: mapper.map(const RemoteKey.home()),
          expected: 'HOME',
        );
      });

      test('exit maps to ptr:EXIT', () {
        _expectPointer(
          result: mapper.map(const RemoteKey.exit()),
          expected: 'EXIT',
        );
      });

      test('settings maps to ptr:MENU', () {
        _expectPointer(
          result: mapper.map(const RemoteKey.settings()),
          expected: 'MENU',
        );
      });

      test('quickMenu maps to ptr:QMENU', () {
        _expectPointer(
          result: mapper.map(const RemoteKey.quickMenu()),
          expected: 'QMENU',
        );
      });

      test('info maps to ptr:INFO', () {
        _expectPointer(
          result: mapper.map(const RemoteKey.info()),
          expected: 'INFO',
        );
      });

      test('guide maps to ptr:GUIDE', () {
        _expectPointer(
          result: mapper.map(const RemoteKey.guide()),
          expected: 'GUIDE',
        );
      });

      test('input maps to tv/getExternalInputList', () {
        final result = mapper.map(const RemoteKey.input());
        _expectRequest(result, 'ssap://tv/getExternalInputList', {});
      });

      test('subtitles maps to ptr:CC', () {
        _expectPointer(
          result: mapper.map(const RemoteKey.subtitles()),
          expected: 'CC',
        );
      });
    });

    group('Digit keys (pointer socket)', () {
      for (var i = 0; i <= 9; i++) {
        test('digit$i maps to ptr:$i', () {
          final key = _digitKey(i);
          final result = mapper.map(key);
          _expectPointer(result: result, expected: '$i');
        });
      }

      test('dash maps to ptr:DASH', () {
        _expectPointer(
          result: mapper.map(const RemoteKey.dash()),
          expected: 'DASH',
        );
      });
    });

    group('Media keys', () {
      test('play maps to media.controls/play', () {
        _expectRequest(
          mapper.map(const RemoteKey.play()),
          'ssap://media.controls/play',
          {},
        );
      });

      test('pause maps to media.controls/pause', () {
        _expectRequest(
          mapper.map(const RemoteKey.pause()),
          'ssap://media.controls/pause',
          {},
        );
      });

      test('stop maps to media.controls/stop', () {
        _expectRequest(
          mapper.map(const RemoteKey.stop()),
          'ssap://media.controls/stop',
          {},
        );
      });

      test('rewind maps to media.controls/rewind', () {
        _expectRequest(
          mapper.map(const RemoteKey.rewind()),
          'ssap://media.controls/rewind',
          {},
        );
      });

      test('fastForward maps to media.controls/fastForward', () {
        _expectRequest(
          mapper.map(const RemoteKey.fastForward()),
          'ssap://media.controls/fastForward',
          {},
        );
      });
    });

    group('Color keys (pointer socket)', () {
      test('red maps to ptr:RED', () {
        _expectPointer(
          result: mapper.map(const RemoteKey.red()),
          expected: 'RED',
        );
      });

      test('green maps to ptr:GREEN', () {
        _expectPointer(
          result: mapper.map(const RemoteKey.green()),
          expected: 'GREEN',
        );
      });

      test('yellow maps to ptr:YELLOW', () {
        _expectPointer(
          result: mapper.map(const RemoteKey.yellow()),
          expected: 'YELLOW',
        );
      });

      test('blue maps to ptr:BLUE', () {
        _expectPointer(
          result: mapper.map(const RemoteKey.blue()),
          expected: 'BLUE',
        );
      });
    });

    group('Direct input keys', () {
      test('hdmi1 maps to tv/switchInput with HDMI_1', () {
        final result = mapper.map(const RemoteKey.hdmi1());
        _expectRequest(result, 'ssap://tv/switchInput', {'inputId': 'HDMI_1'});
      });

      test('hdmi2 maps to tv/switchInput with HDMI_2', () {
        final result = mapper.map(const RemoteKey.hdmi2());
        _expectRequest(result, 'ssap://tv/switchInput', {'inputId': 'HDMI_2'});
      });

      test('hdmi3 maps to tv/switchInput with HDMI_3', () {
        final result = mapper.map(const RemoteKey.hdmi3());
        _expectRequest(result, 'ssap://tv/switchInput', {'inputId': 'HDMI_3'});
      });

      test('liveTv maps to system.launcher/launch with livetv app', () {
        final result = mapper.map(const RemoteKey.liveTv());
        _expectRequest(result, 'ssap://system.launcher/launch', {
          'id': 'com.webos.app.livetv',
        });
      });
    });

    group('App shortcut keys', () {
      test('netflix maps to system.launcher/launch with netflix', () {
        final result = mapper.map(const RemoteKey.netflix());
        _expectRequest(result, 'ssap://system.launcher/launch', {
          'id': 'netflix',
        });
      });

      test('primeVideo maps to system.launcher/launch with amazon', () {
        final result = mapper.map(const RemoteKey.primeVideo());
        _expectRequest(result, 'ssap://system.launcher/launch', {
          'id': 'amazon',
        });
      });

      test(
        'youtube maps to system.launcher/launch with youtube.leanback.v4',
        () {
          final result = mapper.map(const RemoteKey.youtube());
          _expectRequest(result, 'ssap://system.launcher/launch', {
            'id': 'youtube.leanback.v4',
          });
        },
      );
    });

    group('mutePayload', () {
      test('returns opposite of current mute state', () {
        expect(mapper.mutePayload(false), {'mute': true});
        expect(mapper.mutePayload(true), {'mute': false});
      });
    });
  });
}

void _expectRequest(
  Either<String, WifiCommand> result,
  String expectedUri,
  Map<String, dynamic> expectedPayload,
) {
  expect(result.isRight(), isTrue);
  result.fold(
    (l) => fail('Expected Right, got Left: $l'),
    (r) => expect(
      r,
      isA<WifiRequest>()
          .having((w) => w.uri, 'uri', equals(expectedUri))
          .having((w) => w.payload, 'payload', equals(expectedPayload)),
    ),
  );
}

void _expectPointer({
  required Either<String, WifiCommand> result,
  required String expected,
}) {
  expect(result.isRight(), isTrue);
  result.fold(
    (l) => fail('Expected Right, got Left: $l'),
    (r) => expect(
      r,
      isA<WifiPointerButton>().having((w) => w.name, 'name', equals(expected)),
    ),
  );
}

RemoteKey _digitKey(int digit) {
  return switch (digit) {
    0 => const RemoteKey.digit0(),
    1 => const RemoteKey.digit1(),
    2 => const RemoteKey.digit2(),
    3 => const RemoteKey.digit3(),
    4 => const RemoteKey.digit4(),
    5 => const RemoteKey.digit5(),
    6 => const RemoteKey.digit6(),
    7 => const RemoteKey.digit7(),
    8 => const RemoteKey.digit8(),
    9 => const RemoteKey.digit9(),
    _ => throw ArgumentError('Invalid digit: $digit'),
  };
}
