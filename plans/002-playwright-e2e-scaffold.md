# Plan 002: Stand up the Playwright E2E scaffold (config, fixtures, bundle script, CI)

> **Executor instructions**: Follow this plan step by step. Run every
> verification command and confirm the expected result before moving to the
> next step. If anything in the "STOP conditions" section occurs, stop and
> report — do not improvise. When done, update the status row for this plan
> in `plans/README.md`.
>
> **Drift check (run first)**: `git diff --stat 591da69..HEAD -- examples/ e2e/ scripts/ package.json .github/workflows/test.yml .gitignore`
> If any in-scope file changed since this plan was written, compare the
> "Current state" excerpts against the live code before proceeding; on a
> mismatch, treat it as a STOP condition.

## Status

- **Priority**: P1
- **Effort**: M
- **Risk**: LOW
- **Depends on**: none
- **Category**: tests / dx
- **Planned at**: commit `591da69`, 2026-08-15

## Why this matters

The repo has JSDOM-level e2e tests (`test/res/e2e/`) that mount the app
factory in-process, but nothing verifies the **compiled browser bundles**
(`examples/index.mjs`, `examples/main-jsx.mjs`) actually work when loaded by
a real browser from a real HTTP server. This plan creates the Playwright
harness (config, shared fixtures, one canary spec, a maintainable bundle
script, and a CI job). Plans 003–007 build their specs on top of it.

This plan is infrastructure; its "feature" is the canary spec, and it is
developed test-first: the spec is written before the harness exists, observed
failing, then made green — then sabotaged once to prove the harness reports
failures.

## Current state

Facts you need (verified at commit `591da69`):

- `package.json` scripts of interest:

  ```json
  "res:build": "rescript",
  "res:test": "retest --with-dom ./test/res/*.res.mjs ./test/res/contract/*.res.mjs ./test/res/ffi/*.res.mjs ./test/res/api/*.res.mjs ./test/res/integration/*.res.mjs ./test/res/e2e/*.res.mjs",
  "serve": "http-server ./examples -p 8000",
  "example:bundle": "deno bundle -o ./examples/main-jsx.mjs ./examples/entryJsx.mjs && deno bundle -o ./examples/index.mjs ./examples/entry.mjs"
  ```

- devDependencies include `http-server@^14.1.1`. `@playwright/test` is NOT
  installed. `playwright-cli` (the interactive browser tool) is available
  globally on this machine but is NOT the test runner — the project needs
  `@playwright/test` as a devDependency.
- `examples/index-jsx.html` exists, loads `./main-jsx.mjs`, has title
  `VanRs JSX Example`, and contains `<div id="app"></div>`. The JSX bundle
  works (verified interactively). This is the canary target.
- No `e2e/` directory, no `playwright.config.*`, no `*.spec.mjs` anywhere.
- `deno` 2.9.5 is installed locally (`deno --version` to confirm).
- `.gitignore` ends with `.codegraph/`. Playwright artifact dirs are not
  ignored yet.
- `.github/workflows/test.yml` has two jobs (`test`, `package`), both:
  checkout → `pnpm/action-setup@v4` (version 11) → `actions/setup-node@v4`
  (node 22, cache pnpm) → `pnpm install --frozen-lockfile` → job steps.
  Match that shape exactly.
- Repo commits use conventional commits, e.g. `fix(jsx): ...`,
  `test(jsx): ...`, `docs: ...`.
- The package manager is pnpm 11 (`packageManager` field). NEVER use npm/yarn.

## Commands you will need

| Purpose | Command | Expected on success |
|---------|---------|---------------------|
| Install deps | `pnpm install` | exit 0 |
| ReScript build | `pnpm res:build` | exit 0 |
| JSDOM suite (full) | `pnpm res:test` | **5 pre-existing failures** (IDs #51 #57 #77 #126 #127) — record the baseline failure list first; your change must not add to it |
| Bundle examples | `pnpm example:bundle` | exit 0; `examples/index.mjs` and `examples/main-jsx.mjs` regenerated |
| Playwright run | `pnpm exec playwright test` | canary passes |

## Scope

**In scope** (the only files you should modify or create):
- `e2e/canary.spec.mjs` (create)
- `e2e/fixtures.mjs` (create)
- `playwright.config.mjs` (create)
- `scripts/bundle-examples.mjs` (create)
- `package.json` (edit: add devDep + 2 script changes)
- `pnpm-lock.yaml` (changes as a side effect of the devDep add — fine)
- `.gitignore` (append)
- `.github/workflows/test.yml` (append one job)

**Out of scope** (do NOT touch):
- `examples/` — no HTML, no `.res`, no bundles regenerated in this plan.
- `test/res/` — the JSDOM suite is untouched.
- `src/` — zero library changes.
- Fixing the 5 pre-existing JSDOM test failures — known, tracked separately.

## Git workflow

- Branch: `advisor/002-playwright-scaffold`
- Conventional commits, one per logical step. Examples from repo history:
  `test(e2e): add failing canary spec before harness`, `chore(e2e): add
  playwright config and fixtures`, `build: bundle examples via discovery
  script`, `ci: add e2e job`.
- Do NOT push or open a PR unless the operator instructed it.

## Steps

### Step 1: RED — write the canary spec before any harness exists

Create `e2e/canary.spec.mjs` with exactly:

```js
import { test, expect } from "./fixtures.mjs"

test("canary: harness serves the JSX example", async ({ page }) => {
  await page.goto("/index-jsx.html")
  await expect(page).toHaveTitle("VanRs JSX Example")
  await expect(page.locator(".app-shell")).toBeVisible()
})
```

It imports `./fixtures.mjs`, which does not exist yet.

**Verify**: `pnpm exec playwright test` → fails with a module-resolution
error for `./fixtures.mjs` (or "playwright: command not found" — both are
valid RED; record which). Do NOT proceed until you have observed a failure.

### Step 2: Install `@playwright/test` and the chromium browser

```bash
pnpm add -D @playwright/test
pnpm exec playwright install chromium
```

**Verify**: `pnpm exec playwright --version` → prints a version; exit 0.

### Step 3: Create the shared fixtures with strict console/page-error policy

Create `e2e/fixtures.mjs` with exactly:

```js
import { test as base, expect } from "@playwright/test"

// Every spec imports { test, expect } from "./fixtures.mjs" — never from
// "@playwright/test" directly. The overridden `page` fixture fails the test
// if the browser reported any page error or console.error while it ran.
// This is the assertion that proves "the compiled JS works on the frontend".
export const test = base.extend({
  page: async ({ page }, use) => {
    const errors = []
    page.on("pageerror", error => errors.push(`pageerror: ${error.message}`))
    page.on("console", msg => {
      if (msg.type() === "error") errors.push(`console.error: ${msg.text()}`)
    })
    await use(page)
    expect(errors, `Browser errors detected:\n${errors.join("\n")}`).toEqual([])
  },
})

export { expect }
```

**Verify**: file exists; no command to run yet.

### Step 4: Create the Playwright config

Create `playwright.config.mjs` with exactly:

```js
import { defineConfig, devices } from "@playwright/test"

export default defineConfig({
  testDir: "./e2e",
  timeout: 30_000,
  fullyParallel: true,
  retries: process.env.CI ? 1 : 0,
  use: {
    baseURL: "http://localhost:8321",
    trace: "on-first-retry",
  },
  webServer: {
    // -c-1 disables caching so rebuilt bundles are always served fresh
    command: "npx http-server ./examples -p 8321 -c-1",
    url: "http://localhost:8321",
    reuseExistingServer: !process.env.CI,
    timeout: 15_000,
  },
  projects: [{ name: "chromium", use: { ...devices["Desktop Chrome"] } }],
})
```

Port 8321 is deliberate — it must not collide with `pnpm serve` (port 8000).

**Verify**: `pnpm exec playwright test --list` → lists 1 test
(`canary: harness serves the JSX example`), exit 0.

### Step 5: GREEN — run the canary

The webServer block auto-starts http-server. If `examples/main-jsx.mjs` is
missing or stale, first run `pnpm example:bundle` (still the old chained-deno
script at this step).

**Verify**: `pnpm exec playwright test` → 1 passed, exit 0. The output shows
the webServer starting on port 8321.

### Step 6: Mutation check — prove the harness can fail

Temporarily change the assertion in `e2e/canary.spec.mjs` to
`await expect(page).toHaveTitle("WRONG TITLE")`, run
`pnpm exec playwright test` → 1 failed. Restore the correct assertion and
re-run → 1 passed. This proves passing is meaningful, not vacuous.

**Verify**: you observed one red and one green run. Keep going only if both
happened.

### Step 7: Replace the chained bundle command with a discovery script

`package.json`'s `example:bundle` currently hard-codes two entries; plans
004–007 add four more examples. Centralize now so later plans add no shared
files.

Create `scripts/bundle-examples.mjs`:

```js
// Bundles every examples/entry*.mjs with deno, writing the output next to it.
// Legacy names keep their historical outputs; new entries follow
// entry<Name>.mjs -> bundle-<name>.mjs (kebab-case).
import { readdirSync } from "node:fs"
import { spawnSync } from "node:child_process"
import { join } from "node:path"

const examplesDir = join(process.cwd(), "examples")
const legacyOutputs = {
  "entry.mjs": "index.mjs",
  "entryJsx.mjs": "main-jsx.mjs",
}

const kebab = s => s.replace(/([a-z0-9])([A-Z])/g, "$1-$2").toLowerCase()

const entries = readdirSync(examplesDir)
  .filter(name => /^entry(\.mjs|[A-Z].*\.mjs)$/.test(name))
  .sort()

if (entries.length === 0) {
  console.error("No examples/entry*.mjs found — nothing to bundle")
  process.exit(1)
}

let failed = false
for (const entry of entries) {
  const stem = entry.replace(/^entry/, "").replace(/\.mjs$/, "")
  const output = legacyOutputs[entry] ?? `bundle-${kebab(stem)}.mjs`
  console.log(`[bundle] ${entry} -> examples/${output}`)
  const result = spawnSync(
    "deno",
    ["bundle", "-o", join("examples", output), join("examples", entry)],
    { stdio: "inherit" }
  )
  if (result.status !== 0) {
    console.error(`[bundle] FAIL: ${entry} (is deno >= 2 installed?)`)
    failed = true
  }
}
process.exit(failed ? 1 : 0)
```

In `package.json` change:
- `"example:bundle": "deno bundle -o ./examples/main-jsx.mjs ./examples/entryJsx.mjs && deno bundle -o ./examples/index.mjs ./examples/entry.mjs"`
  → `"example:bundle": "node scripts/bundle-examples.mjs"`
- Add: `"e2e": "pnpm res:build && pnpm example:bundle && playwright test"`

**Verify**: `pnpm example:bundle` → two `[bundle]` lines, exit 0, and
`git status` shows `examples/index.mjs` + `examples/main-jsx.mjs` modified
(regenerated, expected). Then `pnpm e2e` → canary passes.

### Step 8: Ignore Playwright artifacts

Append to `.gitignore`:

```
# Playwright
test-results/
playwright-report/
.playwright-cli/
```

**Verify**: `git status` does not list `test-results/` after a test run.

### Step 9: Add the CI e2e job

Append to `.github/workflows/test.yml` (same job skeleton as `test`):

```yaml
  e2e:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v4
      - uses: pnpm/action-setup@v4
        with:
          version: 11
      - uses: actions/setup-node@v4
        with:
          node-version: 22
          cache: 'pnpm'
      - uses: denoland/setup-deno@v2
        with:
          deno-version: v2.x
      - run: pnpm install --frozen-lockfile
      - run: pnpm exec playwright install --with-deps chromium
      - run: pnpm e2e
      - uses: actions/upload-artifact@v4
        if: failure()
        with:
          name: playwright-traces
          path: test-results/
```

**Verify**: `node -e "require('js-yaml')"` is NOT needed — instead run:
`node --input-type=module -e "import fs from 'node:fs'; const t = fs.readFileSync('.github/workflows/test.yml','utf8'); console.log(t.includes('e2e:') && t.split('jobs:')[1].split(/\\n  \\w/).length >= 3 ? 'yaml-jobs-ok' : 'CHECK-INDENT-MANUALLY')"`
→ prints `yaml-jobs-ok`. (YAML indent is load-bearing; if in doubt, paste the
file into any YAML validator.) CI cannot be fully verified locally; the push
run is the final gate.

## Test plan

- The canary spec IS this plan's test. No new JSDOM tests.
- Baseline discipline: run `pnpm res:test` before Step 1 and after Step 9;
  the failure list must be identical (expected: the 5 known async/timing
  failures, no more).

## Done criteria

ALL must hold:

- [ ] `pnpm exec playwright test` exits 0 with the canary passing
- [ ] `pnpm example:bundle` exits 0 via the new discovery script
- [ ] `pnpm e2e` exits 0 end-to-end (build + bundle + test)
- [ ] Mutation check in Step 6 was observed (one red, one green)
- [ ] `pnpm res:test` failure set unchanged vs baseline (5 known failures max)
- [ ] `git status` shows changes only in the in-scope list
- [ ] `plans/README.md` status row updated

## STOP conditions

Stop and report (do not improvise) if:

- `pnpm add -D @playwright/test` or `playwright install chromium` fails on
  network grounds twice.
- The canary passes BEFORE Step 5 (harness exists somewhere you did not
  create — investigate).
- The webServer cannot start on port 8321 (something else holds it — report
  the `lsof -i :8321` output).
- `pnpm res:test` grows beyond the 5 known failures at any point.
- The deno bundle script output differs from the legacy outputs for the two
  existing entries (byte-size drift > ~10% vs the committed bundles).

## Maintenance notes

- Plans 003–007 depend on this one; they import `./fixtures.mjs` and add
  specs under `e2e/` plus new `examples/entry<Name>.mjs` files that the
  discovery script picks up automatically (naming: `entrySvg.mjs` →
  `bundle-svg.mjs`).
- If CI e2e flakes, raise `retries` for CI before touching spec timeouts.
- Reviewer focus: the fixtures' error policy (console.error fails the test)
  — if a future example legitimately logs errors, scope an opt-out there
  rather than deleting the policy.
