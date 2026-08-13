# vanrs

ReScript bindings for [VanJS](https://vanjs.org/) — zero-overhead reactive UI via direct FFI into vanjs-core v1.6.1.

## Overview

vanrs provides typed ReScript APIs for building reactive DOM UIs. State management (`VanRs.state`, `VanRs.derive`), element construction (tag functions and `VanRs.element`), event handling, hydration, and JSX support are all thin wrappers over vanjs-core primitives.

**Requires:** ReScript ^12.3.0, vanjs-core ^1.6.1 (peer dependency)

## Features

- Direct FFI bindings to vanjs-core — no custom reactivity engine
- Full state API: `state`, `get`, `set`, `raw`, `old`, `derive`, `watch`
- Tag DSL: HTML elements, SVG elements, namespaced tag creation
- JSX support via `VanRsJsx` module (ReScript JSX v4)
- Hydration support for SSR scenarios
- Type-safe event handlers and reactive attributes

## Installation

### 1. Create a ReScript Application

```sh
npm create rescript-app@latest
```

See the [official ReScript documentation](https://rescript-lang.org/docs/manual/latest/installation) for project setup.

### 2. Install Dependencies

```sh
npm i vanjs-core vanrs
```

**vanjs-core is a peer dependency** — you must install it explicitly. vanrs binds to vanjs-core v1.6.1 and expects it to be available at runtime.

### 3. Configure `rescript.json`

Add vanrs to your `dependencies` in `rescript.json`:

```json
{
  "dependencies": ["vanrs"]
}
```

For JSX support, the project already includes the correct configuration:

```json
{
  "jsx": {
    "version": 4,
    "module": "VanRsJsx"
  }
}
```

## Quick Start

### Basic Reactive UI

```rescript
// Mount a reactive counter into the DOM
let count = VanRs.state(0)

let app = VanRs.div([
  VanRs.text("Clicks: "),
  VanRs.stateInt(count),
  VanRs.button(
    ~props=[VanRs.on("click", _ => VanRs.set(count, VanRs.get(count) + 1))],
    [VanRs.text("Click me")]
  )
])

// Add to document body
VanRs.add(VanRs.body(), [app])
```

### Using `VanRs.nodeById`

```rescript
// Get an existing DOM element by id
switch VanRs.nodeById("root") {
| Some(root) => VanRs.add(root, [app])->ignore
| None => ()
}
```

### Derive Reactive Values

```rescript
let name = VanRs.state("World")
let greeting = VanRs.derive(() => "Hello, " ++ VanRs.get(name) ++ "!")

// greeting updates automatically when name changes
VanRs.set(name, "ReScript")
```

## Project API and Testing Overview

See [docs/api-reference.md](docs/api-reference.md) for the complete public API surface.

Test suite (132 tests, 127 passing):
```sh
pnpm res:test
```

Build:
```sh
pnpm res:build
```

## JSX Support

VanRs supports JSX syntax with type-safe prop mapping via the `VanRsJsx` module:

```rescript
let clicks = VanRs.state(0)

let view = <button
  className="btn"
  onClick={_ => VanRs.set(clicks, VanRs.get(clicks) + 1)}
>
  {clicks->VanRs.stateInt}
</button>
```

See [docs/jsx-mapping.md](docs/jsx-mapping.md) for the full JSX-to-API mapping, and [docs/api-reference.md](docs/api-reference.md) for complete API details.

## Documentation

- [API Reference](docs/api-reference.md) — Complete public API documentation
- [JSX Mapping](docs/jsx-mapping.md) — JSX syntax to VanRs API mapping
- [Known Divergences](docs/divergences.md) — 5 known test failures from vanjs-core binding integration

## Architecture Notes

The public entry point is `VanRs`. Low-level vanjs-core FFI bindings are available via `VanRsVan` for advanced use cases requiring direct access to vanjs primitives.

## License

MIT — [@MetalbolicX](https://github.com/MetalbolicX)
