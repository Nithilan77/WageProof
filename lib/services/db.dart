import 'dart:convert';

import 'package:sqflite/sqflite.dart';
import 'package:uuid/uuid.dart';

import '../models/engagement.dart';
import '../models/event.dart';
import 'hash_chain.dart';

/// Local SQLite store. Events are only ever inserted (D4).
class AppDb {
  AppDb._(this._db);

  final Database _db;

  static Future<AppDb> open(String path) async {
    final db = await openDatabase(
      path,
      version: 1,
      onCreate: (db, version) async {
        // A cache rebuilt from events (D15), never the source of truth.
        await db.execute('''
          CREATE TABLE engagement (
            id TEXT PRIMARY KEY,
            my_role TEXT NOT NULL,
            employer_name TEXT, employer_phone TEXT, worker_name TEXT,
            state TEXT NOT NULL, zone TEXT,
            job_category TEXT NOT NULL, skill TEXT NOT NULL,
            agreed_wage_paise INTEGER NOT NULL,
            wage_period TEXT NOT NULL,
            pay_frequency TEXT, start_date TEXT NOT NULL, end_date TEXT,
            status TEXT NOT NULL DEFAULT 'draft'
          )''');
        await db.execute('''
          CREATE TABLE event (
            id TEXT PRIMARY KEY,
            engagement_id TEXT NOT NULL,
            author TEXT NOT NULL, author_role TEXT NOT NULL,
            seq INTEGER NOT NULL, type TEXT NOT NULL,
            payload TEXT NOT NULL,
            client_ts TEXT NOT NULL,
            prev_hash TEXT NOT NULL, hash TEXT NOT NULL,
            synced INTEGER NOT NULL DEFAULT 0,
            UNIQUE (engagement_id, author, seq)
          )''');
      },
    );
    return AppDb._(db);
  }

  Future<void> close() => _db.close();

  /// Saves the first terms of a new engagement and returns its id.
  Future<String> createEngagement(
    Terms terms, {
    required String author,
    DateTime? now,
  }) async {
    final id = const Uuid().v4();
    await appendEvent(
      engagementId: id,
      author: author,
      authorRole: 'worker',
      type: 'engagement_terms',
      payload: terms.toMap(),
      now: now,
    );
    return id;
  }

  /// Chains and saves one event. Reading the latest event and inserting the
  /// new one share a transaction, so two quick taps cannot get the same seq.
  /// New terms also update the cache in that transaction, or nothing is saved.
  Future<Event> appendEvent({
    required String engagementId,
    required String author,
    required String authorRole,
    required String type,
    required Map<String, dynamic> payload,
    DateTime? now,
  }) {
    return _db.transaction((txn) async {
      final rows = await txn.query(
        'event',
        where: 'engagement_id = ? AND author = ?',
        whereArgs: [engagementId, author],
        orderBy: 'seq DESC',
        limit: 1,
      );
      final event = chainEvent(
        previous: rows.isEmpty ? null : _fromRow(rows.first),
        id: const Uuid().v4(),
        engagementId: engagementId,
        author: author,
        authorRole: authorRole,
        type: type,
        payload: payload,
        now: now ?? DateTime.now(),
      );
      await txn.insert('event', _toRow(event));
      if (type == 'engagement_terms') {
        await _rebuild(txn, engagementId, me: author);
      }
      return event;
    });
  }

  /// Rebuilds one cache row from its events (D15). [me] is this phone's author.
  Future<void> rebuildEngagement(String id, {required String me}) =>
      _db.transaction((txn) => _rebuild(txn, id, me: me));

  Future<List<Engagement>> engagements() async {
    final rows = await _db.query(
      'engagement',
      orderBy: 'start_date DESC, employer_name',
    );
    return rows.map(Engagement.fromRow).toList();
  }

  /// Logs a day as worked, or takes it back with present: false. Nothing is
  /// edited: the latest event for a date wins (D22). [date] is the local date,
  /// yyyy-MM-dd. Hourly wages must say how many [minutes].
  Future<void> markAttendance(
    String engagementId, {
    required String me,
    required String date,
    required bool present,
    int? minutes,
  }) async {
    if (minutes != null && (minutes < 1 || minutes > 24 * 60)) {
      throw ArgumentError.value(minutes, 'minutes', 'must be 1 to 1440');
    }
    // single: throws if there is no such engagement.
    final engagement = (await _db.query(
      'engagement',
      where: 'id = ?',
      whereArgs: [engagementId],
    )).single;
    if (present && minutes == null && engagement['wage_period'] == 'hour') {
      throw ArgumentError.notNull('minutes');
    }
    await appendEvent(
      engagementId: engagementId,
      author: me,
      authorRole: 'worker',
      type: 'attendance',
      payload: {'date': date, 'present': present, 'minutes': ?minutes},
    );
  }

  /// The dates currently marked as worked.
  Future<Set<String>> daysWorked(String engagementId) async {
    final rows = await _db.query(
      'event',
      where: 'engagement_id = ? AND type = ? AND author_role = ?',
      whereArgs: [engagementId, 'attendance', 'worker'],
      orderBy: 'seq',
    );
    final latest = <String, bool>{};
    for (final payload in rows.map((r) => _fromRow(r).payload)) {
      latest[payload['date'] as String] = payload['present'] as bool;
    }
    return {
      for (final day in latest.entries)
        if (day.value) day.key,
    };
  }

  /// One engagement's events, grouped by author, in chain order.
  Future<List<Event>> events(String engagementId) async {
    final rows = await _db.query(
      'event',
      where: 'engagement_id = ?',
      whereArgs: [engagementId],
      orderBy: 'author, seq',
    );
    return rows.map(_fromRow).toList();
  }
}

/// The worker's latest terms win. terms_confirm (which sets status) is Week 5,
/// so every row is still 'draft', the column default.
Future<void> _rebuild(Transaction txn, String id, {required String me}) async {
  final terms = await txn.query(
    'event',
    where: 'engagement_id = ? AND type = ? AND author_role = ?',
    whereArgs: [id, 'engagement_terms', 'worker'],
    orderBy: 'seq DESC',
    limit: 1,
  );
  if (terms.isEmpty) return;
  final mine = await txn.query(
    'event',
    where: 'engagement_id = ? AND author = ?',
    whereArgs: [id, me],
    limit: 1,
  );
  await txn.insert('engagement', {
    'id': id,
    'my_role': mine.first['author_role'],
    ...Terms.fromMap(_fromRow(terms.first).payload).toMap(),
  }, conflictAlgorithm: ConflictAlgorithm.replace);
}

Map<String, Object?> _toRow(Event e) => {
  'id': e.id,
  'engagement_id': e.engagementId,
  'author': e.author,
  'author_role': e.authorRole,
  'seq': e.seq,
  'type': e.type,
  'payload': canonical(e.payload),
  'client_ts': e.clientTs,
  'prev_hash': e.prevHash,
  'hash': e.hash,
};

Event _fromRow(Map<String, Object?> r) => Event(
  id: r['id'] as String,
  engagementId: r['engagement_id'] as String,
  author: r['author'] as String,
  authorRole: r['author_role'] as String,
  seq: r['seq'] as int,
  type: r['type'] as String,
  payload: jsonDecode(r['payload'] as String) as Map<String, dynamic>,
  clientTs: r['client_ts'] as String,
  prevHash: r['prev_hash'] as String,
  hash: r['hash'] as String,
);