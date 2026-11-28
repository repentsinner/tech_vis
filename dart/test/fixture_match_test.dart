import 'package:test/test.dart';

import 'support/fixture_match.dart';

void main() {
  group('fixturesMatch', () {
    test('accepts identical text', () {
      expect(fixturesMatch('{"a": [1.0, "x"]}', '{"a": [1.0, "x"]}'), isTrue);
    });

    test('accepts numbers that differ in the last bit', () {
      // The same value from two platforms' math libraries.
      expect(
        fixturesMatch('{"x": 421.893387598128}', '{"x": 421.89338759812796}'),
        isTrue,
      );
    });

    test('accepts an integer written for an equal double', () {
      expect(fixturesMatch('{"x": 16}', '{"x": 16.0}'), isTrue);
    });

    final mismatches = [
      (name: 'a number beyond the tolerance', a: '[1.0]', b: '[1.00001]'),
      (name: 'a different string', a: '["135.3°"]', b: '["135.2°"]'),
      (name: 'a missing key', a: '{"a": 1, "b": 2}', b: '{"a": 1}'),
      (name: 'a renamed key', a: '{"a": 1}', b: '{"b": 1}'),
      (name: 'a shorter list', a: '[1, 2]', b: '[1]'),
      (name: 'a number for a string', a: '["1"]', b: '[1]'),
      (name: 'a null for a number', a: '[null]', b: '[0]'),
      (name: 'a boolean flipped', a: '[true]', b: '[false]'),
    ];
    for (final c in mismatches) {
      test('rejects ${c.name}', () {
        expect(fixturesMatch(c.a, c.b), isFalse);
        expect(fixturesMatch(c.b, c.a), isFalse);
      });
    }

    test('rejects text that is not JSON', () {
      expect(fixturesMatch('', '{}'), isFalse);
    });
  });
}
