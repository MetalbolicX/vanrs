# JSX mapping in VanRs

VanRs now supports JSX as an alternative authoring style while keeping the existing API intact.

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

## Mapping reference

| JSX | VanRs API equivalent |
| --- | --- |
| `<div className="card">{VanRs.text("hello")}</div>` | `VanRs.div(~props=[VanRs.attr("class", "card")], [VanRs.text("hello")])` |
| `<button onClick={handler}>...</button>` | `VanRs.button(~props=[VanRs.on("click", handler)], [...])` |
| `<label htmlFor="email" />` | `VanRs.label(~props=[VanRs.attr("for", "email")], [])` |
| `<input disabled=disabledState />` | `VanRs.input(~props=[VanRs.stateBoolAttr("disabled", disabledState)])` |
| `<div className={VanRs.derive(() => "x")} />` | `VanRs.div(~props=[VanRs.derivedAttr("class", () => "x")], [])` |
| `<>a b</>` | `VanRs.fragment([a, b])` |
| `<myWidget />` | `VanRs.make("my-widget", [])` |

## Notes

- `className` maps to the `class` attribute.
- `htmlFor` maps to the `for` attribute.
- Event props like `onClick`, `onInput`, `onSubmit`, `onChange`, and `onKeyDown` map to VanRs event listeners.
- Lowercase custom tags in camelCase are converted to dash-case (`myWidget` -> `my-widget`).
- JSX string children are not implicitly converted to VanRs children; use `VanRs.text("...")`.

## Backward compatibility

All existing non-JSX APIs (`VanRs.div`, `VanRs.attr`, `VanRs.on`, etc.) remain unchanged and fully supported.
