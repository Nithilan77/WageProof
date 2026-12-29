import 'package:flutter_test/flutter_test.dart';

import 'package:wageproof/models/event.dart';
import 'package:wageproof/services/hash_chain.dart';

// Computed outside Dart (Python json + hashlib) for body() below. If this
// test fails, the format changed and stored events no longer verify.
const golden =
    '43f8764f0d2086a00ffdb5a6204810dbb1a2b01b1ba4d198de3a41d9bf05f5e9';

Map<String, dynamic> body() => {
  'id': 'e1',
  'engagementId': 'g1',
  'author': 'local-a',
  'authorRole': 'worker',
  'seq': 1,
  'type': 'engagement_terms',
  'payload': {'employer_name': 'குமார்', 'agreed_wage_paise': 50050},
  'clientTs': '2026-12-29T04:00:00.000Z',
  'prevHash': '0' * 64,
};

Event next(Event? previous, String id) => chainEvent(
  previous: previous,
  id: id,
  engagementId: 'g1',
  author: 'local-a',
  authorRole: 'worker',
  type: 'attendance',
  payload: {'date': '2026-12-29', 'present': true},
  now: DateTime(2026, 12, 29, 9, 30),
);

void main() {
  test('matches the golden hash', () {
    expect(eventHash(body()), golden);
  });

  test('key order does not matter, including inside the payload', () {
    final reordered = Map.fromEntries(body().entries.toList().reversed);
    reordered['payload'] = {
      'agreed_wage_paise': 50050,
      'employer_name': 'குமார்',
    };
    expect(eventHash(reordered), golden);
  });

  test('changing any field changes the hash', () {
    final changes = <String, Object>{
      'id': 'e2',
      'engagementId': 'g2',
      'author': 'local-b',
      'authorRole': 'employer',
      'seq': 2,
      'type': 'attendance',
      'payload': {'employer_name': 'குமார்', 'agreed_wage_paise': 50051},
      'clientTs': '2026-12-29T04:00:01.000Z',
      'prevHash': '1' * 64,
    };
    expect(changes.keys, unorderedEquals(body().keys));
    changes.forEach((key, value) {
      expect(eventHash({...body(), key: value}), isNot(golden), reason: key);
    });
  });

  test('the stored hash field is not hashed', () {
    expect(eventHash({...body(), 'hash': 'anything'}), golden);
  });

  test('doubles are rejected, even nested', () {
    expect(
      () => canonical({
        'a': [1.5],
      }),
      throwsArgumentError,
    );
    expect(() => canonical({'paise': 50000.0}), throwsArgumentError);
  });

  test('events chain: seq 1, 2, 3 and each prevHash links back', () {
    final first = next(null, 'e1');
    final second = next(first, 'e2');
    final third = next(second, 'e3');

    expect([first.seq, second.seq, third.seq], [1, 2, 3]);
    expect(first.prevHash, genesisHash);
    expect(second.prevHash, first.hash);
    expect(third.prevHash, second.hash);
    for (final e in [first, second, third]) {
      expect(eventHash(e.toMap()), e.hash);
      expect(e.clientTs, endsWith('Z'));
    }
  });
}