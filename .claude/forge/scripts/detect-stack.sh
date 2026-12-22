#!/usr/bin/env bash
# Prints the project's stack and the exact commands saas-forge should use.
set -u
root="${CLAUDE_PROJECT_DIR:-$PWD}"
cd "$root" || exit 0

pm=""; lang=""; fw=""; cmds=()
has() { [ -e "$1" ]; }
pkg_has_script() { command -v jq >/dev/null && jq -e --arg s "$1" '.scripts[$s] // empty' package.json >/dev/null 2>&1; }
pkg_has_dep() { grep -q "\"$1\"" package.json 2>/dev/null; }

if has package.json; then
  lang="TypeScript/JavaScript"; has tsconfig.json || lang="JavaScript"
  if has pnpm-lock.yaml; then pm=pnpm; elif has yarn.lock; then pm=yarn; elif has bun.lockb || has bun.lock; then pm=bun; else pm=npm; fi
  for f in next @remix-run/react @sveltejs/kit nuxt @angular/core vue react express fastify @nestjs/core hono @trpc/server; do
    pkg_has_dep "$f" && fw="$fw $f"
  done
  for orm in prisma drizzle-orm typeorm @mikro-orm/core sequelize kysely mongoose; do pkg_has_dep "$orm" && fw="$fw $orm"; done
  for t in vitest jest @playwright/test cypress; do pkg_has_dep "$t" && fw="$fw $t"; done
  run="$pm run"; [ "$pm" = npm ] && run="npm run"
  for s in lint typecheck type-check check test test:unit test:integration test:e2e e2e build dev; do
    pkg_has_script "$s" && cmds+=("$s: $run $s")
  done
fi
if has pyproject.toml || has requirements.txt; then
  lang="$lang Python"
  if has uv.lock; then pm="$pm uv"; elif has poetry.lock; then pm="$pm poetry"; else pm="$pm pip"; fi
  for f in django fastapi flask sqlalchemy alembic pydantic celery pytest; do grep -qi "$f" pyproject.toml requirements*.txt 2>/dev/null && fw="$fw $f"; done
  cmds+=("lint: ruff check ." "typecheck: mypy . (if configured)" "test: pytest -q")
fi
if has go.mod; then lang="$lang Go"; cmds+=("lint: go vet ./..." "test: go test ./..."); fi
if has Gemfile; then lang="$lang Ruby"; grep -q rails Gemfile && fw="$fw rails"; cmds+=("test: bin/rails test or bundle exec rspec"); fi
if has composer.json; then lang="$lang PHP"; grep -q laravel composer.json && fw="$fw laravel"; cmds+=("test: php artisan test"); fi
if has Cargo.toml; then lang="$lang Rust"; cmds+=("lint: cargo clippy --all-targets -- -D warnings" "test: cargo test"); fi

# Monorepo / workspaces
mono=""
[ -f turbo.json ] && mono="$mono turborepo"
[ -f nx.json ] && mono="$mono nx"
[ -f pnpm-workspace.yaml ] && mono="$mono pnpm-workspaces"
[ -f lerna.json ] && mono="$mono lerna"
grep -q '"workspaces"' package.json 2>/dev/null && mono="$mono package-workspaces"
# Mobile
mobile=""
pkg_has_dep "expo" 2>/dev/null && mobile="$mobile expo"
pkg_has_dep "react-native" 2>/dev/null && mobile="$mobile react-native"
[ -f pubspec.yaml ] && mobile="$mobile flutter"
ls -d ios/*.xcodeproj ios/*.xcworkspace >/dev/null 2>&1 && mobile="$mobile ios-native"
[ -f android/build.gradle ] || [ -f android/build.gradle.kts ] && mobile="$mobile android-native"
if [ -n "$mono" ]; then
  # look into workspace packages for mobile apps too
  for f in apps/*/package.json packages/*/package.json; do
    [ -f "$f" ] || continue
    grep -q '"expo"' "$f" && mobile="$mobile expo($(dirname "$f"))"
    grep -q '"react-native"' "$f" && mobile="$mobile react-native($(dirname "$f"))"
  done
  for f in apps/*/pubspec.yaml; do [ -f "$f" ] && mobile="$mobile flutter($(dirname "$f"))"; done
fi
[ -n "$mono" ] && cmds+=("monorepo gates: quality-gate.sh runs them across all workspace packages")

echo "Language: ${lang:-unknown}"
echo "Package manager: ${pm:-unknown}"
echo "Frameworks/libs:${fw:- none detected}"
[ -n "$mono" ] && echo "Monorepo:$mono"
[ -n "$mobile" ] && echo "Mobile apps:$mobile (UX checks use mobile-snap.sh + Maestro/integration tests)"
[ -f .forge/dev.json ] && echo "Dev environment: .forge/dev.json (start with app-up.sh)" || echo "Dev environment: not configured (.forge/dev.json missing)"
has docker-compose.yml || has compose.yaml && echo "Docker compose: yes"
has .github/workflows && echo "CI: GitHub Actions"
has .gitlab-ci.yml && echo "CI: GitLab CI"
echo "Commands:"
if [ ${#cmds[@]} -eq 0 ]; then echo "  (none detected — ask the user or read README)"; else printf '  %s\n' "${cmds[@]}"; fi
