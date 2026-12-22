---
name: forge-outcomes
description: Post-launch outcome review - compares real usage data of a shipped feature (activation, funnel, retention, feedback, support issues) against the spec's success metrics, finds where users struggle or drop off, and turns findings into a prioritised iteration plan. Use after a feature has been live for a while, or when asked how a feature is performing.
argument-hint: "<feature name or spec path>"
---

# saas-forge: outcomes after launch

Feature: $ARGUMENTS

1. Read the spec's **Success metrics** and **Delight goals**, the handoff
   report, and `.forge/outcome/<feature>.md` (pre-launch evaluation).
2. **Get real data.** In order of preference:
   - an analytics/product tool connected to this session (PostHog, Mixpanel,
     Amplitude, GA4, Segment warehouse, your database read replica) — query
     the tracked events read-only;
   - exports the user provides (CSV/JSON) — ask for exactly which reports
     (funnel for the key job, activation rate, 7/30-day retention, feature
     adoption, error/support tickets, feedback comments);
   - if nothing is available, say so and give the user the exact queries or
     dashboards to create.
   Never query production databases with write access; never paste
   personal data into reports — aggregate only.
3. **Compare** each metric with its target. Find the biggest drop-off step,
   segments that underperform (device, plan, region, new vs returning),
   and recurring themes in feedback/support.
4. **Diagnose** with `product-evaluator` (re-walk the weakest step as the
   affected persona) and `ux-evaluator` if it's a UI problem; `debugger` if
   errors cause it; `performance-engineer` if slowness does.
5. Write `.forge/outcome/<feature>-live-<date>.md`: metric table (target vs
   actual), top 3 problems with evidence, and an **iteration plan** ranked by
   expected impact ÷ effort, each item mapped to a saas-forge track
   (quick / fix / feature) and, where useful, an A/B experiment with a
   success metric.
6. Report the summary and offer to start the top item.
