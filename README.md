# vanrs

<div align="center">
  <img src="./images/logo.png" alt="vanrs Logo" width="200" height="200" />
</div>

> `vanrs` small slogan.

**Supported Versions:**

![Something](https://img.shields.io/badge/something->=1.6.1-blue)

## Features

1.
2.

## What's New in 0.2.0

- **True FFI bindings to vanjs-core v1.6.1** — the ReScript engine has been replaced with direct FFI calls into real vanjs-core. All core primitives (`state`, `get`, `set`, `raw`, `old`, `derive`) are now thin wrappers over `@module("vanjs-core")` externals.
- **`VanRs.tagsNs(uri)`** — creates a namespace resolver for SVG/MathML namespaced tag creation.
- **`VanRs.is(customElementTag)`** — sets the `is` attribute for custom-element instantiation.
- **`VanRs.addToNode(parent, children)`** — appends children to a `DocumentFragment` parent node.
- **`VanRs.hydrate(existing, render)`** — hydrates existing DOM with a render function (one-shot; see `docs/divergences.md` for reactive binding notes).

## 🚀 Quick Installation

### 1. Create a ReScript Application

First, create a new ReScript application using one of the following commands:

```sh
npm create rescript-app@latest
```

> 📝**Note:** For more information on setting up a ReScript project, refer to the [official ReScript documentation](https://rescript-lang.org/docs/manual/latest/installation).

### 2. Install Dependencies

Add the required dependencies to your project:

```sh
npm i vanjs-core vanrs
```

### 3. Update Configuration `rescript.json` file

In your `rescript.json` file, add the following dependency:

```json
{
  "bs-dependencies": ["vanrs"]
}
```

## 🙌 Hello World Example

Here's a simple example of how to use `vanrs` to create a reactive UI component:

1. Create a file named `Main.res` in your `src` folder.
2. Add the following code to `Main.res`:

```rescript
@val @scope("document") @return(nullable)
external getElementById: string => option<Dom.element> = "getElementById"

let root = switch getElementById("root") {
| Some(el) => el
| None => Exn.raiseError("Root element not found")
}

let app = VanRs.div([VanRs.text("Hello, World!")])

VanRs.addToNode(root, [app])->ignore
```

## 🛠 Build and Run

To build and run your ReScript application, see the [Compile and Run](https://metalbolicx.github.io/vanrs/#/compile-run) section.

## 📚 Documentation

<div align="center">

  [![view - Documentation](https://img.shields.io/badge/view-Documentation-blue?style=for-the-badge)](https://metalbolicx.github.io/vanrs/#/api-reference)

</div>

## JSX Support (ReScript v12)

VanRs supports JSX as an alternative syntax while keeping the current function-based API unchanged.

### `rescript.json`

```json
{
  "jsx": {
    "version": 4,
    "module": "VanRsJsx"
  }
}
```

### Example

```rescript
let clicks = VanRs.state(0)

let view =
  <button
    className="btn"
    onClick={_event => VanRs.set(clicks, VanRs.get(clicks) + 1)}
  >
    {VanRs.stateInt(clicks)}
  </button>
```

See `docs/jsx-mapping.md` for the syntax mapping between JSX and the existing VanRs API.

See `examples/AppJsx.res` for a full JSX todo list example.

## ✍ Do you want to learn more?

1.
2.

## Contributing

Contributions are welcome! Please feel free to submit a Pull Request.

## Technologies used

<table>
  <tr>
    <td align="center">
      <a href="https://vanjs.org/" target="_blank">
        <img src="./images/vanjs-logo.png" alt="VanJS" width="42" height="42" /><br/>
        <b>VanJS</b><br/>
      </a>
    </td>
    <td align="center">
      <a href="https://rescript-lang.org/" target="_blank">
        <img src="./images/rescript-logo.png" alt="ReScript" width="42" height="42" /><br/>
        <b>ReScript</b><br/>
      </a>
    </td>
  </tr>
</table>

## License

Released under [MIT](/LICENSE) by [@MetalbolicX](https://github.com/MetalbolicX).
