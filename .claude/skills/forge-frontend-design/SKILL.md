---
name: forge-frontend-design
description: Product design and frontend craft guide - user flows, layout, typography, spacing, colour, states, motion, microcopy, accessibility and a scoring rubric for design quality. Use when designing, building or reviewing any user interface so it looks distinctive and works well for real users.
---

# Frontend design guide

## 1. Start from the user, not the component
- Write the job: "As a host, I want to see who hasn't replied so I can remind them."
- One primary action per screen; make it visually dominant.
- Count steps for each journey and remove one. Defaults and smart
  pre-filling beat extra fields.
- Design for the real context: phone-first for anything opened from a link
  or message; desktop-first only for heavy admin work — but still usable on mobile.

## 2. Respect the existing product
- Reuse the project's tokens, components and patterns. A new screen should
  look like it always belonged. Don't add a second UI library.
- If there is no design system, define a minimal one first (below) and use
  it everywhere.

## 3. Minimal token set (when none exists)
- Type scale (1.2–1.25 ratio): 12, 14, 16 (body), 20, 24, 30, 36/48 display.
  Max two families: one for UI, optionally one expressive display face for
  public/brand surfaces. Line height 1.5 body, 1.2 headings. Weights 400/500/600.
- Spacing on a 4/8px grid: 4, 8, 12, 16, 24, 32, 48, 64.
- Radius: one small (6–8px) for controls, one larger (12–16px) for cards.
- Colour roles, not raw colours: background, surface, text, muted text,
  border, primary, primary-foreground, success, warning, danger — each with
  a dark-mode value. Text contrast ≥ 4.5:1 (≥ 3:1 for large text/icons).

## 4. Layout & hierarchy
- Clear visual order: page title → key status/summary → primary action → content.
- Generous whitespace; group related things; align to a grid; consistent gutters.
- Line length 50–75 characters for reading text.
- Tables for comparing many rows (sticky header, sortable, filter, bulk
  actions, pagination); cards for browsing visual items. On mobile, tables
  turn into stacked rows with the 2–3 most important fields.

## 5. Avoid the "generic AI template" look
- No default gradient blobs, random glassmorphism, emoji as icons, centered
  everything, or identical three-card feature rows.
- Pick a point of view: a deliberate type pairing, a restrained palette with
  one confident accent, real imagery or illustration that fits the brand.
- Public, expressive surfaces (landing pages, generated invitation sites,
  share pages) deserve more character: strong typography, art direction per
  theme, thoughtful motion — while staying fast and accessible.

## 6. Every state, every time
Loading (skeleton matching final layout, no spinners for > 300ms content),
empty (explain + one call to action + optional sample data), error (what
happened, what to do, retry; keep user input), partial/long data (truncate
with tooltip, wrap long names, handle 0/1/many), no permission (explain who
can grant access), success (inline confirmation or toast, undo where possible).

## 7. Forms
Labels above fields, helpful placeholders only as examples, inline validation
on blur, errors next to the field in plain words, preserve input on error,
disable double submit, correct input types/keyboards on mobile
(`type="email"`, `inputmode="tel"`), autocomplete attributes.

## 8. Motion
Use it to explain change (enter/exit, reorder, expand), 150–250ms, ease-out;
no motion that blocks input; honour `prefers-reduced-motion`.

## 9. Microcopy
Verbs on buttons ("Send invites", not "Submit"). Specific errors ("This link
expired on 12 March. Ask the host for a new one."). No blame, no jargon.

## 10. Designing for delight (users should *like* using it)
- **Fast first win:** get the user to a result they value in minutes —
  smart defaults, templates, sample content, pre-filled data, no blank pages.
- **Show, don't tell:** live previews of what users are making (what guests
  will see), instant feedback on every action.
- **Celebrate milestones:** a small, tasteful moment when something important
  completes (first invite published, all guests replied) — never noisy.
- **Forgiveness:** undo instead of "are you sure?", autosave, recover drafts.
- **Personal touch:** use their names and content, remember preferences,
  sensible suggestions.
- **Shareable pride:** outputs that people want to show others look
  designer-made on a phone, with great share previews (Open Graph image,
  title, description).
- **Calm reliability:** no surprises, clear status, honest progress.

## 11. Accessibility & performance (non-negotiable)
Semantic HTML, keyboard reachable, visible focus, labelled controls, alt
text, 44px touch targets, WCAG 2.2 AA. Mobile LCP < 2.5s, INP < 200ms,
CLS < 0.1: optimise images (modern formats, sizes, lazy-load below fold),
reserve space for media, code-split, avoid layout-shifting fonts.

## Design quality rubric (used by ux-evaluator)
| Criterion | 1 | 3 | 5 | Pass |
| --- | --- | --- | --- | --- |
| Task success | blocked | needs hints | effortless | 5 |
| Clarity & hierarchy | confusing | ok with effort | obvious next step | ≥ 4 |
| Visual craft | misaligned, inconsistent | tidy | polished, rhythmic | ≥ 4 |
| Originality / brand fit | generic template | some character | distinctive, on-brand | ≥ 3 (≥ 4 public) |
| States & resilience | missing | partial | all states designed | ≥ 4 |
| Responsive & mobile | broken | usable | great one-handed | ≥ 4 |
| Accessibility | fails axe | minor issues | clean + keyboard smooth | ≥ 4 |
| Performance | slow, shifty | acceptable | fast, stable | ≥ 4 |
| Microcopy | robotic/vague | fine | human and helpful | ≥ 4 |
