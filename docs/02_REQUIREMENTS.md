# WageProof: Requirements

Priority: M = must (MVP), S = should, C = could.

## Functional requirements
| ID | Requirement | P |
|---|---|---|
| FR-01 | Phone OTP login (Firebase Auth) | M |
| FR-02 | Role per engagement (worker / employer / mediator) | M |
| FR-03 | Language choice at first launch, changeable in settings | M |
| FR-04 | Worker creates engagement: employer name, optional phone (D24), state, zone/district, job category, job title (D27), agreed wage, wage period (hour/day/month), pay frequency, start date | M |
| FR-05 | Employer joins via 6-digit code / QR and confirms the agreed terms | M |
| FR-06 | Engagement status: draft, confirmed, ended | M |
| FR-07 | One-tap daily attendance, optional hours | M |
| FR-08 | Back-dated attendance allowed with a "late entry" flag | S |
| FR-09 | Either party creates a payment claim (amount, date, mode, optional txn ID, note) | M |
| FR-10 | The other party responds to that payment with their own amount/date | M |
| FR-11 | Status derived on read: matched, disputed, awaiting, unacknowledged (employer-only past 48 h), worker-only | M |
| FR-12 | Verification level L0-L3 shown on every payment | M |
| FR-13 | Optional pairing helper if both created claims separately (same engagement, date within 2 days) | C |
| FR-14 | Wage rules by state, job category, skill, zone, wage period, effective date | M |
| FR-15 | Compliance check: agreed wage vs minimum; paid vs promised shortfall; "cannot check" when no rule or unit mismatch | M |
| FR-16 | Show rule source and effective date next to every compliance result | M |
| FR-17 | Append-only events; edits are new events that supersede old ones | M |
| FR-18 | Hash chain per author per engagement | M |
| FR-19 | "Verify records" screen that recomputes chains and reports OK / broken at seq N | M |
| FR-20 | Dispute case auto-created on mismatch; both parties can add notes | M |
| FR-21 | Worker invites a mediator by case code | S |
| FR-22 | Mediator view: dispute queue, side-by-side claims, timeline, notes, set case status; no editing of payments | S |
| FR-23 | Settlement recorded as a new matched payment event, never an edit | S |
| FR-24 | PDF statement: both claims side by side, levels, compliance result, chain head hashes, statement-data hash | M |
| FR-25 | Share PDF via system share sheet | M |
| FR-26 | Offline-first with sync on reconnect | M |
| FR-27 | Local reminders (log attendance, response pending) | S |
| FR-28 | UI in English, Tamil, Hindi (all strings externalised) | M |
| FR-29 | Employer link-only confirmation page (no app install) | C |
| FR-30 | Voice prompts (TTS) on key screens | C |

## Non-functional requirements
- Works fully offline for logging; sync is automatic and safe to retry.
- Runs on low-end Android devices; app size small; no heavy dependencies.
- Low-literacy friendly: icon + label, large tap targets (48 dp+), 3 taps or fewer for daily attendance.
- Privacy: minimum data, no ads, no selling data, data export/delete on request.
- Security: Firestore rules enforce who may write which events; events are immutable once written.
- Accessibility: text scale up to 200%, readable contrast, never colour-only status.
- Testability: pure functions for hashing, status and rule resolution with unit tests.

## User stories (acceptance in brackets)
- Worker: "I log today's work in one tap." [attendance saved offline, visible on dashboard]
- Worker: "I record the cash I received and see if my employer agrees." [status changes to matched/disputed after both claims]
- Worker: "I see if my agreed wage is below the minimum." [result with rule source and date, or 'cannot check']
- Employer: "I record that I paid and get a record that I did." [claim stored, shown to worker]
- Mediator: "I open a disputed case and add a note without changing any payment." [no edit controls shown, rules block writes]
- Anyone: "I verify that the records weren't changed." [verify screen shows OK, or the sequence number where it broke]

## Out of scope
Auto-complaint filing, in-app payments, PF/ESI/bonus, overtime, iOS, multi-state UI beyond the rules engine, real blockchain.