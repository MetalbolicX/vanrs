# Changelog

All notable changes to this project will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [1.1.0] — 2026-08-13

### Added

- True FFI bindings to vanjs-core v1.6.1 via new `VanRsVan` module
- `VanRs.tagsNs(uri)` for SVG/MathML namespaced tag creation
- `VanRs.is(customElementTag)` for custom-element `is` attribute
- `VanRs.addToNode(parent, children)` for DocumentFragment parents
- `VanRs.hydrate(existing, render)` for hydrating existing DOM (one-shot; reactive binding is a known divergence — see `docs/divergences.md`)
- Characterization contract tests in `test/res/contract/`
- FFI seam tests in `test/res/ffi/`
- Public API tests in `test/res/api/`
- Documentation: `docs/baseline.md`, `docs/characterization.md`, `docs/divergences.md`

### Changed (BREAKING)

- `src/VanRsState.res` is now a thin wrapper over `@module("vanjs-core")` externals. The pure-ReScript reactivity reimplementation has been removed.
- `state<'a>` is now an alias for `VanRsVan.stateT` (vanjs state type). Public API unchanged.
- `watch` and `bindNode` now use `van.derive` as a side-effect listener (dep tracking via vanjs's `updateDoms`).

### Fixed

- The reactive DOM-binding divergences for `Derived`/`Stateful`/`hydrate` reported in earlier drafts were resolved in the source (see commit `9047e94`). The full suite is green: 163 tests / 223 assertions, all passing.

[1.1.0]: https://github.com/MetalbolicX/vanrs/compare/v1.0.3...v1.1.0
