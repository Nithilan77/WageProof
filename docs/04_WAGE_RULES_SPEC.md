# WageProof: Minimum-Wage Rules Spec

## Principle
Minimum wages are not one number. A rate depends on state (or central sphere), area/zone, nature of employment (job category), skill category, wage period and the effective date of the notification. The app must never guess: if no matching rule exists, the result is CANNOT_CHECK.

## Rule table
| Field | Notes |
|---|---|
| id | unique |
| state | code, e.g. TN (or CENTRAL) (D23) |
| employment | code: construction, domestic_work, shops (D23) |
| skill | unskilled, semi-skilled, skilled, highly-skilled |
| zone | state-specific zone/area (metropolitan, non-metropolitan, rural, or a state zone name) or ALL |
| wage_period | hour, day or month |
| basic_paise | integer paise |
| da_paise | DA/VDA component, integer paise (0 if included) |
| total_paise | what the employer must pay per wage_period |
| effective_from | ISO date |
| effective_to | ISO date or null |
| notification_ref | G.O./gazette number |
| source_url | official page or PDF |
| verified_by, verified_on | two-person check |
| notes | anything odd (age group, hazard class, etc.) |
| job | job-title code where the state notifies by title, else ALL; `skill` is ALL in that case (D27) |
| day_divisor | days per month the order uses to convert daily and monthly rates (26 or 30) |

## Resolution algorithm (rule_resolver.dart)
Input: state, employment, skill, zone, wage_period, date.
1. Filter rules by state, employment, skill, wage_period.
2. Zone: exact match, otherwise ALL, otherwise none.
3. Keep rules with effective_from <= date and (effective_to is null or date <= effective_to).
4. If several remain, take the one with the latest effective_from.
5. If none, return CANNOT_CHECK with the reason.

## Compliance outputs
- `AGREED_BELOW_MINIMUM`: agreed wage (same wage_period) < total_paise
- `AGREED_OK`
- `CANNOT_CHECK`: no rule found, or the agreed wage period differs from the rule's period (do not convert unless a notified divisor exists)
Shortfall (promised vs paid) is computed separately: expected = agreed wage x units worked; shortfall = expected - total paid, floored at 0. Also compute shortfall at the minimum rate: expected_min = minimum x units worked. Units: for wage_period day or hour, the days or hours logged; for month, whole months elapsed since start_date (up to end_date if set), with no daily pro-rating and no divisor unless one is notified (D18). TODO: pin the exact month-counting rule in the Week 4 tests.
Always show: rule source, notification ref, effective date.

## Floor wage (future-proofing)
The Central Government is working on a national floor wage that states may not go below. Keep an optional `floor_wage` table (state/zone, amount, effective_from). If present, effective minimum = max(state rule, floor). Do not implement until a floor wage is actually notified.

## Data collection checklist
- Tamil Nadu: full coverage for the chosen job categories. TN revised rates for 87 categories from 1 April 2026 (valid until 31 March 2027): confirm every figure in the official notification, not from a news site.
- Pick 2 more states (suggested: one neighbouring state and one migrant-origin state) for the rules engine. Choose states whose notifications you can actually find and read.
- Pick 3 job categories for the MVP (suggested: construction helper/mason, domestic work, shop assistant). TODO-VERIFY that each has a notified rate in each target state. Drop a category if it doesn't.
- Official sources only: state labour department sites, state gazettes (e.g. Tamil Nadu stationery and printing gazette), Chief Labour Commissioner (for central sphere). Aggregator sites (WageIndicator, payroll blogs) are for cross-checking only, never as the source of record.
- Two-person rule: one enters, the other verifies against the source and fills verified_by/verified_on.
- Re-check rates at least every 6 months and whenever a new notification appears. Keep old rows (set effective_to) so old engagements are judged against the rate in force at the time.

## Seed file: assets/rules/wage_rules.csv (header)
```
id,state,employment,skill,zone,wage_period,basic_paise,da_paise,total_paise,effective_from,effective_to,notification_ref,source_url,verified_by,verified_on,notes
```
Fill rows from official notifications only. No made-up numbers in the repo.

## Tests (rule_resolver_test.dart)
1. Exact match returns the rule.
2. Date before effective_from returns CANNOT_CHECK.
3. Two versions: a date in the older range returns the old rate, a later date returns the new one.
4. Zone ALL fallback works when no exact zone rule exists.
5. Agreed wage period differs from rule period returns CANNOT_CHECK.
6. Agreed wage equal to the minimum returns AGREED_OK.

## Sources (starting points; verify the latest)
- Business Standard, national floor wage explainer: https://www.business-standard.com/economy/news/govt-begins-national-floor-wage-exercise-changes-explained-126071300483_1.html
- Taxmann, minimum wages under the new labour code (state, location, skill mapping): https://www.taxmann.com/post/blog/minimum-wages-new-labour-code-compliance
- PIB factsheet on the labour codes: https://www.pib.gov.in/FactsheetDetails.aspx?Id=150481
- Ministry of Labour FAQ on the Code on Wages: https://www.labour.gov.in/static/uploads/2026/01/75252c07c1fe3a2f5571ff1464e2375e.pdf
- Tamil Nadu Labour Department and gazette: find the current official notification and link it in each rule row.