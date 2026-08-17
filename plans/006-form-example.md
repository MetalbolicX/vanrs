# Plan 006: Add the form-validation example (derived validity, disabled submit)

> **Executor instructions**: Follow this plan step by step. Run every
> verification command and confirm the expected result before moving to the
> next step. If anything in the "STOP conditions" section occurs, stop and
> report — do not improvise. When done, update the status row for this plan
> in `plans/README.md`.
>
> **Drift check (run first)**: `git diff --stat 591da69..HEAD -- examples/ e2e/form.spec.mjs test/res/e2e/`
> If any in-scope file changed since this plan was written, compare the
> "Current state" excerpts against the live code before proceeding; on a
> mismatch, treat it as a STOP condition.

## Status

- **Priority**: P2
- **Effort**: M
- **Risk**: LOW
- **Depends on**: plans/002-playwright-e2e-scaffold.md
- **Category**: tests / dx (new example)
- **Planned at**: commit `591da69`, 2026-08-15

## Why this matters

No example exercises boolean derived state driving a *property* of an
element (the `disabled` submit), nor the touched/untouched validation UX
that every real form needs. This page showcases `derive` over multiple
states (`name`, `terms`, and the touched flags), `derivedBoolAttr`, and
event `preventDefault` on a real submit — and locks the behavior with
tests at both levels.

Deliberately NO email/regex parsing: string-search APIs would add compiler
uncertainty without demo value. Name length + checkbox covers the derived-
validity surface completely.

Strict TDD at two levels, same as plans 004/005.

## Current state

Verified at commit `591da69`:

- Same one-app-per-page mechanics as plans 004/005 (entry auto-bundle →
  `bundle-form.mjs`, per-page CSS, dev source dir).
- Patterns available in `examples/App.res` to copy:
  - externals: `@get external value`, `@send external trim`, `@send
    external preventDefault`;
  - `readInputValue(event)` helper (see plan 005 "Current state");
  - submit form: `VanRs.form(~props=[VanRs.on("submit", event => { preventDefault(event); ... })], ...)`;
  - `VanRs.derivedBoolAttr("hidden", ...)` — same primitive works for
    `"disabled"`;
  - `VanRs.label`, `VanRs.input` (checkbox: `VanRs.attr("type", "checkbox")`).
- JSDOM helpers: `setInputValue`, `dispatchInputEvent`, `click`,
  `querySelector`, `getAttribute`, `textContentStr`. There is NO
  checkbox-check helper — interact via `DomHelpers.click` on the checkbox
  element (a real click toggles `checked` in JSDOM).
- JSDOM caveat used by this plan's test design: clicking a button that has
  the `disabled` attribute does NOT dispatch submit in JSDOM (same as
  browsers). So success/persistence of `.form-success` is observable
  without reading the `checked` property.
- The `replaceWith` polyfill block from `TodoMvcE2eTest.res` must be
  inlined at the top of the new test file (reactive text updates).
- Playwright fixtures from plan 002; Playwright has built-in
  `toBeDisabled()` / `toBeEnabled()` assertions (they read the real
  `disabled` property — robust against attr-vs-property representation).

## Commands you will need

| Purpose | Command | Expected on success |
|---------|---------|---------------------|
| Compile | `pnpm res:build` | exit 0 |
| Scoped JSDOM test | `pnpm exec retest --with-dom ./test/res/e2e/FormDemoTest.res.mjs` | see steps |
| Bundle | `pnpm example:bundle` | `entryForm.mjs` line; exit 0 |
| Browser spec | `pnpm exec playwright test e2e/form.spec.mjs --reporter=line` | see steps |
| Full gate | `pnpm e2e` + `pnpm res:test` | green / ≤ 5 known failures |

## Scope

**In scope** (create only):
- `e2e/form.spec.mjs`
- `examples/AppForm.res`
- `test/res/e2e/FormDemoTest.res`
- `examples/entryForm.mjs`
- `examples/index-form.html`
- `examples/styles-form.css`

**Out of scope**:
- Shared files owned by plans 002/003; `src/`; `test/res/utils/`.
- Any email/date/regex validation — rejected by design (see "Why").

## Git workflow

- Branch: `advisor/006-form-example`
- Commits: `test(e2e): add failing form spec`, `test(res): add failing form
  factory test`, `feat(examples): add form-validation example`,
  `style(examples): dress the form page`.

## Steps

### Step 1: Behavior contract

`AppForm.makeApp`, inside root `div.form-demo`:

- `h2` "Sign up".
- `form.signup-form` (`preventDefault` on submit) containing:
  - `label` wrapping text "Name" + `input.name-input` (type text);
    on `input` events: set `name` state AND set `nameTouched` state to
    `true`.
  - `p.name-error` text "Name needs at least 2 characters", hidden until
    (`nameTouched` AND trimmed name length < 2); uses
    `derivedBoolAttr("hidden", () => !(touched && invalid))`.
  - `label` wrapping "I agree to the terms" +
    `input.terms-check` (type checkbox); on `click`: set `terms` state to
    the checkbox's checked — reading `checked` needs one external:
    `@get external checked: inputElement => bool = "checked"` applied to
    `event.target` (same `inputElement` external shape as App.res); also
    set `termsTouched` to `true`.
  - `p.terms-error` text "You must accept the terms", hidden until
    (`termsTouched` AND not checked).
  - `button.form-submit` type submit, text "Create account", with
    `derivedBoolAttr("disabled", () => !(nameValid && terms))` where
    `nameValid = trimmed name length >= 2`.
- `p.form-success` text "Account created!" — rendered ON SUBMIT only:
    keep a `submitted` state, set `true` in the submit handler; the
    paragraph is hidden (`derivedBoolAttr("hidden", () => !submitted)`).
    Submit can only fire while the button is enabled (browser guarantee).
- Initial state: name `""`, terms `false`, both touched `false`,
  submitted `false`.

### Step 2: RED — browser spec

Create `e2e/form.spec.mjs`:

```js
import { test, expect } from "./fixtures.mjs"

test.beforeEach(async ({ page }) => {
  await page.goto("/index-form.html")
})

test("submit starts disabled and errors appear after touching", async ({ page }) => {
  await expect(page.locator(".form-demo")).toBeVisible()
  await expect(page.locator(".form-submit")).toBeDisabled()
  await expect(page.locator(".name-error")).toBeHidden()
  await expect(page.locator(".terms-error")).toBeHidden()

  await page.locator(".name-input").fill("A")
  await expect(page.locator(".name-error")).toBeVisible()
  await expect(page.locator(".form-submit")).toBeDisabled()

  await page.locator(".name-input").fill("Ada")
  await expect(page.locator(".name-error")).toBeHidden()
  await expect(page.locator(".form-submit")).toBeDisabled() // terms still off
})

test("terms error appears only after interacting with the checkbox", async ({ page }) => {
  await expect(page.locator(".terms-error")).toBeHidden()
  await page.locator(".terms-check").check()
  await expect(page.locator(".terms-error")).toBeHidden()
  await page.locator(".terms-check").uncheck()
  await expect(page.locator(".terms-error")).toBeVisible()
})

test("valid form submits and shows success", async ({ page }) => {
  await page.locator(".name-input").fill("Ada")
  await page.locator(".terms-check").check()
  await expect(page.locator(".form-submit")).toBeEnabled()
  await expect(page.locator(".form-success")).toBeHidden()

  await page.locator(".form-submit").click()
  await expect(page.locator(".form-success")).toBeVisible()
})

test("submitting a valid form then invalidating the name hides nothing retroactively", async ({ page }) => {
  await page.locator(".name-input").fill("Ada")
  await page.locator(".terms-check").check()
  await page.locator(".form-submit").click()
  await expect(page.locator(".form-success")).toBeVisible()

  await page.locator(".name-input").fill("A")
  await expect(page.locator(".form-success")).toBeVisible() // success persists
  await expect(page.locator(".name-error")).toBeVisible()
})
```

**Verify**: 404-level RED. Record.

### Step 3: Stub page

Same shape as plans 004/005: `index-form.html` (title
`VanRs Form Example`, `./styles-form.css`, `./bundle-form.mjs`),
`entryForm.mjs` stub (`export {}`), minimal `styles-form.css`
(`.form-demo { width: min(560px, 100%); margin: 0 auto; display: grid; gap: 16px; }`).

**Verify**: `pnpm example:bundle` logs `entryForm.mjs`; spec fails on
`.form-demo` timeouts (right-reason RED). Record.

### Step 4: RED — JSDOM factory test

Create `test/res/e2e/FormDemoTest.res` (polyfill block first, then the
standard imports/makeApp/container setup). Four tests:

1. `"form mounts with submit disabled"` — mount; assert
   `getAttribute(submitBtn, "disabled")` is NOT `None`
   (i.e. attribute present) and `.form-success` hidden
   (`getAttribute(success, "hidden") != None`).
2. `"short name shows the name error"` — `setInputValue(nameInput, "A")` +
   `dispatchInputEvent` → `getAttribute(nameError, "hidden") == None`
   (visible: hidden attr absent). Then "Ada" + dispatch → hidden again.
3. `"terms error appears after unchecking"` — click terms-check twice
   (check → uncheck) → terms-error visible; click once more → hidden.
4. `"full valid flow shows success"` — set "Ada" + dispatch; click
   terms-check; assert submit NOT disabled; `DomHelpers.click(submitBtn)`
   → `.form-success` visible (hidden attr absent).
   And the negative: mount fresh, click submit directly (it IS disabled)
   → `.form-success` stays hidden.

**Verify**: `pnpm res:build` → compile error: `AppForm` not found. Record.

### Step 5: GREEN — implement `AppForm.res`

Create `examples/AppForm.res` per the Step 1 contract, following
`App.res` conventions. Key decisions already made for you:

- One `inputElement` external block + `@get external checked` for the
  checkbox.
- Checkbox handler reads checked from the event target:
  `switch target(event) { | Some(el) => { VanRs.set(terms, checked(el)); VanRs.set(termsTouched, true) } | None => () }`.
- All visibility/disable states via `derivedBoolAttr` over the four
  states — no imperative DOM writes.
- `VanRs.label(~props=[VanRs.attr("for", "...")], ...)` optional; wrapping
  labels are fine and simpler.

Replace `entryForm.mjs` with the real mount importing `./AppForm.res.mjs`.

**Verify**:
1. `pnpm res:build` → exit 0.
2. `pnpm exec retest --with-dom ./test/res/e2e/FormDemoTest.res.mjs` → 4 passed.
3. `pnpm example:bundle && pnpm exec playwright test e2e/form.spec.mjs --reporter=line`
   → 4 passed.

### Step 6: Mutation checks

1. Change the submit's `derivedBoolAttr("disabled", ...)` to
   `VanRs.boolAttr("disabled", false)` (statically enabled) → JSDOM test 4's
   negative case fails AND browser test 1 fails on `toBeDisabled()`.
   Restore.
2. Invert the name-error condition (show when VALID) → browser test 1 and
   JSDOM test 2 fail. Restore.

**Verify**: red observed for both; scoped runs green again after restore.

### Step 7: Dress the page

Extend `styles-form.css` (narrow card, error color for `.name-error` /
`.terms-error`, success color). No assertions depend on it.

**Verify**: `pnpm e2e` fully green.

## Test plan

- Browser: initial disabled state, touched-error UX for both fields,
  enabled→submit→success, success persistence.
- JSDOM: disabled attribute presence, error visibility, full valid flow,
  and the disabled-submit-blocks-success negative.
- Both pre-implementation; both mutation-checked.

## Done criteria

ALL must hold:

- [ ] Scoped retest → 4 passed
- [ ] `pnpm e2e` → all green (canary + todomvc + svg + search + form)
- [ ] `pnpm example:bundle` picks up `entryForm.mjs`, zero script edits
- [ ] No `.res.mjs` committed; `pnpm res:test` ≤ 5 known failures
- [ ] Mutation checks observed
- [ ] `plans/README.md` status row updated

## STOP conditions

Stop and report if:

- `derivedBoolAttr("disabled", ...)` sets an attribute that browsers/JSDOM
  do NOT honor for blocking clicks (test 4's negative would fail while the
  source looks right) — that is a library semantics question; report with
  the attribute value observed.
- `DomHelpers.click` on a checkbox does not toggle `checked` in JSDOM
  (tests 3/4 unstable) — report; do not switch to synthetic event hacks.
- The `checked` `@get external` fails to compile against
  `event.target` — report the compiler output and the actual DOM value.

## Maintenance notes

- "Success persists after invalidating the name" is a documented product
  choice (submitted state is one-way). If the app should reset on
  invalidation, that is a deliberate spec change — update BOTH test levels.
- If real backend submission is ever added, the submit handler is the seam;
  keep `preventDefault` first.
