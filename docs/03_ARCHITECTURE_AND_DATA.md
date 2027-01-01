# WageProof: Architecture, Data Model and Hash Chain

## Stack
- Flutter (Dart), Android only
- UI imports: this repo takes Material widgets from `package:material_ui/material_ui.dart`, not `package:flutter/material.dart` (see `pubspec.yaml`)
- Local: SQLite (`sqflite`)
- Cloud: Firebase Auth (phone OTP), Cloud Firestore, Firebase Storage (optional photos), Firebase Hosting (optional employer link page)
- Packages: `crypto` (SHA-256), `intl` + `flutter_localizations`, `pdf` + `printing`, `qr_flutter` + `mobile_scanner` (QR join), `flutter_local_notifications`, `uuid`, `share_plus`, `shared_preferences` (language choice)
- State management: keep it simple: `setState` + small service classes; move to Provider only if needed.

## Folder layout
```
lib/
  main.dart
  l10n/            app_en.arb, app_ta.arb, app_hi.arb
  models/          engagement.dart, event.dart, wage_rule.dart
  services/        db.dart, hash_chain.dart, claim_status.dart, rule_resolver.dart, sync.dart, pdf_export.dart
  screens/         onboarding/, engagement/, attendance/, payments/, compliance/, cases/, verify/, settings/
  widgets/         big_button.dart, status_chip.dart, amount_text.dart
test/              hash_chain_test.dart, claim_status_test.dart, rule_resolver_test.dart
assets/rules/      wage_rules.csv   (seed data, see 04)
```

## Why a hash chain and not a blockchain
The parties are known, there is no need for decentralised consensus, and a blockchain adds cost, complexity and energy use. A per-author hash chain gives tamper-evidence: change any past event and every later hash breaks. Server checkpoints (below) add an independent timestamped copy of the chain head.

## Event model
Everything the user records is an immutable event. Current state is computed from events.

| Field | Meaning |
|---|---|
| id | UUID |
| engagementId | engagement this belongs to |
| author | user UID |
| authorRole | worker / employer / mediator |
| seq | 1, 2, 3... per (engagement, author), no gaps |
| type | `engagement_terms`, `terms_confirm`, `attendance`, `payment_claim`, `payment_amend`, `case_note`, `case_status` |
| payload | JSON (see rules below) |
| clientTs | ISO-8601 UTC string from the device |
| prevHash | hash of previous event by the same author (genesis = 64 zeros) |
| hash | SHA-256 of the canonical body: `id`, `engagementId`, `author`, `authorRole`, `seq`, `type`, `payload`, `clientTs`, `prevHash` (D16) |

**One chain per author per engagement**, not one shared chain. Two people writing offline at the same time would fork a shared chain. Payment claims from both sides are compared by `paymentId` in the payload.

**Payload rules:** amounts are integer paise (never doubles); dates are ISO strings; no floating point in hashed data.
- Attendance payload: `{date, present, minutes?}`. `date` is the local date; the highest `seq` for a date wins; `minutes` is an integer, required only for hourly wages (D22).
- Stored values are codes, never translated text: `job_category` = construction / domestic_work / shops; `job` = job-title code; `state` = TN; `zone` = A to D (D23, D27). zone meaning depends on job_category
- Until Firebase Auth (Week 5), `author` = `local-<uuid>`; that data is dropped by a DB version bump (D21).

### Payment claims
- The first party to record a payment creates a `paymentId` (UUID). The other party sees it in a "pending" list and responds with their own claim carrying the same `paymentId`.
- Corrections are `payment_amend` events that point at an earlier event. The old one remains visible.
- A claim's current values are those of its latest `payment_amend`, or of the original claim if it was never amended (D17).

### Claim status (derived on read, no Cloud Functions needed)
| Employer claim | Worker claim | Status |
|---|---|---|
| amount X, date D | amount X, date within 1 day of D | matched |
| X | Y (Y != X) | disputed |
| X | "not received" | disputed |
| X | none, under 48 h | awaiting_worker |
| X | none, over 48 h | unacknowledged |
| none | Y, under 48 h | awaiting_employer |
| none | Y, over 48 h | worker_only |
Verification level: txnId present = L3; matched = L2; one-sided with a third-party attestation = L1; otherwise L0.

Notes:
- There is no separate "employer-only" status: `awaiting_worker` (under 48 h) and `unacknowledged` (over 48 h) are the employer-only states.
- The match window is 1 day (D17). The optional pairing helper (FR-13) is a different feature and keeps its own 2-day window.
- Open until the Week 3 test table: same amount with dates more than 1 day apart, and how "not received" is stored in the payload.

## Hash function (canonical JSON, sorted keys)
```dart
import 'dart:convert';
import 'package:crypto/crypto.dart';

String canonical(Object? v) {
  if (v is Map) {
    final keys = v.keys.map((k) => k.toString()).toList()..sort();
    return '{${keys.map((k) => '${jsonEncode(k)}:${canonical(v[k])}').join(',')}}';
  }
  if (v is List) return '[${v.map(canonical).join(',')}]';
  return jsonEncode(v);
}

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
```
**Verify:** sort events by seq; check seq is 1..n without gaps, each `prevHash` equals the previous `hash`, and each recomputed hash equals the stored one. Return OK or the first broken seq.

## Server checkpoints (reduce history rewriting)
On every sync, write `engagements/{id}/checkpoints/{author}_{seq}` containing the head hash, with a Firestore server timestamp. Rules allow create only. If someone later rebuilds an older chain, it no longer matches the checkpoint.

## PDF statement
The statement shows both parties' claims side by side, verification levels, the compliance result with rule source, both chain head hashes, and a **SHA-256 of the canonical statement data**. A PDF cannot contain its own file hash, so the hash is over the statement data (JSON), and the app's "verify statement" screen recomputes it. Also record the hash and export time in a checkpoint.

## SQLite schema
```sql
-- Cache, rebuilt from engagement_terms / terms_confirm events (D15).
-- Never edited directly: a terms change is a new event, then this row is rebuilt.
CREATE TABLE engagement (
  id TEXT PRIMARY KEY,
  my_role TEXT NOT NULL,                 -- worker | employer | mediator
  employer_name TEXT, employer_phone TEXT, worker_name TEXT,
  state TEXT NOT NULL, zone TEXT,
  job_category TEXT NOT NULL, job TEXT NOT NULL,
  agreed_wage_paise INTEGER NOT NULL,
  wage_period TEXT NOT NULL,             -- hour | day | month
  pay_frequency TEXT, start_date TEXT NOT NULL, end_date TEXT,
  status TEXT NOT NULL DEFAULT 'draft'   -- draft | confirmed | ended
);

CREATE TABLE event (
  id TEXT PRIMARY KEY,
  engagement_id TEXT NOT NULL,
  author TEXT NOT NULL, author_role TEXT NOT NULL,
  seq INTEGER NOT NULL, type TEXT NOT NULL,
  payload TEXT NOT NULL,                 -- canonical JSON
  client_ts TEXT NOT NULL,
  prev_hash TEXT NOT NULL, hash TEXT NOT NULL,
  synced INTEGER NOT NULL DEFAULT 0,
  UNIQUE (engagement_id, author, seq)
);

CREATE TABLE wage_rule (...);            -- see 04_WAGE_RULES_SPEC.md
```

## Firestore layout and rules (principles)
```
users/{uid}
engagements/{eid}                  members: { uid: role }, mediators: [uid]
engagements/{eid}/events/{id}      create-only
engagements/{eid}/checkpoints/{id} create-only
engagements/{eid}/cases/{caseId}   caseId = paymentId (D19)
wageRules/{ruleId}                 read: any signed-in user, write: admin only
```
- A member can read their engagement. A mediator can read only after the worker adds them.
- An event can be created only if `author == request.auth.uid`, `authorRole == members[uid]`, and the role is allowed for that event type. A mediator may only create `case_note` and `case_status`.
- No updates or deletes on events or checkpoints.
- Phone numbers are not stored in readable form in shared documents beyond what the engagement needs.
- A case doc is created if absent by whichever client first sees a mismatch (D19). It holds only the mediator invite and metadata; case status is derived from `case_status` events.

## Sync
Push unsynced events in seq order per author; pull other authors' events; the push is idempotent (event id as the document id). Never rewrite an event after it has synced.