import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import 'package:wageproof/models/event.dart';
import 'package:wageproof/services/db.dart';
import 'package:wageproof/services/hash_chain.dart';

void main() {
  late Directory dir;
  late String path;
  late AppDb db;

  setUpAll(() {
    // Real SQLite on the laptop; the Android plugin is not there in tests.
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  });

  setUp(() async {
    dir = await Directory.systemTemp.createTemp('wageproof_test');
    path = '${dir.path}/test.db';
    db = await AppDb.open(path);
  });

  tearDown(() async {
    await db.close();
    await dir.delete(recursive: true);
  });

  Future<Event> add({
    String engagement = 'g1',
    String author = 'local-a',
    Map<String, dynamic>? payload,
  }) => db.appendEvent(
    engagementId: engagement,
    author: author,
    authorRole: 'worker',
    type: 'attendance',
    payload: payload ?? {'date': '2026-12-29', 'present': true},
  );

  test('seq goes 1, 2, 3 and each prevHash links back', () async {
    final first = await add();
    final second = await add();
    final third = await add();

    expect([first.seq, second.seq, third.seq], [1, 2, 3]);
    expect(first.prevHash, genesisHash);
    expect(second.prevHash, first.hash);
    expect(third.prevHash, second.hash);
  });

  test('each engagement and author has its own chain', () async {
    await add();
    final otherEngagement = await add(engagement: 'g2');
    final otherAuthor = await add(author: 'local-b');

    for (final e in [otherEngagement, otherAuthor]) {
      expect(e.seq, 1);
      expect(e.prevHash, genesisHash);
    }
  });

  test('appends fired together still get distinct seqs', () async {
    final events = await Future.wait([for (var i = 0; i < 5; i++) add()]);

    expect(events.map((e) => e.seq).toList()..sort(), [1, 2, 3, 4, 5]);
  });

  test('events survive a reopen and still verify', () async {
    final first = await add(
      payload: {'employer_name': 'குமார்', 'agreed_wage_paise': 50050},
    );
    await db.close();
    db = await AppDb.open(path);

    final stored = (await db.events('g1')).single;
    expect(stored.hash, first.hash);
    expect(stored.payload['employer_name'], 'குமார்');
    expect(eventHash(stored.toMap()), stored.hash);

    final second = await add();
    expect(second.seq, 2);
    expect(second.prevHash, first.hash);
  });

  test('a rejected event writes nothing', () async {
    await expectLater(add(payload: {'minutes': 7.5}), throwsArgumentError);

    expect(await db.events('g1'), isEmpty);
    expect((await add()).seq, 1);
  });
}