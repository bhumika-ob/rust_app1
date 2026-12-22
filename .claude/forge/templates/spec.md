# Spec: <Feature name>

- Status: draft | approved
- Owner: <user>  ·  Date: <YYYY-MM-DD>
- Requirement (verbatim): > <paste>

## 1. Problem & outcome
Who has the problem, what they do today, what success looks like (metric).

## 1a. Success metrics (how we will know it worked)
| Metric | Definition (event/funnel) | Target | Measured how |
| --- | --- | --- | --- |
| Activation | e.g. % of new hosts who publish an invitation within 24 h | e.g. ≥ 40% | analytics funnel |
| Time-to-value | e.g. median time from signup to first published invite | e.g. < 10 min | analytics |
| Task success | e.g. % of guests who complete RSVP after opening the link | e.g. ≥ 70% | funnel |
| Retention / repeat use | e.g. hosts who send reminders or create a 2nd event | | |
| Quality signal | e.g. feedback score, support tickets per 100 users | | |

## 1b. Delight goals & competitive bar
- Moments that should make users happy or proud (e.g. "the published site
  looks designer-made on a phone").
- Table stakes we must match, and the differentiator(s) where we must beat
  competitors (from market research).

## 2. Users & roles
| Role | Can | Cannot |
| --- | --- | --- |

## 3. User stories
- As a <role>, I want <capability> so that <benefit>.

## 4. Acceptance criteria (each must be testable)
- **AC-1** Given … When … Then …
- **AC-2** …

## 5. Non-functional requirements
- Tenancy: data scoped to tenant; cross-tenant access returns 404.
- Authorization: <matrix summary>
- Performance: <e.g. p95 < 300 ms for list at 10k rows>
- Limits per plan: <…>
- Audit: <which actions are logged>
- Security/privacy: <PII fields, retention, deletion>
- Accessibility: WCAG 2.2 AA (if UI) · i18n: <yes/no>

## 6. Edge cases
- …

## 7. Out of scope
- …

## 8. Assumptions (decided by the agent, reversible)
- A-1 …

## 9. Open questions — grouped by topic, each with options (recommended first)
### Users & roles
- Q-1 … Options: (a) … (recommended) (b) … — why it matters: …
### Data & rules
- Q-2 …

## 10. Clarification log
| Round | Question | User's answer | Spec change |
| --- | --- | --- | --- |

## 11. References
- Links, research sources, related ADRs.
