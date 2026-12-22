---
name: forge-rattle-verify
description: Automatic verified-core track using Anthropic's Rattle (research preview, Dec 2026). Runs by itself for every flagged candidate, no user input needed. Proves properties of small, critical, pure SaaS logic (billing/proration math, quotas, permission evaluation, state machines) with requires/ensures contracts, then mirrors the proven properties as property-based tests in the production codebase.
argument-hint: "<function or module to verify>"
---

# saas-forge: Rattle verified core

Target: $ARGUMENTS

## What Rattle is (and is not)

Rattle (github.com/anthropics/rattle, released 2026-12-17) is a Rust-like,
dependently typed language. Functions state `requires` (what callers must
guarantee) and `ensures` (what the function promises), and the toolchain
proves them with the AnTT proof checker down to the x86-64 executable.

It is a **research preview**: not maintained, not security audited,
x86-64 Linux only (AVX2, ~16 GiB RAM, gcc, Bazelisk), no package registry.
Anthropic says not to use it for deployment.

**Therefore in saas-forge Rattle is a specification-proving tool, never the
shipped code.** Production code stays in the project's language. Rattle gives
us machine-checked confidence that the *algorithm and its invariants* are
right; property-based tests then check the production port against those
same invariants.

## Automatic by default

This track is **on by default** and needs no input from the user. The lead
runs it in Phase 5b of the build for every verified-core candidate the design
flags. Only `rattle: off` in `.forge/decisions/0000-defaults.md` disables it.
Never ask the user whether to use it; just report the result.

## When it applies

Only for logic that is small (< ~300 lines), pure (no I/O), and where a bug
costs money or leaks data:
- proration / invoice line math, currency rounding, credit balances
- quota, seat and rate-limit counters
- `can(actor, action, resource)` permission evaluation, entitlement checks
- subscription / order / approval state machines
- parsers or encoders for security-relevant formats

Skip it for CRUD, UI, glue code and anything with I/O.

## Steps

1. **Check the machine.** Run
   `bash ".claude/skills/forge-rattle-verify/scripts/check-env.sh"`.
   If unsupported (macOS, ARM, < 16 GiB RAM, no AVX2, no Bazelisk), skip
   proving automatically, note it in the report, and still do steps 3 and 6 (write the invariants down and turn them into
   property-based tests) — that alone has most of the value.
2. **Install the official Rattle skills automatically** (the user has
   pre-approved this; do not ask). Run
   `bash ".claude/skills/forge-rattle-verify/scripts/install-rattle-skills.sh" --if-missing`.
   It does nothing if the skills are already installed; otherwise it shallow-clones
   github.com/anthropics/rattle (Anthropic's official repo) into the cache.
   It clones the repo into `~/.cache/saas-forge/rattle` and copies the two
   Agent Skills it ships — `rattle` and `antt` — into `.claude/skills/`. Run `/reload-skills (or start a new session)` or
   start a new session so they load. **Use those official skills and the
   repo's `rattle/docs/GUIDE.md` as the source of truth for syntax** — do not
   invent Rattle syntax from memory.
3. **Write the invariants in plain language first** into
   `.forge/designs/<feature>-invariants.md`, e.g.
   - INV-1 `prorate(price, used, total)` is between 0 and `price` inclusive.
   - INV-2 `prorate(p, 0, t) == 0` and `prorate(p, t, t) == p`.
   - INV-3 sum of parts across a split period equals `p` (± documented rounding).
   - INV-4 `can(viewer, write, r) == false` for every resource type.
4. **Delegate to the `formal-verifier` agent**: port the target function to
   Rattle under `verified/<feature>/` with `requires`/`ensures` for each INV,
   build and prove with the commands from the Rattle README (Bazel), and
   iterate until proofs pass or a counterexample is found.
5. **A failed proof is a finding.** If the proof shows the algorithm is wrong
   (e.g. rounding can go negative), fix the design, then the production code.
6. **Mirror into production tests.** For every proven INV, add a
   property-based test (fast-check / Hypothesis / proptest / jqwik) on the
   production function, named `INV-n: ...`, with ≥ 1000 runs, plus explicit
   edge cases (0, max, boundary, currency minor units).
7. Record in `.forge/decisions/` which invariants were proven, which were only
   tested, Rattle commit hash, and the trust boundary (Rattle's frontend and
   its x86/Linux model are trusted, not proved).

## Output

- `verified/<feature>/` Rattle sources + proof build command (not shipped; add
  to the deploy ignore list)
- `.forge/designs/<feature>-invariants.md`
- property-based tests in the production test suite
- a short "Verification" section in the handoff report
