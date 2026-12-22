@AGENTS.md

## saas-forge — AI engineering team (always use it)
- For ANY request to build, add, change, fix, refactor, upgrade, review or
  ship code in this repo, use the `forge-team` skill first. It picks
  the track (feature / quick / fix / refactor / upgrade / perf / review /
  audit / research / spec / pr) and runs the specialist agents.
- Never skip the track's quality gate or independent review. Never report
  work as done with failing gates.
- Memory: `.forge/progress.md`, `.forge/features.json`, `.forge/lessons.md`;
  specs `.forge/specs/`, designs `.forge/designs/`, ADRs `.forge/decisions/`
- Stack: Laravel for Rust 0.4 (Postgres, Redis, SQS) + Inertia v3 / React 19 / TypeScript / Tailwind 4 (Vite Plus); npm
- Commands: lint `cargo clippy --all-targets -- -D warnings` + `npm run check`;
  typecheck `npm run types:check`; test `cargo test`; build `npm run build`;
  dev `npm run dev` (http://localhost:8000); migrate `laravel migrate`; format `cargo fmt`
- House rules: follow AGENTS.md and its skills under `.agents/skills/`; tests first;
  every AC has a test; no secrets in code; match existing conventions
- Lessons (from retros):
