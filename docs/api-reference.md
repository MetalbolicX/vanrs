# API Reference

Type-checked ReScript bindings for vanjs-core v1.6.1.

Source interfaces: `VanRs.resi`, `VanRsVan.resi`, `VanRsState.resi`, `VanRsElement.resi`, `VanRsTags.resi`, `VanRsDom.resi`, `VanRsJsx.resi`.

**Entry point:** `VanRs` — use this for all normal API access.
**Low-level FFI:** `VanRsVan` — direct vanjs-core externals for advanced use cases only.

---

## Table of Contents

1. [State and Derivation](#state-and-derivation)
2. [DOM Access](#dom-access)
3. [Element Construction](#element-construction)
4. [Props and Attributes](#props-and-attributes)
5. [Event Handlers](#event-handlers)
6. [Reactive Children](#reactive-children)
7. [Mounting and Hydration](#mounting-and-hydration)
8. [Namespaced Tags (SVG)](#namespaced-tags-svg)
9. [JSX](#jsx)
10. [VanRsVan (Low-level FFI)](#vanrsvan-low-level-ffi)

---

## State and Derivation

### VanRsState

```rescript
type state<'a>
```

Core reactive state type. All state operations are thin FFI wrappers around vanjs-core.

```rescript
// Create reactive state
let count: state<int> = VanRs.state(0)

// Read current value
let n: int = VanRs.get(count)

// Write new value
VanRs.set(count, 42)

// Read without tracking dependency (does not trigger derive re-runs)
let raw: int = VanRs.raw(count)

// Read previous value (value before last set)
let prev: int = VanRs.old(count)
```

### Derive

```rescript
// Computed value that updates when its state dependencies change
let fullName: state<string> = VanRs.derive(() => {
  let first = VanRs.get(firstName)
  let last = VanRs.get(lastName)
  first ++ " " ++ last
})
```

### Watch

```rescript
// Side effect that re-runs when accessed state dependencies change
VanRs.watch(() => {
  Js.Console.log("Count changed:", VanRs.get(count))
})

// With DOM node tracking (watches connected/disconnected state)
VanRs.watch(~dom=someNode, () => {
  // runs only while someNode is in the DOM
})
```

---

## DOM Access

### VanRsDom

Abstract DOM types and low-level DOM primitives.

```rescript
type document
type node
type element
type textNode
type fragment
type event

// Access global document
@val external document: document = "document"

// Get element by id
let byId: string => option<element> = VanRsDom.byId

// Access body element
let body: unit => element = VanRsDom.body
```

### VanRs Node Accessors

```rescript
// Lookup element by id — returns None if not found
switch VanRs.nodeById("root") {
| Some(el) => VanRs.add(el, [app])->ignore
| None => ()
}

// Access body element directly
let body = VanRs.body()

// Convert element to node for mounting
let node: node = VanRs.nodeOfElement(myElement)

// Create text node
let txt: node = VanRs.textNode("Hello")
```

---

## Element Construction

### Tag Functions

```rescript
// Semantic HTML tags — all return child
let div: (~props: array<prop>=?, array<child>) => child
let span: (~props: array<prop>=?, array<child>) => child
let p: (~props: array<prop>=?, array<child>) => child
let button: (~props: array<prop>=?, array<child>) => child
let input: (~props: array<prop>=?) => child
let ul: (~props: array<prop>=?, array<child>) => child
let li: (~props: array<prop>=?, array<child>) => child
let img: (~props: array<prop>=?) => child
// ... and more (h1-h6, section, article, header, footer, nav, main, form, label, textarea, select, option)
```

### Generic Element Construction

```rescript
// Create any element by tag name
let custom: child = VanRs.element(
  ~namespaceUri=?None,
  "my-widget",
  ~props=[VanRs.attr("class", "card")],
  [VanRs.text("Content")]
)

// Create custom element with is attribute
let webComponent: child = VanRs.element(
  "custom-element",
  ~props=[VanRs.is("my-element-v1")],
  []
)
```

### SVG Elements

```rescript
let svgTags = VanRs.tagsNs("http://www.w3.org/2000/svg")

let svgEl: child = svgTags.svg(
  [],
  [svgTags.circle(
    [VanRs.attr("cx", "50"), VanRs.attr("cy", "50"), VanRs.attr("r", "40")],
    []
  )]
)
```

---

## Props and Attributes

### Static Attributes

```rescript
let attr: (string, string) => prop           // e.g., attr("class", "btn")
let boolAttr: (string, bool) => prop          // e.g., boolAttr("disabled", true)
let intAttr: (string, int) => prop            // e.g., intAttr("width", 100)
let floatAttr: (string, float) => prop        // e.g., floatAttr("opacity", 0.5)
let is: string => prop                        // Custom element is attribute
```

### Reactive (State-backed) Attributes

```rescript
let disabled = VanRs.state(false)

// Attribute updates automatically when state changes
let input: child = VanRs.input(~props=[VanRs.stateBoolAttr("disabled", disabled)])
```

### Derived Attributes

```rescript
// Recomputes on every render when dependencies change
let className: child = VanRs.div(
  ~props=[VanRs.derivedAttr("class", () => {
    VanRs.get(active) ? "panel active" : "panel"
  })],
  []
)
```

---

## Event Handlers

### Static Event Handlers

```rescript
let handler: prop = VanRs.on("click", event => {
  Js.Console.log("Clicked")
})

let inputEl: child = VanRs.input(
  ~props=[
    VanRs.on("input", event => {
      Js.Console.log("Input:", event)
    })
  ]
)
```

### State-backed Event Handlers

```rescript
let handler = VanRs.state((_: VanRsDom.event) => ())

VanRs.button(
  ~props=[VanRs.stateOn("click", handler)],
  [VanRs.text("Click")]
)
```

### Derived Event Handlers

```rescript
let derivedHandler: prop = VanRs.derivedOn("click", () => event => {
  Js.Console.log("Derived handler")
})
```

---

## Reactive Children

### State Children

Text and primitive children that update when state changes:

```rescript
let name = VanRs.state("World")

// These update the DOM automatically when state changes
let t1: child = VanRs.stateText(name)      // string
let t2: child = VanRs.stateInt(count)       // int
let t3: child = VanRs.stateFloat(rate)      // float
let t4: child = VanRs.stateBool(visible)    // bool
```

### Derived Children

```rescript
let derived: child = VanRs.derived(() => {
  if VanRs.get(visible) {
    VanRs.div([VanRs.text("Visible!")])
  } else {
    VanRs.nullChild
  }
})
```

### Stateful Children

```rescript
// Child that can show/remove itself based on state
let dynamic: child = VanRs.stateful(currentNode => {
  if VanRs.get(show) {
    Some(VanRsDom.element("div")->VanRs.nodeOfElement)
  } else {
    None  // removes from DOM
  }
})
```

### Fragments

```rescript
let fragment: child = VanRs.fragment([
  VanRs.text("First"),
  VanRs.text("Second"),
  VanRs.div([VanRs.text("Nested")])
])
```

### Primitive Children

```rescript
let c1: child = VanRs.text("Hello")
let c2: child = VanRs.int(42)
let c3: child = VanRs.float(3.14)
let c4: child = VanRs.bool(true)
let c5: child = VanRs.nullChild
```

---

## Mounting and Hydration

### Adding to DOM

```rescript
// Append children to an element
let el: element = VanRs.add(parentElement, [child1, child2])

// Append to body
VanRs.add(VanRs.body(), [app])

// Append to a specific element by id
switch VanRs.nodeById("root") {
| Some(root) => VanRs.add(root, [app])->ignore
| None => ()
}

// Append children to a node (e.g., DocumentFragment)
let frag = VanRsDom.fragment()
let result: node = VanRs.addToNode(frag, [child1, child2])
```

### Hydration

```rescript
// Replace/morph existing DOM with reactive binding
let existing = VanRsDom.byId("app")->Belt.Option.getExn->VanRs.nodeOfElement

let hydrated = VanRs.hydrate(existing, _prevNode => {
  Some(VanRsDom.element("div")->VanRs.nodeOfElement)
})
```

---

## Namespaced Tags (SVG)

Functions returned by `VanRs.tagsNs(...)` take props and children positionally as `(array<prop>, array<child>)`, unlike the named `~props` argument on top-level HTML tag helpers.

### Creating Namespace Resolvers

```rescript
// Get a namespace resolver for SVG
let svgTags: VanRsTags.tagsNs = VanRs.tagsNs("http://www.w3.org/2000/svg")

// Or use the tag directly
let svgTags = VanRs.tagsNs("http://www.w3.org/2000/svg")
let mySvg: child = svgTags.svg(
  [VanRs.attr("viewBox", "0 0 100 100")],
  [svgTags.path(
    [VanRs.attr("d", "M10 10 L50 50")],
    []
  )]
)
```

### Available SVG Tags

The built-in top-level constructors are `VanRs.svg`, `VanRs.circle`, and `VanRs.path`; the full namespaced set is provided by `VanRs.tagsNs(...)`.

Via top-level constructors:

- `VanRs.svg`, `VanRs.circle`, `VanRs.path`

Via `VanRsTags.tagsNs`:

- `svg`, `circle`, `path`, `rect`, `line`, `polyline`, `polygon`, `ellipse`, `text`, `g`, `defs`, `use`, `clipPath`, `mask`

---

## JSX

JSX support is provided via the `VanRsJsx` module. Configure in `rescript.json`:

```json
{
  "jsx": {
    "version": 4,
    "module": "VanRsJsx"
  }
}
```

### JSX Components

```rescript
// Component type
type component<'props> = 'props => element
type componentLike<'props, 'return> = 'props => 'return
```

### JSX Element Creation

```rescript
// Basic element
let el: element = VanRsJsx.Elements.jsx("div", {className: "card"})

// With children
let el: element = VanRsJsx.Elements.jsx("div", {className: "card", children: VanRsJsx.string("Hello")})

// Keyed element
let el: element = VanRsJsx.Elements.jsxKeyed("div", {className: "card"}, ~key="my-key", ())
```

### JSX Fragments

```rescript
let fragment: element = VanRsJsx.array([el1, el2, el3])
```

### JSX Primitives

```rescript
let s: element = VanRsJsx.string("text")
let i: element = VanRsJsx.int(42)
let n: element = VanRsJsx.null
```

### Base DOM Props

The JSX runtime provides typed props for common DOM attributes:

```rescript
type baseDomProps<'className, 'id, 'type_, 'name, 'value, 'placeholder,
                   'href, 'src, 'alt, 'title, 'role, 'htmlFor, 'checked,
                   'disabled, 'hidden, 'selected, 'dataSelected,
                   'onClick, 'onInput, 'onSubmit, 'onChange, 'onKeyDown, 'children> = {
  className?: 'className,
  id?: 'id,
  @as("type") type_?: 'type_,
  name?: 'name,
  value?: 'value,
  placeholder?: 'placeholder,
  href?: 'href,
  src?: 'src,
  alt?: 'alt,
  title?: 'title,
  role?: 'role,
  htmlFor?: 'htmlFor,
  checked?: 'checked,
  disabled?: 'disabled,
  hidden?: 'hidden,
  selected?: 'selected,
  dataSelected?: 'dataSelected,
  onClick?: 'onClick,
  onInput?: 'onInput,
  onSubmit?: 'onSubmit,
  onChange?: 'onChange,
  onKeyDown?: 'onKeyDown,
  children?: 'children,
}
```

### JSX Fragment Component

```rescript
let fragment: component<VanRsJsx.fragmentProps> = VanRsJsx.jsxFragment
```

---

## VanRsVan (Low-level FFI)

**For advanced use cases only.** This module exposes raw vanjs-core externals without any wrapper logic.

```rescript
type van
type stateT
type tags
type tagFunc
```

### Direct vanjs-core Access

```rescript
// Get the vanjs-core van object
let van: van = VanRsVan.van

// State operations
let s: stateT = VanRsVan.state(van, 0)
VanRsVan.setVal(s, 42)
let current: 'a = VanRsVan.val(s)
let raw: 'a = VanRsVan.rawVal(s)
let old: 'a = VanRsVan.oldVal(s)

// Derive
let derived: stateT = VanRsVan.derive(van, () => 42)

// Tags
let tags: tags = VanRsVan.tags(van)
let svgTags: tags = VanRsVan.tagsNs(van, "http://www.w3.org/2000/svg")

// Individual tag accessors
let divFunc: tagFunc = VanRsVan.tagsDiv(tags)
let spanFunc: tagFunc = VanRsVan.tagsSpan(tags)

// Add
let el: element = VanRsVan.add(van, parentElement, childNode)
let node: node = VanRsVan.addNode(van, parentNode, childNode)

// Hydrate
let result: node = VanRsVan.hydrate(van, existingNode, renderFn)
```

---

## Security Helpers

### URL Scheme Sanitizer

```rescript
let safeUrl: string => string
```

Neutralizes dangerous URL schemes for untrusted strings bound to URL-bearing attributes (`href`, `src`, `action`, `formaction`, `xlink:href`).

**Rules:**

- Strips ASCII control characters (`0x00`-`0x1F`, `0x7F`) — mirrors how browsers normalize schemes, so `"java\tscript:"` is detected as `javascript:`.
- Trims surrounding ASCII whitespace.
- Allowlists `http`, `https`, `mailto`, `tel`, `ftp`, `ftps` and returns them unchanged.
- Allows `data:image/*` (legitimate inlined image URIs); blocks other `data:` types.
- Returns the input unchanged for relative URLs and anchors (`/path`, `./foo`, `#anchor`, `?q=1`).
- Returns `""` for `javascript:`, `vbscript:`, `file:`, `data:text/*`, `data:application/*`, and unknown schemes.

**Usage:**

```rescript
let userUrl: string = readUserInput()

// Safe: blocked URL neutralized to ""
let link = VanRs.a(
  ~props=[VanRs.attr("href", VanRs.safeUrl(userUrl))],
  [VanRs.text("open")],
)
```

**Why opt-in:** VanRs is safe-by-design for normal DOM construction — string children become text nodes, attributes are set via `setAttribute`, and event handlers are typed as functions (no string handlers). This helper exists for the one remaining gap: URL-bearing attributes with untrusted values. Treat `""` as "do not render" or map it to a placeholder in your application layer.

---

## Type Summary

### child

```rescript
type child =
  | Null
  | Text(string)
  | Int(int)
  | Float(float)
  | Bool(bool)
  | Node(node)
  | Element(element)
  | StateText(state<string>)
  | StateInt(state<int>)
  | StateFloat(state<float>)
  | StateBool(state<bool>)
  | Derived(unit => child)
  | Stateful(option<node> => option<node>)
  | Fragment(array<child>)
```

### prop

```rescript
type prop =
  | Attr(string, string)
  | BoolAttr(string, bool)
  | IntAttr(string, int)
  | FloatAttr(string, float)
  | On(string, eventHandler)
  | StateAttr(string, state<string>)
  | StateBoolAttr(string, state<bool>)
  | StateIntAttr(string, state<int>)
  | StateFloatAttr(string, state<float>)
  | StateOn(string, state<eventHandler>)
  | DerivedAttr(string, unit => string)
  | DerivedBoolAttr(string, unit => bool)
  | DerivedIntAttr(string, unit => int)
  | DerivedFloatAttr(string, unit => float)
  | DerivedOn(string, unit => eventHandler)
  | Is(string)
```
