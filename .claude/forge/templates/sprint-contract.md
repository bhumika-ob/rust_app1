# Sprint contract: <Feature>

Agreed by: implementer (lead) · qa-evaluator  ·  Date: <YYYY-MM-DD>

## Slices
| # | Slice | ACs | Files (main) | Size |
| --- | --- | --- | --- | --- |
| 1 | <e.g. data model + migration> | AC-1 | | S |

## Verification per acceptance criterion
| AC | How it will be verified (exact) | Test name / command | Threshold |
| --- | --- | --- | --- |
| AC-1 | Integration test creates project as member of tenant A, lists as member of tenant B → empty | `projects.int.test.ts › AC-1: ...` | must pass |

## Global gates (all must pass)
- lint · typecheck · unit · integration · e2e (if present) · build
- no blocker/major findings from code-reviewer and security-auditor
- tenant isolation + authz matrix tests present and passing
- coverage ≥ 90% lines on new code

## Not in this sprint
- …
