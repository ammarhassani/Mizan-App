import 'package:mizan_engine/mizan_engine.dart';
import 'package:test/test.dart';

Map<String, String> _v(int i) => {'en': 'v$i', 'ar': 'ع$i'};

CopyPack _pack() => CopyPack.fromJson({
  'notifications': {
    'rotations': {
      'digest': [_v(0), _v(1), _v(2)],
    },
  },
  'facts': {
    'facts': {'f1': _v(0)},
  },
  'paths': {'customRung': _v(0), 'customStep': _v(1)},
  'seasons': {'scholarsDiffer': _v(0), 'freshStart': _v(1)},
});

void main() {
  test('parses and validates', () {
    final c = _pack();
    expect(c.validate(), isEmpty);
    expect(c.facts['f1'], _v(0));
    expect(c.freshStart, _v(1));
  });

  test('rotation is deterministic and cycles all variants', () {
    final c = _pack();
    final d = CivilDate(2026, 12, 14);
    expect(c.rotation('digest', d), c.rotation('digest', d));
    final seen = {
      for (var i = 0; i < 3; i++) c.rotation('digest', d.addDays(i))['en'],
    };
    expect(seen, {'v0', 'v1', 'v2'});
  });

  test('an unknown key throws', () {
    expect(
      () => CopyPack.fromJson({
        'notifications': {'rotation': {}},
        'facts': {},
        'paths': {},
        'seasons': {},
      }),
      throwsA(isA<FormatException>()),
    );
  });

  test('a variant missing ar fails validation', () {
    final c = CopyPack.fromJson({
      'notifications': {
        'rotations': {
          'digest': [
            {'en': 'x'},
          ],
        },
      },
      'facts': {},
      'paths': {},
      'seasons': {},
    });
    expect(c.validate(), isNotEmpty);
  });
}
