# JSX Mapping in VanRs

VanRs supports JSX as an alternative authoring style via the `VanRsJsx` module. See [API Reference](api-reference.md#jsx) for full details.

## Setup

`rescript.json` must include:

```json
{
  "jsx": {
    "version": 4,
    "module": "VanRsJsx"
  }
}
```

This project already includes this configuration.

## Namespaces

The JSX runtime (`VanRsJsxRuntime.mjs`) creates elements with correct XML namespaces:

- **SVG namespace** (`http://www.w3.org/2000/svg`): All standard SVG elements are recognized, including camelCase tags like `clipPath`, `linearGradient`, `feGaussianBlur`, etc.
- **MathML namespace** (`http://www.w3.org/1998/Math/MathML`): MathML elements like `math`, `mrow`, `mi`, `mn`, `mo`, `ms`, `mtext`, `mfrac`, and structural elements like `mtable`, `mtr`, `mtd` are supported.
- **HTML namespace**: Unknown or custom tags fall back to HTML-namespace creation.

This applies to all JSX creation paths: `jsx`, `jsxs`, `jsxKeyed`, `jsxsKeyed`, and `jsxFragment`.

## Mapping Reference

| JSX | VanRs API equivalent |
| --- | --- |
| `<div className="card">{VanRs.text("hello")}</div>` | `VanRs.div(~props=[VanRs.attr("class", "card")], [VanRs.text("hello")])` |
| `<button onClick={handler}>...</button>` | `VanRs.button(~props=[VanRs.on("click", handler)], [...])` |
| `<label htmlFor="email" />` | `VanRs.label(~props=[VanRs.attr("for", "email")], [])` |
| `<input disabled={disabledState} />` | `VanRs.input(~props=[VanRs.stateBoolAttr("disabled", disabledState)])` |
| `<div className={VanRs.derive(() => "x")} />` | `VanRs.div(~props=[VanRs.derivedAttr("class", () => "x")], [])` |
| `<li dataSelected={() => ...} />` | `VanRs.li(~props=[VanRs.derivedAttr("data-selected", () => ...)], [])` |
| `<>a b</>` (fragment) | `VanRsJsx.array([a, b])` or `VanRs.fragment([a, b])` |
| `<myWidget />` | `VanRs.make("my-widget", [])` |

## Prop Mapping Notes

- `className` maps to the `class` attribute
- `htmlFor` maps to the `for` attribute
- `dataSelected` maps to the `data-selected` attribute
- Event props: `onClick`, `onInput`, `onSubmit`, `onChange`, `onKeyDown`
- Derived attrs via function value: `hidden={() => !VanRs.get(visible)}`
- Custom tags: lowercase camelCase converts to dash-case (`myWidget` -> `my-widget`)

## JSX Primitives

```rescript
VanRsJsx.string("text")   // => text child
VanRsJsx.int(42)          // => int child
VanRsJsx.float(3.14)      // => float child
VanRsJsx.null             // => null child (renders nothing)
VanRsJsx.array([...])     // => fragment of multiple children
```

**Note on text children:** JSX text children (`<div>hello</div>`) are implicitly converted to `VanRsJsx.string` calls by the JSX runtime. Explicit text via `VanRsJsx.string` is rarely needed in practice.

## Full Example

See `examples/AppJsx.res` for a complete JSX todo list application. Open `examples/index-jsx.html` in a browser to run it.
