import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import 'package:wageproof/models/engagement.dart';
import 'package:wageproof/services/db.dart';

const me = 'local-a';
const today = '2026-12-31';

Terms terms(String wagePeriod) => Terms(
  employerName: 'Kumar',
  zone: 'A',
  jobCategory: 'construction',
  job: 'mason',
  agreedWagePaise: 50000,
  wagePeriod: wagePeriod,
  payFrequency: 'weekly',
  startDate: '2026-12-01',
);

void main() {
  late Directory dir;
  late String path;
  late AppDb db;
  late String id;

  setUpAll(() {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  });

  setUp(() async {
    dir = await Directory.systemTemp.createTemp('wageproof_test');
    path = '${dir.path}/test.db';
    db = await AppDb.open(path);
    id = await db.createEngagement(terms('day'), author: me);
  });

  tearDown(() async {
    await db.close();
    await dir.delete(recursive: true);
  });

  Future<void> mark(
    String engagement, {
    String date = today,
    bool present = true,
    int? minutes,
  }) => db.markAttendance(
    engagement,
    me: me,
    date: date,
    present: present,
    minutes: minutes,
  );

  test('two taps on one date count as one day', () async {
    await mark(id);
    await mark(id);

    expect(await db.daysWorked(id), {today});
  });

  test('undo removes the day, and it can be marked again', () async {
    await mark(id, date: '2026-12-30');
    await mark(id);
    await mark(id, present: false);
    expect(await db.daysWorked(id), {'2026-12-30'});

    await mark(id);
    expect(await db.daysWorked(id), {'2026-12-30', today});
    // Terms plus four taps: undo added an event, it removed nothing.
    expect((await db.events(id)).length, 5);
  });

  test('hourly work needs minutes, but undo does not', () async {
    final hourly = await db.createEngagement(terms('hour'), author: me);

    await expectLater(mark(hourly), throwsArgumentError);
    expect(await db.daysWorked(hourly), <String>{});

    await mark(hourly, minutes: 450);
    expect((await db.events(hourly)).last.payload['minutes'], 450);
    await mark(hourly, present: false);
    expect(await db.daysWorked(hourly), <String>{});
  });

  test('impossible minutes are rejected', () async {
    await expectLater(mark(id, minutes: 0), throwsArgumentError);
    await expectLater(mark(id, minutes: 1441), throwsArgumentError);

    expect((await db.events(id)).length, 1);
  });

  test('an unknown engagement is rejected', () async {
    await expectLater(mark('nope'), throwsStateError);

    expect(await db.events('nope'), isEmpty);
  });

  test('days are counted per engagement and survive a reopen', () async {
    final other = await db.createEngagement(terms('month'), author: me);
    await mark(id);
    await db.close();
    db = await AppDb.open(path);

    expect(await db.daysWorked(id), {today});
    expect(await db.daysWorked(other), <String>{});
  });
}