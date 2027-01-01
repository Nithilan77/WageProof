# WageProof: 10-Week Plan, Decisions and Status

## Suggested split (swap halfway so both understand everything)
- **A: Data and integrity:** events, hash chain, claim status, rule resolver, sync, Firestore rules, tests.
- **B: UI and people:** screens, localisation, PDF, mediator UI, pilot recruiting and usability tests.
Both review each other's pull requests.

## Weekly plan
| Week | Deliverable | Done when |
|---|---|---|
| 1 | Repo, Flutter project, Firebase project, requirements frozen, l10n scaffold, UI theme, pilot outreach started | App runs on a device in 3 languages with a placeholder home |
| 2 | SQLite schema, models, engagement create/list, attendance logging (offline), event hashing and chaining | Create engagement, mark attendance, restart app, data persists |
| 3 | Event model, hash chain, claim status function, payment claims (single device, both roles simulated) | Unit tests pass; match and mismatch visible |
| 4 | Wage rules: CSV seed (TN + 2 states, 3 categories), resolver, compliance screen | Rule tests pass; result shows source and date |
| 5 | Firebase Auth (OTP), roles per engagement, QR/code join, sync, Firestore rules, checkpoints | Two real phones share an engagement; rules block cross-writes |
| 6 | Dispute flow, case notes, mediator invitation and read-only view | Mediator cannot edit payments (rules tested) |
| 7 | PDF statement with hashes, verify screen, tamper test, reminders, Tamil and Hindi complete | Edit an event in the DB, verify screen reports the broken seq |
| 8 | Testing pass, low-literacy usability tests (5 users), fixes, performance check | No crash on a full demo script; usability issues logged and fixed |
| 9 | Pilot with 10-20 users, collect metrics, bug fixes | Data collected for match rate, dispute rate, resolution time |
| 10 | Report, paper draft, demo video, final submission | All deliverables submitted |

Start pilot recruiting in week 1-2 (NGO, contractor, domestic workers' group). It is the slowest thing to arrange.

## Definition of done (for any task)
Code compiles, tests pass, runs on a real device, strings localised, pull request reviewed by the other person, status note added.

## Risks
| Risk | Mitigation |
|---|---|
| Wage data collection takes longer than expected | Start in week 1; verify only 3 categories; drop any category without a notification |
| Pilot recruits don't materialise | Outreach in week 1-2; fallback: role-play sessions with volunteers plus a few real users |
| Phone OTP cost/limits | Use Firebase test numbers in development; check quota before pilot |
| Employers won't use the app | Worker-only mode (L0), optional link-only confirmation page |
| Scope creep | MUST items first; mediator UI and link page are the first to cut |
| Hindi/Tamil translation quality | Native review before pilot |

## Decisions log (do not reopen without asking)
| # | Decision |
|---|---|
| D1 | Hash-chained records, not a blockchain (faculty feedback) |
| D2 | Roles belong to the engagement, not the account |
| D3 | Each payment has two independent claims, compared automatically |
| D4 | Events are append-only; corrections are new events |
| D5 | Claim status is derived on read (no Cloud Functions) |
| D6 | One chain per author per engagement; server checkpoints on sync |
| D7 | Local-first SQLite with Firestore sync |
| D8 | Phone OTP login |
| D9 | Wage rules are versioned by effective date and never guessed; CANNOT_CHECK when unsure |
| D10 | MVP languages: English, Tamil, Hindi |
| D11 | Android only |
| D12 | Mediator is read-only on payments |
| D13 | The hash printed in the PDF covers the statement data, not the PDF bytes |
| D14 | Amounts stored as integer paise; no floats in hashed data |

### Decisions from D15 (full format, see 00_HOW_WE_WORK.md section 6)
| # | Date | Decision | Reason | Agreed |
|---|---|---|---|---|
| D15 | 2026-12-19 | The SQLite `engagement` row is a cache rebuilt from `engagement_terms` / `terms_confirm` events; a terms change is a new event | Keeps D4 true: no mutable source of truth | Both |
| D16 | 2026-12-19 | The event hash body includes `id` and `authorRole` | The role is what Firestore rules authorise on, so it must be tamper-evident | Both |
| D17 | 2026-12-19 | The latest `payment_amend` decides a claim's current values; matched means same amount and dates within 1 day | Removes ambiguity in the claim-status table | Both |
| D18 | 2026-12-19 | Monthly wages: expected = agreed wage x whole months elapsed; no daily pro-rating and no divisor unless one is notified | Keeps domestic work (mostly monthly) in scope; consistent with "never guess" (D9) | Both |
| D19 | 2026-12-19 | `caseId = paymentId`, created if absent; the case doc holds only invite/metadata and case status derives from `case_status` events | Prevents duplicate cases from two phones without Cloud Functions (D5) | Both |
| D20 | 2026-12-29 | Events are hashed and chained from Week 2; verify and claim status stay in Week 3 | No stored event is ever rewritten | Both |
| D21 | 2026-12-29 | Until Week 5, author = `local-<uuid>`; that data is dropped by a DB version bump | No auth UID yet | Both |
| D22 | 2026-12-29 | Attendance = `{date, present, minutes?}`; latest seq for a date wins; minutes are integers, required only for hourly | Undo without editing; no floats | Both |
| D23 | 2026-12-29 | Codes: `construction`, `domestic_work`, `shops`; skill as in 04; state `TN`; zone empty for now | Events must match the Week 4 CSV | Both |
| D24 | 2026-12-29 | `employer_phone` is optional, for identification and contact only | Joining uses code/QR | Both |
| D25 | 2026-12-29 | Attendance in 2 taps from the engagement list, no confirm, with Undo | Meets the 3-tap rule | Both |
Stack addition (not a decision row): `shared_preferences` for the language choice.
| D26 | 2026-12-29 | `pay_frequency` codes: `daily`, `weekly`, `monthly` | Stored in events, so fixed before the form is built | Both |
| D27 | 2026-12-31 | Terms store `job` (job-title code) and `zone` instead of `skill`; replaces the skill and zone parts of D23 | TN rates go by job title and zone; mapping titles to skill levels would be guessing (D9) | Both |

Parked, not decided: Firestore `wageRules` vs CSV-only, Firebase Storage, L1 as post-MVP, mediator read scope.

## STATUS.md template (update weekly, re-upload)
```
Week: 
Done this week:
In progress:
Blocked / need decision:
Next week:
Changes to decisions or scope:
```