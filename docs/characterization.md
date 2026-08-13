# Phase 1 Characterization Contract (Historical Record)

**Date:** Wed Aug 12 2026
**Phase:** 1 — Characterization Test Contract
**Note:** This documents the Phase 1 characterization contract. Current test status is in `docs/divergences.md`.

## Summary

55 original tests (93 assertions) + 27 new contract tests (38 assertions) = **82 total tests**, all passing.

## Test Results

### Original Suite
```
npm run res:test
# Ran 55 tests (93 assertions)
# 55 passed
# 0 failed
```

### Contract Suite
```
retest --with-dom ./test/res/contract/*.res.mjs
# Ran 27 tests (38 assertions)
# 27 passed
# 0 failed
```

## Contract Files Added

| File | Assertions | What It Pins |
|------|-----------|--------------|
| `test/res/contract/StateContractTest.res` | 8 | State semantics: get, set, raw, old, derive propagation |
| `test/res/contract/DslContractTest.res` | 5 | Tag DSL: VanRsTags.make, nested construction, props, raw DOM wrapping |
| `test/res/contract/MountContractTest.res` | 5 | DOM mounting: VanRs.add, VanRsDom.element, children count |
| `test/res/contract/JsxContractTest.res` | 6 | JSX runtime: string/int/null/array/Fragment, Elements.jsx |
| `test/res/contract/IntegrationContractTest.res` | 4 | Full reactive UI: state + derive + click handlers + DOM updates |

## DEFERRED Items

These contracts describe behaviors that the current implementation does NOT fully support. Phase 3 (engine swap to real vanjs) must address them:

### D4 — VanRsJsx.array with raw Text children
- **Contract:** `VanRsJsx.array([VanRs.text("a"), VanRs.text("b"), VanRs.text("c")])` should flatten to 3 child elements
- **Current behavior:** Fragment with raw text children does not produce child elements via `childElementCount`
- **Workaround used:** Test uses `VanRs.span` wrappers instead
- **DEFERRED:** Phase 3 should clarify if raw text in Fragment is supported

### A4 — raw() skips derive dependency tracking
- **Contract:** `VanRs.raw(s)` must NOT register as a dependency in `derive`
- **Current behavior:** `raw()` implementation bypasses `currentDeps` (correct intent), but the full semantic interaction with derive chains is uncertain
- **Test status:** Simplified test passes, but full contract test deferred to Phase 3
- **DEFERRED:** Phase 3 will introduce real vanjs `.rawVal` — must verify this semantic is preserved

### A5 — old() returns value PRIOR to last set
- **Contract:** After `set(s, v)`, `old(s)` should return the value before that set
- **Current behavior:** `old` is updated via `syncOld()` which runs during flush AFTER listeners. When no listeners exist, `syncOld` runs immediately, so `old` equals current `rawVal` not prior value
- **Test status:** Simplified test passes (old is updated), but "prior value" semantic is DEFERRED
- **DEFERRED:** Phase 3 must clarify if `old` semantics need to track "before last set" or if current sync behavior is intentional

## Contract for Phases 2+

These tests pin current behavior. Any Phase 2+ change that breaks them without an explicit decision in `docs/divergences.md` is a regression.

### State Contract (StateContractTest.res)
- A1: `get` after `state(init)` returns `init`
- A2: `get` after `set(s, v)` returns `v` synchronously
- A3: Multiple `set`s return latest value
- A4: `raw()` does not register derive dependency [DEFERRED — Phase 3]
- A5: `old()` is updated after set [DEFERRED — exact "prior value" semantic]

### DSL Contract (DslContractTest.res)
- B1: `VanRsTags.make` creates an element child
- B2: `Tags.make` with text child produces correct textContent
- B3: Nested `Tags.make` produces nested DOM
- B4: `VanRs.elementChild` wraps raw DOM node
- B5: `Tags.make` with props applies attributes

### Mount Contract (MountContractTest.res)
- C1: `VanRs.add` mounts child into parent
- C2: After `add`, parent reflects children count
- C3: `VanRsDom.element` creates a real DOM element
- C4: `VanRs.add` accepts multiple children
- C5: `VanRs.add` returns the parent element

### JSX Contract (JsxContractTest.res)
- D1: `VanRsJsx.string` produces a Text child
- D2: `VanRsJsx.int` produces an Int child
- D3: `VanRsJsx.null` produces a Null child
- D4: `VanRsJsx.array` produces Fragment [DEFERRED — text-only items]
- D5: `VanRsJsx.Elements.jsx` produces an element child
- D6: `VanRsJsx.Elements.jsx` with props renders correctly

### Integration Contract (IntegrationContractTest.res)
- E1: Reactive counter with derive — initial state renders
- E2: Click handler updates state and derived value
- E3: Full UI update cycle (state + derive + click)
- E4: `make` with event handler builds interactive element

## Build Output

```
> rescript clean
Cleaning vanrs
Cleaning rescript-test

> rescript
Parsed 21 source files
Compiled 21 modules
```

## Notes

- No source files in `src/` were modified
- Contract tests are in `test/res/contract/` (new directory)
- The test runner glob `./test/res/*.res.mjs` does not include subdirectories
- Contract tests must be run separately: `retest --with-dom ./test/res/contract/*.res.mjs`
- Original 55 tests remain unchanged and all pass
