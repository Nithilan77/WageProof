# WageProof: How We Work

This file explains how we use this Project. Read it first, then 06_PLAN_AND_DECISIONS.md and STATUS.md.

## 1. Files in this Project
| File | Purpose | Changes |
|---|---|---|
| 00_HOW_WE_WORK.md | This file | Rarely |
| 01_PROJECT_BRIEF.md | What we're building and why | Rarely |
| 02_REQUIREMENTS.md | Feature list and priorities | When scope changes |
| 03_ARCHITECTURE_AND_DATA.md | Stack, schema, hash chain, rules | When design changes |
| 04_WAGE_RULES_SPEC.md | Minimum-wage rules model and data checklist | When the rules model changes |
| 05_I18N_AND_UX.md | Languages and UI rules | When UX rules change |
| 06_PLAN_AND_DECISIONS.md | 10-week plan, risks, decisions log | Weekly |
| STATUS.md | Current status | Weekly, replace the old file |

Rule: one version of each file. When a file changes, delete the old version in the Project and upload the new one.

## 2. One chat per week (or per big task)
- Name chats `W<number> – <topic>`, e.g. `W3 – Hash chain and claim status`. Split a heavy week into several chats.
- A new chat sees only the Project instructions and the files above. It does not reliably remember earlier chats. Anything that matters must be written into the files.
- Code lives in Git. Paste the current version of the files being changed into the chat. Never rely on Claude "remembering" earlier code.

## 3. Opening a chat
```
Week N: <goal from the plan>. Read STATUS.md and 06_PLAN_AND_DECISIONS.md first.
Here is the current code for the files we'll touch: <paste files>.
Before writing anything: tell me your plan for this week's tasks with a check for each step, and flag anything in the files that conflicts with it.
```

## 4. During a chat
- Ask for one task at a time and finish it (code, test, check) before starting the next.
- Claude pastes full files with path and run instructions. Save them to the repo immediately.
- If a decision changes, stop and record it right then (see section 6).
- Anything unverified (wage rates, legal points, package versions) is marked TODO-VERIFY and checked against an official source before it goes in the repo.

## 5. Closing a chat
```
Wrap up this chat:
1. Give me the STATUS.md update (done, in progress, blocked, next).
2. List any new or changed decisions as rows for the decisions log.
3. List every file we created or changed, with its path.
4. List open questions for the next chat.
```
Then: update STATUS.md and the decisions log, replace the old files in the Project, commit the code to Git with a clear message.

## 6. Decisions
- All decisions live in the decisions log in 06_PLAN_AND_DECISIONS.md. Format: number, date, decision, reason, who agreed.
- A chat never silently overrides a decision. To change one, both of us agree, and the log row is updated first.
- If a chat suggests something that contradicts a decision, it must say so and ask.

## 7. Roles
- **Owner of STATUS.md and the decisions log:** one person per week (alternate weeks). The other reviews.
- **Code:** work on branches, open pull requests, review each other's code. Nobody merges their own pull request.
- Both of us keep the same Project files. Do not keep a private copy with different decisions.

## 8. Git rules
- Repo structure: `/lib`, `/test`, `/assets`, `/docs` (copy of the Project files).
- Branch per task: `w3-hash-chain`. Commit often, small messages that say what and why.
- Tests must pass before merging.
- Never commit secrets (Firebase keys, google-services.json if the repo is public, keystores).
- Never commit made-up wage rates. Rule rows need a source URL and verified_by.

## 9. Checks before a week is closed
- [ ] The week's "done when" condition from the plan is met
- [ ] Tests pass and the app runs on a real device
- [ ] New strings are in all three language files
- [ ] STATUS.md and the decisions log are updated and uploaded
- [ ] Code is merged and tagged (e.g. `week-3`)

## 10. If something goes wrong
- **Claude contradicts a file:** point to the file and ask it to follow it, or update the file if the file is wrong.
- **A chat got too long or slow:** start a new chat, open it with section 3, and paste only the current files.
- **We disagree on a design:** write both options with pros and cons in the decisions log, then decide together or ask faculty.