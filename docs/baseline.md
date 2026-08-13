# Phase 0 Baseline (Historical Record)

**Date:** Wed Aug 12 2026
**Note:** This documents the baseline state before the vanjs-core FFI migration. Current status is documented in `docs/divergences.md`.
**node:** v24.19.0
**pnpm:** 11.21.0

## Versions

- **ReScript** (from package.json): ^12.3.0
- **vanjs-core** (installed): 1.6.1

## package.json diff

```diff
--- a/package.json
+++ b/package.json
@@ -29,14 +29,18 @@
      "@rescript/runtime": "^12.2.0",
      "rescript": "^12.2.0"
    },
+   "peerDependencies": {
+     "vanjs-core": "^1.6.1"
+   },
    "engines": {
      "node": ">=22.0.0"
    },
    "devDependencies": {
      "http-server": "^14.1.1",
-     "rescript-test": "^8.0.0"
+     "rescript-test": "^8.0.1",
+     "vanjs-core": "^1.6.1"
    }
  }
```

## vanjs-core import smoke test

```
OK function function function function function state val= 0
```

All five vanjs-core functions (`state`, `add`, `tags`, `derive`, `hydrate`) are importable and working as ESM.

## Build output

```
> rescript clean
Cleaning vanrs
Cleaning rescript-test

> rescript
Cleaned 0/0
Parsed 16 source files
Compiled 16 modules
```

## Test output

```
> retest --with-dom ./test/res/*.res.mjs
# Ran 55 tests (93 assertions)
# 55 passed
# 0 failed
```

**55 tests / 93 assertions / 0 failures**

## Baseline Contract

This is the green baseline for Phases 1+. Any deviation in later phases is a regression and must be triaged.

The source files in `src/` were NOT modified during Phase 0. Only `package.json` and `node_modules/` were updated to establish the vanjs-core FFI foundation.
