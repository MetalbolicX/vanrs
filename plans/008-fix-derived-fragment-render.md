# Plan 008: Fix bindNode so derived fragments re-render (unblocks 003/005, closes #1)

> **Executor instructions**: Follow this plan step by step. Run every
> verification command and confirm the expected result before moving to the
> next step. If anything in the "STOP conditions" section occurs, stop and
> report — do not improvise. When done, update the status row for this plan
> in `plans/README.md`.
>
> **Drift check (run first)**: `git diff --stat 591da69..HEAD -- src/VanRsState.res src/VanRsState.resi src/VanRsDom.res src/VanRsDom.resi src/VanRsElement.res test/res/ e2e/`
> If any in-scope file changed since this plan was written, compare the
> "Current state" excerpts against the live code before proceeding; on a
> mismatch, treat it as a STOP condition.

## Status

- **Priority**: P1
- **Effort**: M
- **Risk**: MED (core render path; `hydrate` and `stateful` share `bindNode`)
- **Depends on**: none (but UNBLOCKS plans 003 and 005)
- **Category**: bug
- **Planned at**: commit `591da69`, 2026-08-16
- **Issue**: https://github.com/MetalbolicX/vanrs/issues/1

## Why this matters

Every list-shaped UI in VanRs is broken in the browser. The canonical
pattern — `VanRs.derived(() => items->Array.map(item => ...)->VanRs.fragment)` —
renders once and then NEVER updates: state changes flow (a sibling derived
count text re-renders), but the fragment's children stay frozen at their
initial length and content. This blocks the TodoMVC browser suite (plan 003,
10 failing tests), the live-search example (plan 005), and is the same
family as the historically-failing JSDOM tests ("derived child re-renders
when dependencies change", "derived child can switch element shape").
Fixing `bindNode` fixes all of them at once.

## Current state

Verified at commit `591da69` (all excerpts verbatim from the live tree):

- `src/VanRsElement.res` — `childToNode` routes reactive children into
  `bindNode` and static lists into fragments:

  ```rescript
  // src/VanRsElement.res (~line 100, compiled .res.mjs:309-320)
  | Derived:
    /* bindNode reconciles the DOM: it re-renders on dep changes and */
    Some(VanRsState.bindNode(_previous => childToNode(render())))
  | Stateful:
    Some(VanRsState.bindNode(value._0))
  | Fragment:
    /* builds a DocumentFragment, appendChild's each childToNode result,
       returns some(fragment) */
  ```

- `src/VanRsState.res:53-77` — `bindNode` in full:

  ```rescript
  let bindNode = (render: option<VanRsDom.node> => option<VanRsDom.node>): VanRsDom.node => {
    let initialOpt = render(None)
    let initial = switch initialOpt {
    | Some(node) => node
    | None => VanRsDom.text("")
    }
    let previousNode: ref<VanRsDom.node> = ref(initial)
    let listener: state<unit> = VanRsVan.derive(
      VanRsVan.van,
      (): unit =>
        switch render(Some(previousNode.contents)) {
        | Some(next) =>
          if previousNode.contents->VanRsDom.isConnected && previousNode.contents !== next {
            previousNode.contents->VanRsDom.replaceWith(next)
            previousNode.contents = next
          }
        | None =>
          if previousNode.contents->VanRsDom.isConnected {
            previousNode.contents->VanRsDom.remove
          }
        },
    )
    let _ = listener->VanRsVan.val
    initial
  }
  ```

- `src/VanRsDom.res` currently has: `appendChild`, `replaceWith`,
  `remove`, `isConnected`, `nodeOfFragment`, `createDocumentFragment`
  (`fragment()`), `createTextNode` (`text()`). It does NOT have
  `parentNode`, `insertBefore`, or child-list readers — those must be added.

### Root cause (verified mechanism, corrects the issue-#1 hypothesis)

1. For a derived list, `render(None)` returns a `DocumentFragment`
   (`childToNode`'s `Fragment` case). `bindNode` stores that fragment in
   `previousNode.contents` and returns it; the caller `appendChild`s it.
2. DOM flattening: inserting a fragment moves its CHILDREN into the parent;
   the fragment itself remains detached and empty.
3. On every subsequent state change, the guard
   `previousNode.contents->VanRsDom.isConnected` is evaluated on the old
   FRAGMENT — which is never connected (its children were). The guard is
   permanently false, the replace branch never runs, the DOM never updates.

Note: issue #1 hypothesized "`DocumentFragment.replaceWith` does not
exist" — that detail is WRONG (DocumentFragment implements ChildNode).
The conclusion stands regardless: a flattened fragment is detached and
empty, so neither the `isConnected` guard nor `replaceWith` on it can ever
patch the real children. `bindNode` must track the inserted NODES, not the
returned container. Single-node renders (Text/Element) stay connected after
append, which is exactly why derived count text updates while derived
lists freeze — the e2e evidence matches this mechanism precisely.

### Evidence baseline (as of this plan's writing)

- `pnpm res:test` → 179 passed, 0 failed (this checkout has NO failing
  tests; ignore stale "5 known failures" notes in older plans).
- `pnpm e2e` → 9 passed / 10 failed. All 10 failures are
  `e2e/todomvc.spec.mjs` interaction tests on BOTH variants; the count
  text updates while `.todo-item` count/class stays stale — the signature
  of this bug.

## Commands you will need

| Purpose | Command | Expected on success |
|---------|---------|---------------------|
| Compile | `pnpm res:build` | exit 0 |
| Scoped new tests | `pnpm exec retest --with-dom ./test/res/integration/DerivedFragmentRenderTest.res.mjs` | see steps |
| Full JSDOM suite | `pnpm res:test` | all pass (179 + new) |
| Full browser suite | `pnpm e2e` | **24 passed, 0 failed** (canary 1 + todomvc 16 + svg 2 + form 4 + clock 1) |

## Scope

**In scope** (the only files you should modify or create):
- `src/VanRsState.res` — rewrite `bindNode` (and add a private node-array
  helper if cleaner)
- `src/VanRsDom.res` + `src/VanRsDom.resi` — add minimal externals:
  `parentNode` (`@get @return(nullable)`), `insertBefore`
  (`@send`), and a child-list reader (either `childNodes`+`length`+`item`
  or `firstChild`+`nextSibling` — pick one, match existing style)
- `test/res/integration/DerivedFragmentRenderTest.res` (create)
- `plans/README.md` (status row)

**Out of scope** (do NOT touch):
- `node_modules/vanjs-core` — never patch dependencies.
- `src/VanRsElement.res` — `childToNode` and the `Derived`/`Stateful`/
  `Fragment` cases are correct; the bug is downstream in `bindNode`.
- `examples/*` and `e2e/*` — they already encode the expected behavior;
  they are this plan's acceptance suite, not its workspace. (Bundle
  outputs `examples/*.mjs` regenerate via `pnpm example:bundle`; do not
  hand-edit them.)
- Executing plans 003/005's remaining steps (003's Step-4 mutation checks,
  005 entirely) — those are separate follow-ups once this lands.

## Git workflow

- Branch: `advisor/008-fix-derived-fragment-render`
- Conventional commits: `test(state): add failing derived-fragment render
  tests`, `fix(state): track fragment children in bindNode`,
  `docs: mark plan 008 done`.
- Do NOT push or open a PR unless the operator instructed it.

## Steps

### Step 1: RED — failing JSDOM tests for the exact mechanism

Create `test/res/integration/DerivedFragmentRenderTest.res` modeled on the
container pattern of `test/res/e2e/TodoMvcE2eTest.res` (inline
`Node.prototype.replaceWith` polyfill block first — copy it verbatim —
then `open Test` / `open Assertions`, `createTestWith` with
`DomHelpers.makeContainer`/`removeContainer`). Five tests:

1. `"derived fragment appends children when state grows"` — a
   `VanRs.state(array)` of 2 items rendered as
   `VanRs.derived(() => VanRs.get(items)->Array.map(i => VanRs.li(...))->VanRs.fragment)`
   inside a `ul` added to the container; `VanRs.set(items, [...old, third])`;
   assert `childElementCount` of the `ul` == 3 (this FAILS today: stays 2).
2. `"derived fragment removes children when state shrinks"` — same setup,
   set to 1 item; assert count == 1 (FAILS today: stays 2).
3. `"derived fragment re-renders child content on toggle"` — items with a
   `completed` bool driving the li class (`item.completed ? "done" : "todo"`);
   flip the bool via `set`; assert `getAttribute(li, "class") == Some("done")`
   (FAILS today: stays "todo").
4. `"derived single node still replaces"` — `VanRs.derived(() => VanRs.text(...))`
   over a string state; `set` twice; assert `textContentStr` reflects the
   latest value (PASSES today — regression guard).
5. `"derived fragment to empty removes all children"` — set items to `[]`
   where the render returns `VanRs.fragment([])`; assert count == 0
   (check current behavior; if the empty-fragment path already clears via
   a placeholder, assert the placeholder behavior instead and note it).

**Verify**: `pnpm res:build` then
`pnpm exec retest --with-dom ./test/res/integration/DerivedFragmentRenderTest.res.mjs`
→ tests 1–3 (and 5 if applicable) FAIL with stale-count/class assertion
mismatches — NOT timeouts or compile errors. That split is the
right-reason RED. Record the failure output.

### Step 2: GREEN — rewrite `bindNode` to track inserted nodes

Add to `src/VanRsDom.res` (+ mirror in `VanRsDom.resi` if the .resi exists
in the live tree — check first):

```rescript
@get @return(nullable) external parentNode: node => option<node> = "parentNode"
@send external insertBefore: (node /*parent*/, node /*new, inserted before second arg*/) => unit = "insertBefore"
```

Wait — `insertBefore(ref)` semantics: `parent.insertBefore(newNode, referenceNode)`.
Declare it on the parent: `@send external insertBefore: (node, node) => unit = "insertBefore"`
called as `parent->insertBefore(newNode, refNode)`. For reading a
fragment's children before it is flattened, add whichever child-list reader
you prefer, e.g.:

```rescript
type nodeList
@get external childNodes: node => nodeList = "childNodes"
@get external nodeListLength: nodeList => int = "length"
@send @return(nullable) external nodeList item: (nodeList, int) => option<node> = "item"
```

Then rewrite `bindNode` in `src/VanRsState.res` to this algorithm:

1. Normalize the render result into `array<VanRsDom.node>`:
   `Fragment` → snapshot its children via the child-list reader
   IMMEDIATELY (before any insertion can flatten it); any other node →
   `[node]`; `None` → `[]`.
2. Keep the public signature `(option<node> => option<node>) => node`
   unchanged — still return the original `initial` node (callers
   `appendChild` it, fragments flatten as before). But track
   `previousNodes: ref(array<VanRsDom.node>)` = the normalized array.
3. If the initial array is EMPTY, insert and track an empty text node
   `VanRsDom.text("")` as the anchor (preserves a position for
   empty→non-empty transitions; mirrors the existing `None => text("")`
   fallback).
4. On each reactive update:
   - normalize `next` the same way (fragment → children snapshot);
   - if `previousNodes.contents` is empty → nothing was ever mounted; skip;
   - let `anchor = previousNodes.contents[0]`; if `anchor->isConnected`:
     for each new node (in order): `anchor->parentNode` (Some) →
     `parent->insertBefore(newNode, anchor)`; then `->remove` every old
     node; set `previousNodes.contents = newNodes`;
   - `None`/empty next → remove all old nodes, set `[]` (keep the empty
     semantics of today's `None` branch).
5. Keep the `isConnected` check on the anchor — it correctly skips the
   synchronous pre-mount evaluation; it was only wrong when applied to a
   detached fragment.

Preserve the existing doc-comment style in the file (the file explains
WHY: pre-mount evaluation, derive semantics). Update the comments to
describe node-array tracking and fragment flattening — the "why" of this
fix belongs in the code.

**Verify**:
1. `pnpm res:build` → exit 0.
2. Scoped run from Step 1 → 5/5 passed.
3. `pnpm res:test` → ALL pass (179 + 5 new = 184; if the count differs,
   reconcile before proceeding — nothing may regress).

### Step 3: Mutation check — prove the tests bite

Revert ONLY the `isConnected`-guard-to-anchor change conceptually: simplest
mutation is to restore tracking of the fragment itself (i.e. make
normalization return `[fragment]` instead of its children). Scoped run →
tests 1–3 fail again exactly as in Step 1. Restore the fix → 5/5 green.

**Verify**: one red run observed, then green. Record both.

### Step 4: Full browser acceptance — this fix unblocks plan 003's suite

```bash
pnpm e2e
```

**Expected: 24 passed, 0 failed** — including all 16 todomvc interaction
tests that were failing (add/toggle/remove/filters/clear on both
variants). If a todomvc test still fails, read
`test-results/*/error-context.md`; anything still showing a stale list is
a residual instance of this bug (STOP); anything else is new (STOP).

### Step 5: Update the index

- `plans/README.md`: mark 008 DONE; change 003 and 005 rows from BLOCKED
  to TODO (unblocked by 008).

## Test plan

- New `test/res/integration/DerivedFragmentRenderTest.res`: 5 tests
  (grow, shrink, content/class re-render, single-node regression guard,
  empty transition).
- Existing suites are the acceptance net: `pnpm res:test` (184 green) and
  `pnpm e2e` (24 green).
- RED observed before the fix (Step 1), mutation RED after (Step 3).

## Done criteria

ALL must hold:

- [ ] `pnpm exec retest --with-dom ./test/res/integration/DerivedFragmentRenderTest.res.mjs` → 5 passed
- [ ] `pnpm res:test` → 0 failed, count = previous total + 5
- [ ] `pnpm e2e` → 24 passed, 0 failed
- [ ] `git status` shows changes only in the in-scope list
- [ ] Step 1 RED and Step 3 mutation RED were both observed and recorded
- [ ] `plans/README.md` rows updated (008 DONE; 003/005 unblocked)

## STOP conditions

Stop and report (do not improvise) if:

- Step 1's failures are timeouts/compile errors instead of stale-value
  assertion mismatches — the mechanism premise is then wrong.
- The child-list reader externals fight the ReScript type system (nodeList
  opaque type issues) after one reasonable attempt — report the compiler
  output; do not fall back to `%raw` in `src/` (library code stays typed).
- `pnpm res:test` regresses ANY previously-passing test (especially the
  hydrate tests — `VanRsElement.res:206-213` shares `bindNode`; if hydrate
  breaks, the anchor logic is wrong for single-node replacement).
- `pnpm e2e` still shows stale-list failures after the fix (residual
  unpatched path — e.g. the JSX runtime's `derived` wrapper at
  `src/VanRsJsxRuntime.mjs:197` may need the same treatment; report rather
  than expanding scope).
- The SVG/Form/Clock suites regress (`derivedIntAttr`, `derivedBoolAttr`,
  `stateInt` paths must be untouched by this change).

## Maintenance notes

- After this lands, execute plan 003's remaining Step-4 mutation checks and
  plan 005 in full — both should go green against the fixed runtime; the
  bundle script regenerates all `examples/*.mjs` via `pnpm example:bundle`.
- Issue #1's "Likely cause" paragraph contains the superseded
  `DocumentFragment.replaceWith` hypothesis — the mechanism in this plan's
  "Root cause" section is the verified one; update the issue body when
  closing it.
- If keyed-list diffing (per-item reconciliation instead of
  replace-the-whole-fragment) is ever wanted, build it INSIDE this
  node-array seam — the tracking structure is the natural extension point.
