<div align="center">

# vanrs

**ReScript bindings for [VanJS](https://vanjs.org/)** — zero-overhead reactive UI via direct FFI into vanjs-core v1.6.1.

[![ReScript](https://img.shields.io/badge/Rescript-12.3.0-e34c4a?style=flat-square&logo=rescript&logoColor=e34c4a)](https://rescript-lang.org/)
[![vanjs-core](https://img.shields.io/badge/vanjs--core-1.6.1-4db6ac?style=flat-square&logo=javascript&logoColor=4db6ac)](https://vanjs.org/)
[![npm](https://img.shields.io/npm/v/vanrs?color=blue&style=flat-square)](https://www.npmjs.com/package/vanrs)
[![MIT](https://img.shields.io/badge/license-MIT-green?style=flat-square)](LICENSE)

</div>

---

<div align="center">

[**ReScript**](https://rescript-lang.org/) &nbsp;|&nbsp; [**VanJS**](https://vanjs.org/)

</div>

---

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
- Opt-in `VanRs.safeUrl` helper for untrusted URL-bearing attributes

## 📦 Installation

### 1. Create a ReScript Application

```sh
npm create rescript-app@latest
```

See the [official ReScript documentation](https://rescript-lang.org/docs/manual/latest/installation) for project setup.

### 2. Install Dependencies

```sh
npm i vanjs-core vanrs
```

> **Note:** vanjs-core is a peer dependency — you must install it explicitly. vanrs binds to vanjs-core v1.6.1 and expects it to be available at runtime.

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

## ⚡ Quick Start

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

## 🧪 Testing

Test suite: **163 tests** (223 assertions, all passing)

```sh
pnpm res:test
```

Build:

```sh
pnpm res:build
```

See [docs/api-reference.md](docs/api-reference.md) for the complete public API surface.

## ⚛️ JSX Support

VanRs supports JSX syntax with type-safe prop mapping via the `VanRsJsx` module. JSX elements are created with correct XML namespaces: SVG elements (like `<rect>`, `<g>`, `<clipPath>`, `<linearGradient>`) use the SVG namespace (`http://www.w3.org/2000/svg`), and MathML elements (like `<math>`, `<mrow>`, `<mi>`) use the MathML namespace (`http://www.w3.org/1998/Math/MathML`). Unknown/custom tags fall back to HTML-namespace creation.

```rescript
let clicks = VanRs.state(0)

let view = <button
  className="btn"
  onClick={_ => VanRs.set(clicks, VanRs.get(clicks) + 1)}
>
  {clicks->VanRs.stateInt}
</button>
```

See [docs/jsx-mapping.md](docs/jsx-mapping.md) for the full JSX-to-API mapping with namespace coverage, and [docs/api-reference.md](docs/api-reference.md) for complete API details.

## 📚 Documentation

| Document | Description |
|----------|-------------|
| [API Reference](docs/api-reference.md) | Complete public API documentation |
| [JSX Mapping](docs/jsx-mapping.md) | JSX syntax to VanRs API mapping |
| [Known Divergences](docs/divergences.md) | 5 known test failures from vanjs-core binding integration |

---

<div align="center">

**Explore the docs:** [API Reference](docs/api-reference.md) · [JSX Mapping](docs/jsx-mapping.md) · [Known Divergences](docs/divergences.md)

</div>

---

## 🏗️ Architecture

The public entry point is `VanRs`. Low-level vanjs-core FFI bindings are available via `VanRsVan` for advanced use cases requiring direct access to vanjs primitives.

## 🔒 Security

VanRs is safe-by-design for normal DOM construction: string children become text nodes (no HTML parsing), attributes route through `setAttribute` only (not DOM property setters), and event handlers are typed as functions (no string handlers). The one remaining gap is **URL-bearing attributes** (`href`, `src`, `action`, `formaction`, `xlink:href`). When you bind an untrusted string to any of these, wrap it with `VanRs.safeUrl`:

```rescript
let link = VanRs.a(
  ~props=[VanRs.attr("href", VanRs.safeUrl(userInput))],
  [VanRs.text("open")],
)
```

`safeUrl` neutralizes `javascript:`, `vbscript:`, `file:`, `data:text/*`, and unknown schemes (returning `""`), and defeats control-character tricks like `"java\tscript:"`. It is opt-in; VanRs never sanitizes implicitly. See the [API Reference](docs/api-reference.md#security-helpers) for the full contract.

## License

MIT — [@MetalbolicX](https://github.com/MetalbolicX)
