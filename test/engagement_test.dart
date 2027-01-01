import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import 'package:wageproof/models/engagement.dart';
import 'package:wageproof/services/db.dart';

const me = 'local-a';

const terms = Terms(
  employerName: 'குமார்',
  zone: 'A',
  jobCategory: 'shops',
  job: 'shop_assistant',
  agreedWagePaise: 50050,
  wagePeriod: 'day',
  payFrequency: 'weekly',
  startDate: '2026-12-29',
);

void main() {
  late Directory dir;
  late String path;
  late AppDb db;

  setUpAll(() {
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

  test('create saves a terms event and lists a draft engagement', () async {
    final id = await db.createEngagement(terms, author: me);

    final listed = (await db.engagements()).single;
    expect(listed.id, id);
    expect(listed.myRole, 'worker');
    expect(listed.status, 'draft');
    expect(listed.terms.toMap(), terms.toMap());

    final event = (await db.events(id)).single;
    expect(event.type, 'engagement_terms');
    expect(event.payload.containsKey('employer_phone'), isFalse);
  });

  test('a deleted cache row rebuilds identically', () async {
    final id = await db.createEngagement(terms, author: me);
    // A second connection, because AppDb has no way to delete anything.
    final raw = await openDatabase(path, singleInstance: false);
    final before = await raw.query('engagement');

    await raw.delete('engagement');
    expect(await db.engagements(), isEmpty);
    await db.rebuildEngagement(id, me: me);

    expect(await raw.query('engagement'), before);
    await raw.close();
  });

  test('new terms replace the cached row and keep the old event', () async {
    final id = await db.createEngagement(terms, author: me);
    await db.appendEvent(
      engagementId: id,
      author: me,
      authorRole: 'worker',
      type: 'engagement_terms',
      payload: {...terms.toMap(), 'agreed_wage_paise': 60000},
    );

    final listed = (await db.engagements()).single;
    expect(listed.terms.agreedWagePaise, 60000);
    expect((await db.events(id)).map((e) => e.seq).toList(), [1, 2]);
  });

  test('terms that cannot be cached are not saved either', () async {
    await expectLater(
      db.appendEvent(
        engagementId: 'g1',
        author: me,
        authorRole: 'worker',
        type: 'engagement_terms',
        payload: {'employer_name': 'x'},
      ),
      throwsA(isA<TypeError>()),
    );

    expect(await db.events('g1'), isEmpty);
    expect(await db.engagements(), isEmpty);
  });
}