# Plan 003: Fix the classic-bundle wiring bug and add the TodoMVC browser suite

> **Executor instructions**: Follow this plan step by step. Run every
> verification command and confirm the expected result before moving to the
> next step. If anything in the "STOP conditions" section occurs, stop and
> report — do not improvise. When done, update the status row for this plan
> in `plans/README.md`.
>
> **Drift check (run first)**: `git diff --stat 591da69..HEAD -- examples/index.html e2e/`
> If any in-scope file changed since this plan was written, compare the
> "Current state" excerpts against the live code before proceeding; on a
> mismatch, treat it as a STOP condition.

## Status

- **Priority**: P1
- **Effort**: M
- **Risk**: LOW
- **Depends on**: plans/002-playwright-e2e-scaffold.md
- **Category**: bug / tests
- **Planned at**: commit `591da69`, 2026-08-15

## Why this matters

`examples/index.html` (line 11) loads `./main-jsx.mjs` — the SAME bundle
that `examples/index-jsx.html` loads. The classic-API bundle
`examples/index.mjs` is built, committed, and never served to any browser.
Every visitor of `/index.html` is silently running the JSX example twice.

This plan fixes the wiring test-first, then locks the full TodoMVC behavior
of BOTH bundles down with one parameterized Playwright suite so the two
compiled artifacts can never silently diverge again.

## Current state

Verified at commit `591da69`:

- **The bug** — `examples/index.html` in full (13 lines):

  ```html
  <!doctype html>
  <html lang="en">
    <head>
      <meta charset="utf-8" />
      <meta name="viewport" content="width=device-width, initial-scale=1" />
      <title>VanRs Examples</title>
      <link rel="stylesheet" href="./styles.css" />
    </head>
    <body>
      <div id="app"></div>
      <script type="module" src="./main-jsx.mjs"></script>
    </body>
  </html>
  ```

  Line 11 must become `./index.mjs`. `examples/index-jsx.html` is identical
  except title `VanRs JSX Example`; it is correct as-is.

- Both bundles render the SAME app (TodoMVC + counter). Behavior contract
  (from `examples/App.res`, which both variants implement):
  - Root: `div.app-shell`. Two `.card` sections: counter (`.card.counter`)
    and TodoMVC (`.card.todomvc`).
  - Counter: buttons `-1` / `+1` / `Reset`, value in `span.counter-value`,
    starts `0`.
  - Todos start as 3 items; item 1 ("Build a tiny reactive UI") is
    completed, items 2 and 3 are not → footer `span.todo-count` reads
    `"2 items left"`.
  - Add: form `.todo-form` with `input#new-todo-input`; typing + Enter
    appends a `.todo-item`, clears the input, count becomes `"3 items left"`.
  - Toggle: `input.toggle` inside an item flips `.completed` on the `li`.
  - Remove: `button.destroy` deletes the item.
  - Filters: `ul.filters` buttons All / Active / Completed; the active one
    has `data-selected="yes"`, others `"no"`.
  - Clear completed: `button.clear-completed` (rendered only when at least
    one todo is completed) removes all completed items.
- Playwright harness exists from plan 002: `e2e/fixtures.mjs` (export
  `{ test, expect }`), config with baseURL `http://localhost:8321`, webServer
  auto-start. `pnpm e2e` = build + bundle + test.
- Commit style: conventional (`fix(examples): ...`, `test(e2e): ...`).

## Commands you will need

| Purpose | Command | Expected on success |
|---------|---------|---------------------|
| Full e2e | `pnpm e2e` | all pass (after Step 3) |
| One file, report | `pnpm exec playwright test e2e/todomvc.spec.mjs --reporter=line` | as stated per step |
| Only the wiring test | `pnpm exec playwright test -g "loads its intended bundle"` | see steps |
| JSDOM suite sanity | `pnpm res:test` | 5 known failures max (unchanged baseline) |

## Scope

**In scope**:
- `examples/index.html` (the one-line fix)
- `e2e/todomvc.spec.mjs` (create)

**Out of scope**:
- `examples/App.res`, `examples/AppJsx.res`, `examples/entry*.mjs` — the apps
  themselves are correct; only the page wiring is wrong.
- `examples/index-jsx.html` — already correct.
- `e2e/fixtures.mjs`, `playwright.config.mjs` — owned by plan 002.
- The 5 pre-existing JSDOM failures.

## Git workflow

- Branch: `advisor/003-todomvc-suite` (on top of 002's branch or after merge)
- Suggested commits: `test(e2e): add failing wiring test for classic bundle`,
  `fix(examples): serve index.mjs on the classic examples page`,
  `test(e2e): cover full todomvc behavior on both bundles`.

## Steps

### Step 1: RED — wiring test fails against today's index.html

Create `e2e/todomvc.spec.mjs`. Start with ONLY the wiring test:

```js
import { test, expect } from "./fixtures.mjs"

const variants = [
  { path: "/index.html", title: "VanRs Examples", bundle: "index.mjs" },
  { path: "/index-jsx.html", title: "VanRs JSX Example", bundle: "main-jsx.mjs" },
]

for (const variant of variants) {
  test.describe(`TodoMVC ${variant.path}`, () => {
    test(`loads its intended bundle (${variant.bundle})`, async ({ page }) => {
      await page.goto(variant.path)
      await expect(page).toHaveTitle(variant.title)
      const src = await page
        .locator("script[type=\"module\"]")
        .getAttribute("src")
      expect(src).toContain(variant.bundle)
    })
  })
}
```

**Verify**: `pnpm exec playwright test -g "loads its intended bundle"` →
exactly ONE failure: the `/index.html` variant, with
`expect(src).toContain("index.mjs")` failing because src is
`./main-jsx.mjs`. The `/index-jsx.html` variant passes. This exact split
(one red, one green) is the right-reason RED — a 404 or timeout is NOT.

### Step 2: GREEN — fix the wiring

In `examples/index.html` line 11 change `./main-jsx.mjs` → `./index.mjs`.

**Verify**: re-run the same command → 2 passed.

### Step 3: Extend to the full behavior suite

Replace the file's content with the complete parameterized suite. Keep the
wiring test as-is, and add inside the same `test.describe` block:

```js
    test("renders the initial app", async ({ page }) => {
      await page.goto(variant.path)
      await expect(page.locator(".app-shell")).toBeVisible()
      await expect(page.locator(".card.counter")).toBeVisible()
      await expect(page.locator(".todo-item")).toHaveCount(3)
      await expect(page.locator(".todo-item").first()).toHaveClass(/completed/)
      await expect(page.locator(".todo-count")).toHaveText("2 items left")
    })

    test("adds a todo via Enter", async ({ page }) => {
      await page.goto(variant.path)
      await page.locator("#new-todo-input").fill("E2E-added todo")
      await page.locator("#new-todo-input").press("Enter")
      await expect(page.locator(".todo-item")).toHaveCount(4)
      await expect(page.locator(".todo-item").last()).toContainText(
        "E2E-added todo"
      )
      await expect(page.locator(".todo-count")).toHaveText("3 items left")
      await expect(page.locator("#new-todo-input")).toHaveValue("")
    })

    test("toggles a todo", async ({ page }) => {
      await page.goto(variant.path)
      await page.locator(".todo-item").nth(1).locator(".toggle").click()
      await expect(page.locator(".todo-item").nth(1)).toHaveClass(/completed/)
      await expect(page.locator(".todo-count")).toHaveText("1 item left")
    })

    test("removes a todo", async ({ page }) => {
      await page.goto(variant.path)
      await page.locator(".todo-item").first().locator(".destroy").click()
      await expect(page.locator(".todo-item")).toHaveCount(2)
      await expect(page.locator(".todo-count")).toHaveText("2 items left")
    })

    test("filters All/Active/Completed", async ({ page }) => {
      await page.goto(variant.path)
      const filters = page.locator(".filters button")
      await filters.filter({ hasText: "Active" }).click()
      await expect(page.locator(".todo-item")).toHaveCount(2)
      await expect(filters.filter({ hasText: "Active" })).toHaveAttribute(
        "data-selected", "yes"
      )
      await filters.filter({ hasText: "Completed" }).click()
      await expect(page.locator(".todo-item")).toHaveCount(1)
      await filters.filter({ hasText: "All" }).click()
      await expect(page.locator(".todo-item")).toHaveCount(3)
    })

    test("clears completed", async ({ page }) => {
      await page.goto(variant.path)
      await page.locator(".clear-completed").click()
      await expect(page.locator(".todo-item")).toHaveCount(2)
      await expect(page.locator(".clear-completed")).toHaveCount(0)
    })

    test("counter demo increments and resets", async ({ page }) => {
      await page.goto(variant.path)
      await expect(page.locator(".counter-value")).toHaveText("0")
      await page.locator(".card.counter").getByRole("button", { name: "+1" }).click()
      await page.locator(".card.counter").getByRole("button", { name: "+1" }).click()
      await expect(page.locator(".counter-value")).toHaveText("2")
      await page.locator(".card.counter").getByRole("button", { name: "Reset" }).click()
      await expect(page.locator(".counter-value")).toHaveText("0")
    })
```

**Verify**: `pnpm exec playwright test e2e/todomvc.spec.mjs --reporter=line`
→ 16 passed (8 tests × 2 variants). If any behavioral test fails on ONE
variant only, that is a real divergence between the two compiled bundles —
STOP and report; do not weaken the assertion.

### Step 4: Mutation check — prove the suite can fail

Two sabotage runs, restoring after each:

1. Revert `examples/index.html` line 11 to `./main-jsx.mjs` → the wiring
   test for `/index.html` fails. Restore the fix.
2. In `examples/App.res`, temporarily change the footer count suffix from
   `" items left"` to `" items remaining"` → run `pnpm e2e` → the
   `renders the initial app` and `adds a todo` tests fail on BOTH variants.
   Restore the source.

**Verify**: each sabotage produced failures; after restores,
`pnpm e2e` is fully green.

## Test plan

- This plan IS tests. Coverage: bundle wiring, initial render, add, toggle,
  remove, filters, clear-completed, counter — × 2 bundles = 16 cases.
- No JSDOM changes; `pnpm res:test` is a regression gate only.

## Done criteria

ALL must hold:

- [ ] `pnpm e2e` exits 0 — 16 passed (2 variants × 8)
- [ ] `examples/index.html` line 11 references `./index.mjs`
- [ ] Both mutation checks observed red, then green after restore
- [ ] `pnpm res:test` failure set unchanged (5 known failures max)
- [ ] `git status` clean of anything outside the in-scope list
- [ ] `plans/README.md` status row updated

## STOP conditions

Stop and report if:

- Step 1's RED is anything other than the `toContain("index.mjs")`
  assertion (e.g. 404, timeout, both variants failing) — the premise of
  this plan is then wrong.
- Any Step 3 test passes on one variant and fails on the other (bundle
  divergence — needs a human decision).
- A test is flaky across 3 consecutive runs (report the trace; do not add
  waits blindly).
- Fixing the wiring reveals the classic bundle itself is broken
  (`index.mjs` fails to render) — that becomes a new bug report, not silent
  spec adjustments.

## Maintenance notes

- The suite is deliberately identical across variants. Any new TodoMVC
  feature must update BOTH `App.res` and `AppJsx.res` or this suite fails —
  that is by design.
- The wiring test asserts the `script[src]` attribute — an implementation
  detail — because the two apps are behaviorally identical; it is the only
  observable difference between the pages besides the title.
