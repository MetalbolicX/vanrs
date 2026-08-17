# Plan 005: Add the live-search example (derived state over input)

> **Executor instructions**: Follow this plan step by step. Run every
> verification command and confirm the expected result before moving to the
> next step. If anything in the "STOP conditions" section occurs, stop and
> report — do not improvise. When done, update the status row for this plan
> in `plans/README.md`.
>
> **Drift check (run first)**: `git diff --stat 591da69..HEAD -- examples/ e2e/search.spec.mjs test/res/e2e/`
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

The TodoMVC examples exercise `derive` only through filter buttons. A
search-as-you-type list is the canonical derived-state-over-input demo: one
`state<string>` input, one `derive` that recomputes the visible list, plus
derived text/count and an empty state. It gives the library a showcase page
and gives CI a regression net for derived recomputation driven by `input`
events in a real browser.

Strict TDD at two levels, exactly like plan 004: Playwright spec first
(404-RED, then stub-page right-reason RED), JSDOM factory test before the
module exists (compile-error RED), then GREEN, then mutation checks.

## Current state

Verified at commit `591da69`:

- One-app-per-page pattern (see plan 004 "Current state" — identical
  mechanics): `App.res` exports `makeApp(container)`; thin `entry*.mjs`
  mounts it; `scripts/bundle-examples.mjs` (plan 002) auto-bundles
  `entrySearch.mjs` → `bundle-search.mjs`; per-page CSS avoids shared-file
  edits; `examples` is a dev source dir in `rescript.json`.
- Input event pattern from `examples/App.res` — copy these externals:

  ```rescript
  type inputElement
  @get external target: VanRs.event => option<inputElement> = "target"
  @get external value: inputElement => string = "value"
  @send external toLowerCase: string => string = "toLowerCase"

  let readInputValue = (event: VanRs.event): string =>
    switch target(event) {
    | Some(input) => value(input)
    | None => ""
    }
  ```

  (`trim` and `preventDefault` exist in App.res with the same
  `@send external` shape if needed.)
- Derived-list pattern from `App.res` (the visibleTodos derive):
  `VanRs.derive(() => ...)` returning an array, rendered with
  `items->Array.map(...)->VanRs.fragment` inside `VanRs.derived(() => ...)`.
- Empty/hidden pattern: `VanRs.derivedBoolAttr("hidden", () => ...)`.
- JSDOM helpers that exist: `DomHelpers.setInputValue`,
  `DomHelpers.dispatchInputEvent`, `DomHelpers.querySelector`,
  `DomHelpers.textContentStr`, `DomHelpers.childElementCount`,
  `DomHelpers.click`. The `replaceWith` polyfill block must be inlined at
  the top of the new test file (copy from
  `test/res/e2e/TodoMvcE2eTest.res` — reactive text updates need it).
- Playwright fixtures from plan 002: `import { test, expect } from "./fixtures.mjs"`.

## Commands you will need

| Purpose | Command | Expected on success |
|---------|---------|---------------------|
| Compile | `pnpm res:build` | exit 0 |
| Scoped JSDOM test | `pnpm exec retest --with-dom ./test/res/e2e/SearchDemoTest.res.mjs` | see steps |
| Bundle | `pnpm example:bundle` | `entrySearch.mjs` line; exit 0 |
| Browser spec | `pnpm exec playwright test e2e/search.spec.mjs --reporter=line` | see steps |
| Full gate | `pnpm e2e` + `pnpm res:test` | green / ≤ 5 known failures |

## Scope

**In scope** (create only):
- `e2e/search.spec.mjs`
- `examples/AppSearch.res`
- `test/res/e2e/SearchDemoTest.res`
- `examples/entrySearch.mjs`
- `examples/index-search.html`
- `examples/styles-search.css`

**Out of scope**:
- All shared files: `styles.css`, `package.json`, bundle script, fixtures,
  config — owned by plans 002/003.
- `src/` and `test/res/utils/` — untouched.

## Git workflow

- Branch: `advisor/005-search-example`
- Commits: `test(e2e): add failing search spec`, `test(res): add failing
  search factory test`, `feat(examples): add live-search example`,
  `style(examples): dress the search page`.

## Steps

### Step 1: Behavior contract

`AppSearch.makeApp` renders, inside root `div.search-demo`:

- `h2` "Search languages".
- `input.search-input` (type text, placeholder "Type to filter…", autofocus
  not required).
- `span.result-count` showing derived text
`Int.toString(visible) ++ " of 8 shown"` where visible = filtered length.
- `ul.search-list` of `li.search-item` items, one per match, in original
  order.
- `p.empty-state` with text `No matches` — rendered only when the filtered
  list is empty (use `VanRs.derivedBoolAttr("hidden", ...)` on it, NOT
  conditional nullChild, so the spec can assert visibility toggling).

The fixed dataset (exact order, exact spelling — counts in the tests depend
on it):

```rescript
let languages = [
  "ReScript", "JavaScript", "TypeScript", "ReasonML",
  "OCaml", "Rust", "Scheme", "Swift",
]
```

Matching rule: case-insensitive substring —
`item.toLowerCase()->Js.String2.includes(query.toLowerCase())` — NOTE: if
`Js.String2.includes` does not compile as written, use
`@send external includes: (string, string) => bool = "includes"`
(`haystack->includes(needle)`). Prefer the `@send external` form; it is the
codebase's established style for JS string methods.

Deterministic expectations (verify by hand before coding):
- `""` → 8 items, "8 of 8 shown"
- `"s"` → every language containing "s" case-insensitively → ReScript,
  JavaScript, TypeScript, ReasonML, Rust, Scheme, Swift = **7** ("7 of 8
  shown")
- `"Res"` → ReScript only = **1** ("reasonml" does not contain "res")
- `"zzz"` → 0 items, `.empty-state` visible, "0 of 8 shown"

### Step 2: RED — browser spec

Create `e2e/search.spec.mjs`:

```js
import { test, expect } from "./fixtures.mjs"

test.beforeEach(async ({ page }) => {
  await page.goto("/index-search.html")
})

test("shows the full list initially", async ({ page }) => {
  await expect(page.locator(".search-demo")).toBeVisible()
  await expect(page.locator(".search-item")).toHaveCount(8)
  await expect(page.locator(".result-count")).toHaveText("8 of 8 shown")
  await expect(page.locator(".empty-state")).toBeHidden()
})

test("narrows as you type and matches case-insensitively", async ({ page }) => {
  const input = page.locator(".search-input")
  await input.fill("s")
  await expect(page.locator(".search-item")).toHaveCount(7)
  await expect(page.locator(".result-count")).toHaveText("7 of 8 shown")

  await input.fill("Res")
  await expect(page.locator(".search-item")).toHaveCount(1)
  await expect(page.locator(".search-item").first()).toHaveText("ReScript")

  await input.fill("res")
  await expect(page.locator(".search-item")).toHaveCount(1)
})

test("empty state appears and clears", async ({ page }) => {
  await page.locator(".search-input").fill("zzz")
  await expect(page.locator(".search-item")).toHaveCount(0)
  await expect(page.locator(".empty-state")).toBeVisible()
  await expect(page.locator(".result-count")).toHaveText("0 of 8 shown")

  await page.locator(".search-input").fill("")
  await expect(page.locator(".search-item")).toHaveCount(8)
  await expect(page.locator(".empty-state")).toBeHidden()
})
```

**Verify**: run it → 404-level RED (page missing). Record.

### Step 3: Stub page (same shape as plan 004 Step 3)

- `examples/index-search.html` — copy of `index-svg.html` from plan 004 with
  title `VanRs Search Example`, second stylesheet `./styles-search.css`,
  script `./bundle-search.mjs`.
- `examples/entrySearch.mjs` — `export {}` stub comment, replaced in Step 5.
- `examples/styles-search.css` — minimal `.search-demo { width: min(860px, 100%); margin: 0 auto; display: grid; gap: 16px; }`.

**Verify**: `pnpm example:bundle` logs the `entrySearch.mjs` line; the spec
now fails on `.search-demo` locator timeouts (right-reason RED). Record.

### Step 4: RED — JSDOM factory test

Create `test/res/e2e/SearchDemoTest.res` (structure after
`TodoMvcE2eTest.res`: inlined `replaceWith` polyfill block first, then
`open Test` / `open Assertions`, `let makeApp = AppSearch.makeApp`,
`createTestWith` container setup). Three tests:

1. `"search demo mounts with all languages"` — mount; assert
   `childElementCount` of `ul.search-list` == 8;
   `textContentStr` of `.result-count` == "8 of 8 shown".
2. `"typing filters the list"` — mount; `DomHelpers.querySelector(container, ".search-input")`;
   `DomHelpers.setInputValue(input, "s")`; `DomHelpers.dispatchInputEvent(input)`;
   assert list count 7 and count text "7 of 8 shown". Then set "Res" +
   dispatch → count 1.
3. `"empty state toggles"` — set "zzz" + dispatch → list count 0; the
   `.empty-state` element has `getAttribute("hidden") != Some("")` —
   NOTE: `derivedBoolAttr("hidden", false)` semantics are asserted
   behaviorally instead: assert list count 0 AND count text "0 of 8 shown"
   (attribute-presence details vary; do not over-assert).

**Verify**: `pnpm res:build` → compile error: `AppSearch` not found. Record.

### Step 5: GREEN — implement `AppSearch.res`

Create `examples/AppSearch.res`. Target shape (fill from the contract; keep
all selectors exact):

```rescript
let languages = [ /* the 8 exact strings from Step 1 */ ]

let app = (): VanRs.child => {
  let query = VanRs.state("")
  // matches: unit => array<string>  — derive over query + languages
  // countText: derived child "N of 8 shown"
  ...
  VanRs.div(
    ~props=[VanRs.attr("class", "search-demo")],
    [
      VanRs.h2([VanRs.text("Search languages")]),
      VanRs.input(~props=[VanRs.attr("class", "search-input"),
        VanRs.attr("type", "text"),
        VanRs.attr("placeholder", "Type to filter…"),
        VanRs.on("input", event => VanRs.set(query, readInputValue(event)))]),
      VanRs.span(~props=[VanRs.attr("class", "result-count")], [ /* derived text */ ]),
      VanRs.ul(~props=[VanRs.attr("class", "search-list")], [ /* derived fragment of li.search-item */ ]),
      VanRs.p(~props=[VanRs.attr("class", "empty-state"), VanRs.derivedBoolAttr("hidden", () => /* not empty */)], [VanRs.text("No matches")]),
    ],
  )
}

let makeApp = (container: VanRs.element): VanRs.element =>
  VanRs.add(container, [app()])
```

For derived text children use the TodoMVC pattern:
`VanRs.derived(() => VanRs.text(Int.toString(n) ++ " of 8 shown"))` and for
the list `VanRs.derived(() => matches()->Array.map(lang => VanRs.li(~props=[VanRs.attr("class","search-item")], [VanRs.text(lang)]))->VanRs.fragment)`.

Replace `entrySearch.mjs` with the real 3-line mount importing
`./AppSearch.res.mjs`.

**Verify**:
1. `pnpm res:build` → exit 0.
2. `pnpm exec retest --with-dom ./test/res/e2e/SearchDemoTest.res.mjs` → 3 passed.
3. `pnpm example:bundle && pnpm exec playwright test e2e/search.spec.mjs --reporter=line`
   → 3 passed.

### Step 6: Mutation checks

1. In `AppSearch.res`, drop `->toLowerCase` from BOTH sides of the match
   (case-sensitive now) → the `"res"` assertion in the browser spec and the
   equivalent JSDOM path fail. Restore.
2. Change the empty-state `derivedBoolAttr` condition to
   `() => true` (always hidden) → browser test 3 fails on
   `toBeVisible()`. Restore.

**Verify**: red observed for both, then scoped retest + spec green.

### Step 7: Dress the page

Extend `styles-search.css` (list styling, input width, `.empty-state`
muted color). No assertions depend on it.

**Verify**: `pnpm e2e` fully green.

## Test plan

- Browser: initial list, case-insensitive narrowing, single-match, empty
  state toggle, restore on clear.
- JSDOM: the same behaviors in-process (mount + setInputValue +
  dispatchInputEvent + count/text assertions).
- Both pre-implementation; both mutation-checked.

## Done criteria

ALL must hold:

- [ ] Scoped retest → 3 passed
- [ ] `pnpm e2e` → all green (canary + todomvc + svg + search)
- [ ] `pnpm example:bundle` picks up `entrySearch.mjs` with no script edits
- [ ] No `.res.mjs` committed
- [ ] `pnpm res:test` ≤ 5 known failures
- [ ] Mutation checks observed
- [ ] `plans/README.md` status row updated

## STOP conditions

Stop and report if:

- `DomHelpers.dispatchInputEvent` does not trigger the derived recomputation
  in JSDOM while the browser spec passes — event-shape mismatch; report,
  do not hack around it in the app.
- The `"s"` → 7 expectation does not match your hand-check of the dataset —
  STOP: the contract in Step 1 is load-bearing; do not silently change the
  dataset or the expectation.
- `Js.String2` / `@send external includes` both fail to compile — report
  the compiler output.

## Maintenance notes

- The dataset is intentionally tiny and exact; if you add languages, the
  spec counts ("s"→7, "Res"→1) must be recomputed — they are derived from
  the current 8, not computed dynamically in the spec (deliberate:
  specs must not re-implement the app's logic).
