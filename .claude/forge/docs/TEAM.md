# The saas-forge team — gap analysis and roster

How a strong human SaaS engineering org is staffed, mapped to saas-forge.
Every role a senior team relies on has an owner here.

## Roles a real team has → who covers it

| Human role | What they own | saas-forge |
| --- | --- | --- |
| Engineering lead / EM | Routing work, sequencing, quality bar, unblocking | `forge-team` skill (router) + `forge-build` skill (orchestrator) |
| Product manager | Problem, scope, acceptance criteria | `product-architect` |
| Market / user researcher | Competitors, user pain, pricing norms | `market-researcher` |
| Staff architect | System design, data model, API contracts, ADRs | `system-architect` |
| Tech scout | Library/service choices, versions, CVEs | `tech-researcher` |
| Product designer | Flows, screens, states, visual direction, prototype | `ui-designer` |
| Backend engineer | Services, APIs, business logic | `implementer` |
| Frontend engineer | UI implementation, state, a11y, performance | `frontend-engineer` |
| Database engineer / DBA | Schema, migrations, indexes, query plans, data integrity | `database-engineer` |
| Integrations engineer | Payments, email/SMS/WhatsApp, OAuth, webhooks | `integration-engineer` |
| AI engineer | LLM features, RAG, in-product agents, evals, cost, safety | `ai-engineer` |
| ML engineer | Training models on local compute, evaluation, serving | `ml-engineer` + `forge-train` skill |
| SDET | Test strategy, isolation/authz/e2e tests | `test-engineer` |
| Debugger / on-call | Reproduce, root-cause, minimal fix, regression test | `debugger` |
| Code reviewer | Correctness, design fit, maintainability | `code-reviewer` |
| AppSec | Vulnerabilities, tenant leaks, abuse | `security-auditor` |
| QA lead | Acceptance verification with evidence | `qa-evaluator` |
| UX / design QA | Real-user journeys, visual quality, a11y, speed | `ux-evaluator` |
| Head of product / outcome owner | Will it hit its goal; will users love it; beats competitors; measured after launch | `product-evaluator` + `forge-outcomes` skill |
| Performance engineer | Load tests, profiling, budgets | `performance-engineer` |
| DevOps / platform | CI, config, migrations safety, rollout, rollback | `devops-engineer` |
| Technical writer | Docs, API reference, changelog, user help | `tech-writer` |
| Formal methods (optional) | Proofs for critical pure logic | `formal-verifier` (Rattle) |

## Ways of working a real team has → how saas-forge does it

| Practice | saas-forge |
| --- | --- |
| Right-sized process (no 2-week process for a typo) | `team` router picks a track: feature, small change, bug, refactor, upgrade, perf, security, docs, question |
| Discovery before building | research + codebase brief in parallel |
| Requirements clarified with the stakeholder | Clarify phase, unlimited question rounds |
| Design review | UI prototype approval + architecture ADRs |
| Definition of done agreed upfront | sprint contract per feature |
| TDD, small commits | implementer / frontend-engineer, one slice per commit |
| Independent review, never self-graded | 4–5 fresh-context reviewers in parallel |
| CI gates | `quality-gate.sh` + Stop hook that won't let a build end with red gates |
| Guardrails | hooks block destructive commands, secrets, lockfile edits |
| Bug process | `forge-fix` track: failing test first, root cause, regression test |
| Safe refactoring | `forge-refactor` track: characterization tests, behaviour unchanged |
| Dependency hygiene | `forge-upgrade` track with changelog + CVE research |
| Codebase health check | `forge-audit` skill |
| Pull requests | `forge-pr` skill writes the PR (opens it only when you ask) |
| Retrospectives, learning | `retro` step: lessons into `.forge/lessons.md`, agent memory, CLAUDE.md |
| Handover / continuity | `.forge/` memory, `resume`, session-start context |
| Always on | SessionStart hook + CLAUDE.md block route coding work through the team |

## Deliberately not included
- Auto-deploy / auto-push / auto-merge: humans approve releases.
- Real cloud or production access: the agent works on code, CI config and docs only.
