/// One immutable record. Nothing edits an event after it is created:
/// a correction is a new event (D4).
class Event {
  const Event({
    required this.id,
    required this.engagementId,
    required this.author,
    required this.authorRole,
    required this.seq,
    required this.type,
    required this.payload,
    required this.clientTs,
    required this.prevHash,
    required this.hash,
  });

  final String id;
  final String engagementId;
  final String author;
  final String authorRole;
  final int seq;
  final String type;
  final Map<String, dynamic> payload;
  final String clientTs;
  final String prevHash;
  final String hash;

  Map<String, dynamic> toMap() => {
    'id': id,
    'engagementId': engagementId,
    'author': author,
    'authorRole': authorRole,
    'seq': seq,
    'type': type,
    'payload': payload,
    'clientTs': clientTs,
    'prevHash': prevHash,
    'hash': hash,
  };
}