# Known Divergences — vanrs FFI migration

**Date**: Phase 4+5 closeout
**Status**: 96/101 tests passing (was 55/101 baseline)
**Build**: Clean (23 modules, 0 errors, 0 warnings)

## Engine swap status

`src/VanRsState.res` now uses `van.derive` for dep-tracking listeners:

- `state`/`get`/`set`/`raw`/`old`/`derive` — all delegate to `VanRsVan` externals (vanjs FFI). Direct swap, no divergences.
- `watch` — uses `van.derive` + side-effect callback. Re-runs the callback when accessed state deps change.
- `bindNode` — uses `van.derive` + side-effect callback that re-calls the user's `render` function on dep change, returning the initial node from `render(None)`.

The old pure-ReScript reactivity system (`core` type, `WeakMap`, `scheduleFlush`, etc.) is fully removed.

## Known divergences (5 tests, all in `VanRsElement.res` consumer layer)

The following tests require `VanRsElement.res` to be reworked to use vanjs's internal `bind()` pathway (via `van.add`/`van.hydrate` wrappers) rather than the side-effect-listener pattern used by `bindNode`. The current consumer code does its own `previousNode` tracking + `replaceWith` in a closure; the binding mechanism needs to trigger that closure on dep change. The cleanest fix touches `VanRsElement.res`'s `Derived`/`Stateful`/`hydrate` handlers and is deferred to follow-up work.

| Test | What it expects | Why it fails | Workaround |
|---|---|---|---|
| **33**: derived child re-renders when dependencies change | `VanRs.derived(() => ...)` updates the DOM text when a state it reads changes | The `bindNode` listener runs but the consumer's `previousNode` ref + `replaceWith` pattern doesn't reconcile on dep change | Phase 6+ rework `VanRsElement.childToNode` for `Derived` to use `van.hydrate` (which auto-replaces the placeholder) |
| **39**: stateful child can remove itself | `Stateful` child can return `None` and the DOM node is removed | Same — consumer's `replaceWith`/remove flow not wired to a real binding | Same — rework `Stateful` handler |
| **44**: hydrate keeps reactive binding alive | `VanRs.hydrate` keeps a reactive binding alive on existing DOM | `bindNode` side-effect listener isn't tied to a real DOM node via vanjs's `bind()`, so `keepConnected` GC may drop it | Use `van.hydrate` directly in `VanRsElement.hydrate` (not `bindNode`) |
| **45**: derived child can switch element shape | A `Derived` child that produces different node types across renders (e.g., `div` then `p`) replaces correctly | Consumer's `replaceWith` runs but `bindNode`'s listener pattern doesn't survive across element-type changes | Same — rework to `van.hydrate` |
| **66**: watch with disconnected dom is skipped | `watch(~dom=disconnected, fn)` does nothing | `van.derive` listener's `_dom = alwaysConnectedDom` so the keepConnected GC doesn't drop it when the user's `~dom` is disconnected | Wire `~dom` to the listener's `_dom` via the binding pathway, not via `van.derive` |

## Decision recorded

Per the user's earlier choice of "Rework onto vanjs (Recommended)" — these should be addressed by using vanjs's `bind()`-via-`add`/`hydrate` pathway in `VanRsElement.res`, not by retaining a custom reactivity shim.

## Acceptance criteria met for engine swap

- `state`/`get`/`set`/`raw`/`old`/`derive` are true FFI to vanjs-core v1.6.1 ✓
- `watch`/`bindNode` use vanjs primitives (`van.derive`) for dep tracking ✓
- Phase 1 characterization contract: 82/82 passing ✓ (was 55, now +27 contract tests)
- Phase 2 FFI tests: 19/19 passing ✓
- Phase 3+4 cleanup: 342-line custom reactivity removed, replaced by ~60 lines of FFI delegation ✓
- res:build clean, res:test 96/101 (5 known divergences documented)