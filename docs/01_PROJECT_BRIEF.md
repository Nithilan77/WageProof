# WageProof: Project Brief

**Course:** UIT3611 Mobile Application Development Laboratory (mini project, Exp 12)
**Team:** Nithilan, Muskan (B.Tech IT, SSN College of Engineering)
**Duration:** 10 weeks
**Status:** Problem statement approved by faculty.

## Faculty feedback (verbatim)
"Strong, socially relevant idea. Use hash-chained records instead of a full blockchain. Define minimum-wage rules by state and job category. Keep the UI simple and multilingual."

How we address it:
1. Hash-chained records: per-author append-only hash chains + server checkpoints (see 03).
2. Minimum-wage rules by state and job category: versioned rules table with effective dates (see 04).
3. Simple, multilingual UI: English, Tamil, Hindi, icon-first design (see 05).

## Problem statement
Daily-wage and domestic workers in India are mostly paid in cash on verbal agreements, with no records. When a worker is underpaid, paid late or not paid, there is no neutral evidence of the wage promised, the days worked or the amount received, so disputes become one person's word against another's. Workers rarely pursue them, and honest employers cannot prove they paid. Existing ledger apps serve shopkeepers and contractors, not workers.

WageProof creates a shared, tamper-evident record of agreed wages, attendance and payments between worker and employer. Each payment is recorded independently by both sides and compared automatically: matches are settled, mismatches become disputes reviewed with a neutral mediator. The app also checks agreed and paid wages against the applicable minimum wage and exports a tamper-evident statement for a labour office or NGO.

## Roles (assigned per engagement, not per account)
- **Worker:** creates the engagement, logs attendance, confirms or disputes each payment, views shortfall, exports statements.
- **Employer:** joins via code/QR, confirms the agreed wage, records payments, can dispute or add notes.
- **Mediator (NGO volunteer, union rep, welfare facilitator):** invited by the worker into a disputed case; reads both sides' records, adds notes, sets case status (open / settled / escalated). Cannot edit any payment.

## How cash is handled
We do not claim to prove cash changed hands. We create two-sided, timestamped, tamper-evident evidence at the time of payment and grade its strength:
- L3 traceable (UPI/bank with transaction ID)
- L2 matched (both parties recorded the same payment)
- L1 witnessed (one-sided but attested by a third party)
- L0 self-reported (one-sided)
Statuses: matched, disputed, awaiting, unacknowledged (employer recorded, worker silent past 48 h), worker-only. A match is not a legal finding and does not mean the wage was lawful: the minimum-wage check is reported separately.

## Novelty
1. Two-sided cash confirmation (two independent claims compared automatically).
2. Worker-first design (existing tools serve the business owner).
3. Graded evidence model (verification levels instead of treating all records alike).
4. Neutral mediation inside the record (read-only mediator).
5. Tamper-evident, evidence-ready export (hash chains, hashed statement data).
6. Ledger + state-wise minimum-wage compliance in one app.

## Scope
In: Android app, Tamil Nadu fully + at least 2 more states for the rules engine, 3 job categories, worker/employer/mediator roles, offline-first, PDF export, English/Tamil/Hindi.
Out: filing complaints automatically, in-app payments, PF/ESI/bonus, overtime rules, iOS, a real blockchain.

## Success criteria
- End-to-end demo: create engagement, log attendance, two-sided payment (match + mismatch), dispute with mediator, rule check, PDF export, chain verification, tamper detection.
- Pilot with 10-20 workers/employers; metrics: match rate, dispute rate, resolution time, below-minimum agreements detected, usability (task success).
- Final report + paper draft.

## Limitations (state honestly)
Supporting evidence only, not legal advice. Two parties can agree on a false record. A worker may be pressured to confirm. A hash chain detects after-the-fact edits but does not stop someone from rebuilding a whole chain before it syncs (server checkpoints reduce this). Wage rates must be checked against official notifications.

## Ethics
No automatic contact with the employer; worker consents to every share. Collect minimum data. Written consent for the pilot. Retaliation risk is real: design for worker safety.