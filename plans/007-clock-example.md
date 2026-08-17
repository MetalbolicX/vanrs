# Plan 007: Add the clock example (setInterval-driven state)

> **Executor instructions**: Follow this plan step by step. Run every
> verification command and confirm the expected result before moving to the
> next step. If anything in the "STOP conditions" section occurs, stop and
> report — do not improvise. When done, update the status row for this plan
> in `plans/README.md`.
>
> **Drift check (run first)**: `git diff --stat 591da69..HEAD -- examples/ e2e/clock.spec.mjs test/res/e2e/`
> If any in-scope file changed since this plan was written, compare the
> "Current state" excerpts against the live code before proceeding; on a
> mismatch, treat it as a STOP condition.

## Status

- **Priority**: P3
- **Effort**: S
- **Risk**: MED (timer + test-runner interaction)
- **Depends on**: plans/002-playwright-e2e-scaffold.md
- **Category**: tests / dx (new example)
- **Planned at**: commit `591da69`, 2026-08-15

## Why this matters

All existing examples are event-driven. None shows state that updates
itself — the `setInterval` + reactive-text combo that every dashboard,
timer, or polling UI needs. This tiny example proves the reactive text
pipeline (`stateInt` → DOM) works when the update originates OUTSIDE any
user event, in real time, in a real browser.

The risk this plan manages: a live interval in a JSDOM test can keep the
test process alive (hanging the runner). The design therefore exposes a
`stopClock()` the JSDOM teardown calls — the browser page needs no cleanup
(page teardown discards it).

Strict TDD at two levels, same as plans 004–006.

## Current state

Verified at commit `591da69`:

- Same one-app-per-page mechanics as plans 004–006 (entry auto-bundle →
  `bundle-clock.mjs`, per-page CSS, dev source dir, thin entry mount).
- Reactive text child from `src/VanRs.resi`:
  `let stateInt: state<int> => child` — updates the DOM on every `set`.
- State API: `VanRs.state`, `VanRs.get`, `VanRs.set`.
- Async JSDOM test precedent: `TodoMvcE2eTest.res` defines
  `createTestAsyncWith(~setup=DomHelpers.makeContainer, ~teardown=DomHelpers.removeContainer)`
  — async tests exist in this suite; use the same helper.
- `DomHelpers.textOutputStr`… careful — the helper is
  `textContentStr`. Also available: `querySelector`, `makeContainer`,
  `removeContainer`. The `replaceWith` polyfill MUST be inlined at the top
  (stateInt text updates need it in JSDOM).
- Playwright fixtures from plan 002. Playwright's `expect.poll` is
  available for waiting on a changing value.
- Commit style: conventional.

## Commands you will need

| Purpose | Command | Expected on success |
|---------|---------|---------------------|
| Compile | `pnpm res:build` | exit 0 |
| Scoped JSDOM test | `pnpm exec retest --with-dom ./test/res/e2e/ClockDemoTest.res.mjs` | see steps |
| Bundle | `pnpm example:bundle` | `entryClock.mjs` line; exit 0 |
| Browser spec | `pnpm exec playwright test e2e/clock.spec.mjs --reporter=line` | see steps |
| Full gate | `pnpm e2e` + `pnpm res:test` | green / ≤ 5 known failures |

## Scope

**In scope** (create only):
- `e2e/clock.spec.mjs`
- `examples/AppClock.res`
- `test/res/e2e/ClockDemoTest.res`
- `examples/entryClock.mjs`
- `examples/index-clock.html`
- `examples/styles-clock.css`

**Out of scope**:
- Shared files owned by plans 002/003; `src/`; `test/res/utils/`.
- Pause/resume buttons, time formatting (mm:ss), or `Date` display —
  YAGNI; the reactive-update proof needs none of them.

## Git workflow

- Branch: `advisor/007-clock-example`
- Commits: `test(e2e): add failing clock spec`, `test(res): add failing
  clock factory test`, `feat(examples): add clock example`,
  `style(examples): dress the clock page`.

## Steps

### Step 1: Behavior contract

`AppClock` in `examples/AppClock.res`:

- Module-level interval handle:

  ```rescript
  @scope("window") external setInterval: (unit => unit, int) => float = "setInterval"
  @scope("window") external clearInterval: float => unit = "clearInterval"

  let timerId = ref(0.0)
  ```

  (If `@scope` with those signatures does not compile on this ReScript
  version, the fallback is
  `@val external setInterval: (unit -> unit, int) -> float = "setInterval"`
  without scope — window is the global object. Report which one you used.)

- `app()` renders root `div.clock-demo` containing:
  - `h2` "Elapsed seconds";
  - `span.clock-value` with `VanRs.stateInt(elapsed)` — shows `"0"` at
    mount;
  - `p.clock-hint` static text "Updates every second".
- `makeApp(container)`:
  1. creates `elapsed = VanRs.state(0)`;
  2. `timerId.contents := setInterval(() => VanRs.set(elapsed, VanRs.get(elapsed) + 1), 1000)`;
  3. builds the UI closure over `elapsed`;
  4. `VanRs.add(container, [ui])`.
- `let stopClock = (): unit => clearInterval(timerId.contents)` — exported
  for JSDOM teardown ONLY; the browser page never calls it.

### Step 2: RED — browser spec

Create `e2e/clock.spec.mjs`:

```js
import { test, expect } from "./fixtures.mjs"

test("clock starts at zero and ticks up in real time", async ({ page }) => {
  await page.goto("/index-clock.html")
  const value = page.locator(".clock-value")
  await expect(value).toHaveText("0")

  // Poll until the value is at least 2 — tolerant of slow CI, no exact
  // timing assertion (flaky by nature).
  await expect
    .poll(async () => await value.textContent(), { timeout: 8_000 })
    .toMatch(/^[2-9]$/)
})
```

**Verify**: 404-level RED. Record.

### Step 3: Stub page

`index-clock.html` (title `VanRs Clock Example`, `./styles-clock.css`,
`./bundle-clock.mjs`), `entryClock.mjs` stub (`export {}`), minimal
`styles-clock.css` (`.clock-demo { width: min(860px, 100%); margin: 0 auto; display: grid; gap: 16px; text-align: center; }`).

**Verify**: `pnpm example:bundle` logs `entryClock.mjs`; spec fails on
`.clock-value` timeout (right-reason RED). Record.

### Step 4: RED — JSDOM factory test with teardown

Create `test/res/e2e/ClockDemoTest.res`. Structure:

- The inlined `replaceWith` polyfill block (copy from
  `TodoMvcE2eTest.res`).
- `open Test` / `open Assertions`; `let makeApp = AppClock.makeApp`.
- Async container helper with EXTENDED teardown (interval first, then
  container — order matters or the process may hang):

  ```rescript
  let removeContainerAndStopClock = (container): unit => {
    AppClock.stopClock()
    DomHelpers.removeContainer(container)
  }

  let withContainerAsync =
    createTestAsyncWith(
      ~setup=DomHelpers.makeContainer,
      ~teardown=removeContainerAndStopClock,
    )
  ```

Two tests:

1. `"clock mounts showing zero"` (sync or async) — mount; assert
   `textContentStr` of `.clock-value` == "0" and `.clock-hint` exists.
2. `"clock value advances after a second"` (async) — mount; assert "0";
   `Js.Async.sleep` (if unavailable in this ReScript version use
   `@val external sleep` no — instead use the pattern already present in
   this suite: `TodoMvcE2eTest.res` uses async waiting; reuse whatever
   `Test`/`Async` helper it imports — check its imports before writing
   this) roughly 1200 ms; re-read `.clock-value` text; assert
   `text == "1" || text == "2"` (tolerate scheduling jitter — never
   exactly 1).

**Verify**: `pnpm res:build` → compile error: `AppClock` not found. Record.

### Step 5: GREEN — implement `AppClock.res`

Per the Step 1 contract. Then replace `entryClock.mjs` with the real mount
importing `./AppClock.res.mjs`.

**Verify**:
1. `pnpm res:build` → exit 0.
2. `pnpm exec retest --with-dom ./test/res/e2e/ClockDemoTest.res.mjs`
   → 2 passed AND the process EXITS (if retest hangs, `stopClock` is not
   being called or the interval id is wrong — fix before proceeding; a
   hanging suite is a failed step).
3. `pnpm example:bundle && pnpm exec playwright test e2e/clock.spec.mjs --reporter=line`
   → 1 passed.

### Step 6: Mutation checks

1. Change the interval callback to a no-op
   (`() => ()` i.e. `() => ()`— write `() => ignore(0)`) → browser test
   poll times out at 8 s and JSDOM test 2 fails on the advancement
   assertion. Restore.
2. Delete the `stopClock()` call from the teardown → retest HANGS on the
   scoped run (kill it after ~30 s; that hang IS the red). Restore.

**Verify**: both reds observed (the second one as a hang you killed);
scoped runs green and exiting afterwards.

### Step 7: Dress the page

Extend `styles-clock.css` (big monospaced `.clock-value`, muted hint).

**Verify**: `pnpm e2e` fully green.

## Test plan

- Browser: initial "0", tolerant real-time advancement (regex `[2-9]`
  within 8 s — no exact-frame assertion).
- JSDOM: initial render + one advancement with jitter tolerance + teardown
  proves the interval is clearable (no hang).
- Both pre-implementation; both mutation-checked (including the hang).

## Done criteria

ALL must hold:

- [ ] Scoped retest → 2 passed, process exits cleanly (no hang)
- [ ] `pnpm e2e` → all green (canary + todomvc + svg + search + form + clock)
- [ ] `pnpm example:bundle` picks up `entryClock.mjs`, zero script edits
- [ ] No `.res.mjs` committed; `pnpm res:test` ≤ 5 known failures
- [ ] Mutation checks observed (including the intentional hang)
- [ ] `plans/README.md` status row updated

## STOP conditions

Stop and report if:

- retest hangs even WITH `stopClock()` in teardown — the interval handle
  design is wrong for this runner; do not add `process.exit` hacks.
- `@scope("window")` externals fail to compile AND the `@val` fallback
  also fails — report both compiler errors.
- The browser poll regex `[2-9]` never matches within 8 s on repeated runs
  (throttled background tab is normal in headed mode — run headless as
  configured; if it still fails, report the actual text observed).

## Maintenance notes

- If a future example needs its own interval, copy the
  handle+stop-export pattern rather than inventing a lifecycle API —
  examples are not the place for a framework.
- The JSDOM sleep mechanism: whatever `TodoMvcE2eTest.res` already uses
  for async waiting is the canonical pattern — keep this file consistent
  with it.
