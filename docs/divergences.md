# Known Divergences — vanrs FFI migration

**Date:** Thu Aug 13 2026
**Status:** 127/132 tests passing (5 known divergences)
**Build:** 1 warning (unused variable `toggle` in TodoMvcE2eTest.res line 219 — does not affect tests)

## Engine Swap Status

`src/VanRsState.res` uses `van.derive` for dep-tracking listeners:

- `state`/`get`/`set`/`raw`/`old`/`derive` — all delegate to `VanRsVan` externals (vanjs FFI). Direct swap, no divergences.
- `watch` — uses `van.derive` + side-effect callback. Re-runs the callback when accessed state deps change.
- `bindNode` — uses `van.derive` + side-effect callback that re-calls the user's `render` function on dep change, returning the initial node from `render(None)`.

The old pure-ReScript reactivity system (`core` type, `WeakMap`, `scheduleFlush`, etc.) is fully removed.

## Known Divergences (5 tests, all in `VanRsElement.res` consumer layer)

The following tests require `VanRsElement.res` to be reworked to use vanjs's `bind()` pathway (via `van.add`/`van.hydrate` wrappers) rather than the side-effect-listener pattern used by `bindNode`. The current consumer code does its own `previousNode` tracking + `replaceWith` in a closure; the binding mechanism needs to trigger that closure on dep change.

| # | Test | What it expects | Why it fails | Fix |
|---|---|---|---|---|
| 51 | derived child re-renders when dependencies change | `VanRs.derived(() => ...)` updates DOM text when a state dep changes | `bindNode` listener runs but consumer's `previousNode` ref + `replaceWith` pattern doesn't reconcile on dep change | Rework `VanRsElement.childToNode` for `Derived` to use `van.hydrate` |
| 57 | stateful child can remove itself | `Stateful` child returns `None`, DOM node is removed | Consumer's `replaceWith`/remove flow not wired to a real binding | Rework `Stateful` handler |
| 77 | watch with disconnected dom is skipped | `watch(~dom=disconnected, fn)` does nothing | `van.derive` listener's `_dom = alwaysConnectedDom` so GC doesn't drop it when user's `~dom` is disconnected | Wire `~dom` to listener's `_dom` via binding pathway, not via `van.derive` |
| 126 | hydrate keeps reactive binding alive | `VanRs.hydrate` keeps reactive binding alive on existing DOM | `bindNode` side-effect listener isn't tied to a real DOM node via vanjs's `bind()`, so GC may drop it | Use `van.hydrate` directly in `VanRsElement.hydrate` (not `bindNode`) |
| 127 | derived child can switch element shape | `Derived` child produces different node types across renders (`div` then `p`) replaces correctly | Consumer's `replaceWith` runs but `bindNode`'s listener pattern doesn't survive across element-type changes | Rework to `van.hydrate` |

## Decision Recorded

Per earlier choice of "Rework onto vanjs (Recommended)" — these should be addressed by using vanjs's `bind()`-via-`add`/`hydrate` pathway in `VanRsElement.res`, not by retaining a custom reactivity shim.

## Acceptance Criteria (Engine Swap Complete)

- `state`/`get`/`set`/`raw`/`old`/`derive` are true FFI to vanjs-core v1.6.1 ✓
- `watch`/`bindNode` use vanjs primitives (`van.derive`) for dep tracking ✓
- Phase 1 characterization contract: 82/82 passing ✓
- Phase 2 FFI tests: 37/37 passing ✓
- Phase 3+4 cleanup: custom reactivity removed, replaced by FFI delegation ✓
- Current: res:build clean, res:test 127/132 (5 known divergences documented)
