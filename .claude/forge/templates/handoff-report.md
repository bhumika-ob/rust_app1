# Handoff: <Feature>

Branch: `forge/<name>` · Commits: <n> · Date: <YYYY-MM-DD>

## What was built
2–4 sentences.

## Acceptance criteria → evidence
| AC | Status | Test(s) |
| --- | --- | --- |

## Quality gates
| Gate | Result |
| --- | --- |
| lint / typecheck / unit / integration / e2e / build | |
| coverage (new code) | |

## Reviews
- Code review: <verdict, findings fixed / remaining minors>
- Security audit: <verdict>
- QA evaluation: <verdict>
- Verification (Rattle, if used): <INV table or "not used">

## Changes
- Data/migrations: <tables, reversible? backfill?>
- API: <new/changed endpoints>
- UI: <routes/components>
- Config: <new env vars (names only)>
- Dependencies: <added + why>

## Assumptions made
- …

## How to run & test
```bash
<install> && <migrate> && <dev>
<test command>
```

## Release & rollback
- Feature flag: <name or n/a>
- Rollout: …
- Rollback: …

## Follow-ups (not blocking)
- …
