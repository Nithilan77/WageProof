import 'dart:convert';

import 'package:crypto/crypto.dart';

import '../models/event.dart';

/// prevHash of the first event in a chain.
final genesisHash = '0' * 64;

/// JSON with sorted keys, so the same data always gives the same bytes.
String canonical(Object? v) {
  // D14: 500.0 and 500 are different text, so no doubles in hashed data.
  if (v is double) {
    throw ArgumentError.value(v, 'v', 'doubles are not allowed in events');
  }
  if (v is Map) {
    final keys = v.keys.map((k) => k.toString()).toList()..sort();
    return '{${keys.map((k) => '${jsonEncode(k)}:${canonical(v[k])}').join(',')}}';
  }
  if (v is List) return '[${v.map(canonical).join(',')}]';
  return jsonEncode(v);
}

/// SHA-256 of the event body (D16). The stored 'hash' is not part of it.
String eventHash(Map<String, dynamic> e) {
  final body = {
    'id': e['id'],
    'engagementId': e['engagementId'],
    'author': e['author'],
    'authorRole': e['authorRole'],
    'seq': e['seq'],
    'type': e['type'],
    'payload': e['payload'],
    'clientTs': e['clientTs'],
    'prevHash': e['prevHash'],
  };
  return sha256.convert(utf8.encode(canonical(body))).toString();
}

/// Builds the next event in one author's chain for one engagement (D6).
/// [previous] is that chain's latest event, or null for the first one.
Event chainEvent({
  required Event? previous,
  required String id,
  required String engagementId,
  required String author,
  required String authorRole,
  required String type,
  required Map<String, dynamic> payload,
  required DateTime now,
}) {
  final seq = (previous?.seq ?? 0) + 1;
  final prevHash = previous?.hash ?? genesisHash;
  final clientTs = now.toUtc().toIso8601String();
  final hash = eventHash({
    'id': id,
    'engagementId': engagementId,
    'author': author,
    'authorRole': authorRole,
    'seq': seq,
    'type': type,
    'payload': payload,
    'clientTs': clientTs,
    'prevHash': prevHash,
  });
  return Event(
    id: id,
    engagementId: engagementId,
    author: author,
    authorRole: authorRole,
    seq: seq,
    type: type,
    payload: payload,
    clientTs: clientTs,
    prevHash: prevHash,
    hash: hash,
  );
}