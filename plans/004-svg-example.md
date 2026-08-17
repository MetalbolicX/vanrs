# Plan 004: Add the SVG example (namespace rendering + reactive attributes)

> **Executor instructions**: Follow this plan step by step. Run every
> verification command and confirm the expected result before moving to the
> next step. If anything in the "STOP conditions" section occurs, stop and
> report — do not improvise. When done, update the status row for this plan
> in `plans/README.md`.
>
> **Drift check (run first)**: `git diff --stat 591da69..HEAD -- examples/ e2e/svg.spec.mjs test/res/e2e/`
> If any in-scope file changed since this plan was written, compare the
> "Current state" excerpts against the live code before proceeding; on a
> mismatch, treat it as a STOP condition.

## Status

- **Priority**: P2
- **Effort**: M
- **Risk**: MED
- **Depends on**: plans/002-playwright-e2e-scaffold.md
- **Category**: tests / dx (new example)
- **Planned at**: commit `591da69`, 2026-08-15

## Why this matters

Nothing in the repo exercises SVG rendering in a real browser. The JSDOM
suite can assert DOM structure, but namespace correctness
(`http://www.w3.org/2000/svg`) and reactive attribute updates through the
public API are only meaningfully proven in a browser render path. This
example is the showcase for `VanRs.makeNs` + `derivedIntAttr`, and its specs
are the regression net for both.

Strict TDD applies at TWO levels: the Playwright spec is written first and
must fail against a stub page for the right reason (missing `.svg-demo`, not
a 404), and the JSDOM factory test is written before `AppSvg.res` exists
(RED = compile error: module not found).

## Current state

Verified at commit `591da69`:

- One-app-per-page pattern: `examples/App.res` exports
  `let makeApp = (container: VanRs.element): VanRs.element => VanRs.add(container, [app()])`
  and a thin `examples/entry.mjs` mounts it:

  ```js
  import { makeApp } from "./App.res.mjs"
  const c = document.getElementById("app")
  if (c) makeApp(c)
  ```

- `rescript.json` includes `examples` as a dev source dir — new
  `examples/AppSvg.res` compiles automatically, in-source, suffix
  `.res.mjs` (git-ignored; never commit `.res.mjs` files).
- Plan 002's `scripts/bundle-examples.mjs` auto-discovers
  `examples/entry<Name>.mjs` → `examples/bundle-<name>.mjs` (kebab-case).
  So `entrySvg.mjs` → `bundle-svg.mjs` with ZERO script edits.
- Relevant public API (verbatim from `src/VanRs.resi`):

  ```rescript
  let makeNs: (~namespaceUri: string, ~props: array<prop>=?, string, array<child>) => child
  let circle: (~props: array<prop>=?, array<child>) => child
  let path: (~props: array<prop>=?, array<child>) => child
  let state: 'a => state<'a>
  let get: state<'a> => 'a
  let set: (state<'a>, 'a) => unit
  let derive: (unit => 'a) => state<'a>
  let derivedIntAttr: (string, unit => int) => prop
  let attr: (string, string) => prop
  let div: (~props: array<prop>=?, array<child>) => child
  let button: (~props: array<prop>=?, array<child>) => child
  let span: (~props: array<prop>=?, array<child>) => child
  let h2: (~props: array<prop>=?, array<child>) => child
  let stateInt: state<int> => child
  let on: (string, event => unit) => prop
  let add: (element, array<child>) => element
  ```

  NOTE: `circle` and `path` are documented SVG tag helpers. Whether they
  create elements in the SVG namespace is exactly what the tests assert —
  do not assume; verify (Step 7).

- Event/property externals pattern from `examples/App.res` (copy this style):

  ```rescript
  @send external preventDefault: VanRs.event => unit = "preventDefault"
  ```

- JSDOM test pattern: `test/res/e2e/TodoMvcE2eTest.res` begins with an
  inlined `Node.prototype.replaceWith` polyfill inside
  `ignore(%raw(...))` (JSDOM lacks it; vanjs-core needs it for reactive
  text). Copy that block verbatim (see Step 5).
- `test/res/utils/DomHelpers.resi` exposes: `querySelector`,
  `getAttribute`, `namespaceUri` (returns `option<string>`), `click`,
  `childElementCount`, `textContentStr`, `makeContainer`, `removeContainer`.
  The res:test glob already includes `./test/res/e2e/*.res.mjs`.
- `examples/styles.css` provides shared base styles (`.card`, `.app-shell`).
  New pages ALSO link a per-page stylesheet to avoid editing the shared
  file (parallel-plan safety).

## Commands you will need

| Purpose | Command | Expected on success |
|---------|---------|---------------------|
| Compile | `pnpm res:build` | exit 0 |
| Scoped JSDOM test | `pnpm exec retest --with-dom ./test/res/e2e/SvgDemoTest.res.mjs` | see steps |
| Bundle | `pnpm example:bundle` | `entrySvg.mjs` line appears; exit 0 |
| Browser spec | `pnpm exec playwright test e2e/svg.spec.mjs --reporter=line` | see steps |
| Full gate | `pnpm e2e` and `pnpm res:test` | e2e green; res:test ≤ 5 known failures |

## Scope

**In scope** (create only these files; no shared-file edits):
- `e2e/svg.spec.mjs`
- `examples/AppSvg.res`
- `test/res/e2e/SvgDemoTest.res`
- `examples/entrySvg.mjs`
- `examples/index-svg.html`
- `examples/styles-svg.css`

**Out of scope**:
- `examples/styles.css`, `package.json`, `scripts/bundle-examples.mjs`,
  `e2e/fixtures.mjs`, `playwright.config.mjs` — owned by plans 002/003.
- `src/` — if `VanRs.circle` turns out to create HTML-namespace elements,
  that is a library bug: STOP and report, do not fix the library here.
- `test/res/utils/DomHelpers.*` — use as-is.

## Git workflow

- Branch: `advisor/004-svg-example`
- Commits: `test(e2e): add failing svg spec`, `test(res): add failing svg
  factory test`, `feat(examples): add svg example app`, `style(examples):
  dress the svg example page`.

## Steps

### Step 1: Behavior contract

The app to build (`AppSvg.makeApp`), exactly:

- Root `div.svg-demo` (class on the root div, like `.app-shell` in App.res).
- An `<svg>` created EXPLICITLY with
  `VanRs.makeNs(~namespaceUri="http://www.w3.org/2000/svg", ...)` — this is
  the load-bearing use of the namespace API. Props: `viewBox="0 0 240 120"`,
  `class="demo-svg"`.
- Inside the svg (children passed to makeNs):
  - one `<circle>`: `cx=60`, `cy=60`, `fill="coral"`, and REACTIVE
    `r` via `VanRs.derivedIntAttr("r", () => VanRs.get(radius))`, initial
    radius state `20`.
  - one `<rect>`: created via `VanRs.makeNs(..., "rect", ...)` with
    `x=120`, `y=30`, `width=80`, `height=60`, `fill="teal"` (static).
  - one `<path>`: via the `VanRs.path` helper,
    `d="M10 110 L 230 110"`, `stroke="dimgray"` (static).
- Below the svg, controls: `button.grow` "+ Radius",
  `button.shrink` "− Radius" (minus sign U+2212), and
  `span.radius-value` containing `VanRs.stateInt(radius)`.
- Grow adds 4 to radius; shrink subtracts 4 but never below 4
  (`let next = max(4, VanRs.get(radius) - 4)`).

### Step 2: RED — write the browser spec

Create `e2e/svg.spec.mjs`:

```js
import { test, expect } from "./fixtures.mjs"

const SVG_NS = "http://www.w3.org/2000/svg"

test.beforeEach(async ({ page }) => {
  await page.goto("/index-svg.html")
})

test("renders svg elements in the SVG namespace", async ({ page }) => {
  const svg = page.locator(".svg-demo svg.demo-svg")
  await expect(svg).toBeVisible()
  for (const sel of ["circle", "rect", "path"]) {
    await expect(svg.locator(sel)).toHaveCount(1)
  }
  const uris = await page.evaluate(() => {
    const els = document.querySelectorAll(
      ".svg-demo svg, .svg-demo svg *"
    )
    return [...els].map(el => el.namespaceURI)
  })
  expect(uris).toHaveLength(4)
  expect(new Set(uris)).toEqual(new Set([SVG_NS]))
})

test("radius updates reactively from both controls", async ({ page }) => {
  const circle = page.locator(".svg-demo circle")
  await expect(circle).toHaveAttribute("r", "20")
  await expect(page.locator(".radius-value")).toHaveText("20")

  await page.locator("button.grow").click()
  await expect(circle).toHaveAttribute("r", "24")
  await expect(page.locator(".radius-value")).toHaveText("24")

  await page.locator("button.shrink").click()
  await page.locator("button.shrink").click()
  await page.locator("button.shrink").click()
  await page.locator("button.shrink").click()
  await page.locator("button.shrink").click()
  await expect(circle).toHaveAttribute("r", "4")
  await expect(page.locator(".radius-value")).toHaveText("4")
})
```

**Verify**: `pnpm exec playwright test e2e/svg.spec.mjs` → fails with
navigation/404 errors (page does not exist yet). This is the expected
existence-level RED — record it.

### Step 3: Stub page — turn 404-RED into right-reason RED

Create `examples/index-svg.html`:

```html
<!doctype html>
<html lang="en">
  <head>
    <meta charset="utf-8" />
    <meta name="viewport" content="width=device-width, initial-scale=1" />
    <title>VanRs SVG Example</title>
    <link rel="stylesheet" href="./styles.css" />
    <link rel="stylesheet" href="./styles-svg.css" />
  </head>
  <body>
    <div id="app"></div>
    <script type="module" src="./bundle-svg.mjs"></script>
  </body>
</html>
```

Create `examples/entrySvg.mjs`:

```js
// Stub — replaced when AppSvg.makeApp exists (plan step 6).
export {}
```

Create `examples/styles-svg.css` (minimal for now):

```css
.svg-demo {
  width: min(860px, 100%);
  margin: 0 auto;
  display: grid;
  gap: 16px;
}
```

**Verify**: `pnpm example:bundle` shows `[bundle] entrySvg.mjs ->
examples/bundle-svg.mjs`, exit 0. Then
`pnpm exec playwright test e2e/svg.spec.mjs` → BOTH tests now fail with
locator timeouts on `.svg-demo` (right-reason RED: the app is absent, not
the page). Record it.

### Step 4: RED — write the JSDOM factory test

Create `test/res/e2e/SvgDemoTest.res`. Structure it after
`TodoMvcE2eTest.res` (same imports, same container setup, same polyfill):

```rescript
// (1) Inlined Node.prototype.replaceWith polyfill — copy the exact
// ignore(%raw(`...`)) block from the top of test/res/e2e/TodoMvcE2eTest.res.
// (2) open Test / open Assertions
// (3) let makeApp = AppSvg.makeApp   (compile error: AppSvg does not exist)
// (4) let withContainer = createTestWith(~setup=DomHelpers.makeContainer,
//        ~teardown=DomHelpers.removeContainer)
```

Write two tests (use `test("...", container => { ... })` shape as in
TodoMvcE2eTest.res):

1. `"svg demo mounts in the svg namespace"` — mount, then:
   - `let root = DomHelpers.querySelector(container, ".svg-demo")` is
     `Some(_)`.
   - `DomHelpers.querySelector(container, "svg.demo-svg")` is `Some(svg)`,
     and `DomHelpers.namespaceUri(svgValue)` equals
     `Some("http://www.w3.org/2000/svg")`.
   - circle/rect/path each found via `querySelector(container, ".svg-demo circle")` etc.
     and each has the SVG namespace URI.
2. `"radius reacts to grow and shrink"` — mount; find
   `button.grow` / `button.shrink` via querySelector on classes
   (DomHelpers.querySelector matches CSS selectors; add class to button
   finders like `".svg-demo .grow"`); assert
   `getAttribute(circleEl, "r") == Some("20")`; `DomHelpers.click(growBtn)`;
   assert `r == Some("24")`; click shrink 5 times; assert `r == Some("4")`.

**Verify**: `pnpm res:build` → compile error mentioning `AppSvg` (module
not found). That is the RED for the typed level. Record the error text.

### Step 5: GREEN (partial) — implement `AppSvg.res`

Create `examples/AppSvg.res` following `examples/App.res` conventions.
Skeletal target (fill in the full contract from Step 1; keep names exact —
selectors depend on them):

```rescript
let svgNs = "http://www.w3.org/2000/svg"

let app = (): VanRs.child => {
  let radius = VanRs.state(20)
  let grow = _event => VanRs.set(radius, VanRs.get(radius) + 4)
  let shrink = _event =>
    VanRs.set(radius, max(4, VanRs.get(radius) - 4))

  VanRs.div(
    ~props=[VanRs.attr("class", "svg-demo")],
    [
      VanRs.h2([VanRs.text("SVG + reactive attributes")]),
      VanRs.makeNs(
        ~namespaceUri=svgNs,
        ~props=[VanRs.attr("viewBox", "0 0 240 120"), VanRs.attr("class", "demo-svg")],
        "svg",
        [
          VanRs.circle(
            ~props=[
              VanRs.attr("cx", "60"),
              VanRs.attr("cy", "60"),
              VanRs.attr("fill", "coral"),
              VanRs.derivedIntAttr("r", () => VanRs.get(radius)),
            ],
            [],
          ),
          VanRs.makeNs(
            ~namespaceUri=svgNs,
            ~props=[
              VanRs.attr("x", "120"), VanRs.attr("y", "30"),
              VanRs.attr("width", "80"), VanRs.attr("height", "60"),
              VanRs.attr("fill", "teal"),
            ],
            "rect",
            [],
          ),
          VanRs.path(
            ~props=[VanRs.attr("d", "M10 110 L 230 110"), VanRs.attr("stroke", "dimgray")],
            [],
          ),
        ],
      ),
      VanRs.div(
        ~props=[VanRs.attr("class", "svg-controls")],
        [
          VanRs.button(~props=[VanRs.attr("class", "grow"), VanRs.on("click", grow)], [VanRs.text("+ Radius")]),
          VanRs.button(~props=[VanRs.attr("class", "shrink"), VanRs.on("click", shrink)], [VanRs.text("− Radius")]),
          VanRs.span(~props=[VanRs.attr("class", "radius-value")], [VanRs.stateInt(radius)]),
        ],
      ),
    ],
  )
}

let makeApp = (container: VanRs.element): VanRs.element =>
  VanRs.add(container, [app()])
```

Then replace `examples/entrySvg.mjs` content with the real mount (same 3
lines as `entry.mjs`, importing `./AppSvg.res.mjs`).

**Verify**:
1. `pnpm res:build` → exit 0.
2. `pnpm exec retest --with-dom ./test/res/e2e/SvgDemoTest.res.mjs` → 2 passed.
   If the namespace assertion fails (e.g. `VanRs.path` produced an
   HTML-namespace element), see STOP conditions.
3. `pnpm example:bundle && pnpm exec playwright test e2e/svg.spec.mjs --reporter=line`
   → 2 passed.

### Step 6: Mutation check — prove both levels can fail

1. In `AppSvg.res`, change `derivedIntAttr("r", ...)` to
   `VanRs.attr("r", "20")` (static). Run the scoped retest AND the
   playwright spec → both fail on the reactive assertions. Restore.
2. Change `~namespaceUri=svgNs` on the root makeNs to
   `~namespaceUri="http://www.w3.org/1999/xhtml"` → both levels fail on
   namespace assertions. Restore.

**Verify**: 4 red runs observed, then
`pnpm e2e` and the scoped retest are green again.

### Step 7: Dress the page

Extend `examples/styles-svg.css` (keep it small — `.demo-svg` full width,
`.svg-controls` as a flex row with gap, center text). Visual only; no
assertions depend on CSS.

**Verify**: `pnpm e2e` still green; optional screenshot via
`playwright-cli open http://localhost:8321/index-svg.html` +
`playwright-cli screenshot --filename=/tmp/svg-demo.png` for the PR
description.

## Test plan

- Browser (`e2e/svg.spec.mjs`): namespace correctness of all 4 svg-tree
  elements; reactive `r` + label sync across both controls; clamp at 4.
- JSDOM (`SvgDemoTest.res`): same two behaviors in-process (fast feedback,
  runs in `res:test`).
- Both written before the implementation (Step 4 precedes Step 5), and both
  sabotaged once (Step 6).

## Done criteria

ALL must hold:

- [ ] `pnpm exec retest --with-dom ./test/res/e2e/SvgDemoTest.res.mjs` → 2 passed
- [ ] `pnpm e2e` → all green (canary + todomvc + svg)
- [ ] `pnpm example:bundle` picks up `entrySvg.mjs` with no script edits
- [ ] No `.res.mjs` file under examples/ or test/ is committed (gitignored)
- [ ] `pnpm res:test` ≤ 5 known failures
- [ ] Both mutation checks observed
- [ ] `plans/README.md` status row updated

## STOP conditions

Stop and report if:

- `VanRs.circle` or `VanRs.path` render with namespaceURI
  `http://www.w3.org/1999/xhtml` (HTML) — library bug in the tag helpers;
  do NOT patch `src/` in this plan.
- `derivedIntAttr` does not update the attribute in the browser even though
  the JSDOM test passes — report with the trace; likely a vanjs-core FFI
  issue beyond this plan's scope.
- `pnpm res:build` fails with errors inside `src/` after adding
  `AppSvg.res` (should be impossible — examples is a dev source dir).
- The shrink clamp formula causes the label and attribute to disagree in
  either test level.

## Maintenance notes

- This is the first example with per-page CSS (`styles-svg.css`). Plans
  005–007 follow the same pattern; do not merge their styles back into
  `styles.css`.
- If `tagsNs` (the namespaced tag DSL) gets examples later, this page is
  the natural place to showcase it — keep the app small.
