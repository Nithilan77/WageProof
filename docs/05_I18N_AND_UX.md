# WageProof: Multilingual and UX Guidelines

## Languages
MVP: English, Tamil, Hindi (Tamil Nadu workers plus migrant workers). Later: Telugu, Bengali, Odia.

## Technical setup (Flutter gen-l10n)
- `l10n.yaml` in project root, `lib/l10n/app_en.arb`, `app_ta.arb`, `app_hi.arb`.
- No hard-coded strings in widgets. Use `AppLocalizations.of(context)!.keyName`.
- Language chosen on first launch, saved, changeable in settings.
- Bundle Noto Sans Tamil and Noto Sans Devanagari fonts in assets (works offline).
- Use Latin digits and the ₹ symbol everywhere for amounts; format dates with `intl`.
- Keep a glossary so terms stay consistent: paid, received, matched, disputed, awaiting, agreement, shortfall, minimum wage, mediator.
- Translation workflow: draft translations (AI-assisted is fine), then review by a native speaker. Do not ship unreviewed Tamil/Hindi wage terms.

## UX rules
- Daily attendance in 3 taps or fewer from app launch: engagement list → engagement → "Worked today" (2 taps), no confirm, with Undo (D25).
- Big buttons (48 dp minimum), icon + text label, one main action per screen.
- Status is never colour-only: use an icon and a word (matched, disputed, awaiting).
- Plain words, no jargon ("You said you were paid 500. Your employer says 400.").
- Amounts large and always with ₹.
- Confirm before anything that sends or shares data.
- Text scale up to 200% must not break layouts.
- Optional voice read-out (TTS) for key screens.
- Test with at least 5 real users before the pilot.

## Screens (route names)
`/language`, `/login`, `/home` (engagement list), `/engagement/new`, `/engagement/join`, `/engagement/:id` (dashboard), `/attendance`, `/payments`, `/payment/new`, `/payment/:id`, `/compliance`, `/verify`, `/cases`, `/case/:id`, `/export`, `/settings`.

## Dashboard (home of one engagement)
Days worked | Expected | Paid | Shortfall | Last payment date | Compliance badge | Big buttons: "Worked today", "Add payment".