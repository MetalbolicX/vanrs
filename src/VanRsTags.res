type child = VanRsElement.child
type prop = VanRsElement.prop

let make = (~props: array<prop>=[], tagName: string, children: array<child>): child =>
  VanRsElement.element(~props, tagName, children)

let makeNs = (~namespaceUri: string, ~props: array<prop>=[], tagName: string, children: array<child>): child =>
  VanRsElement.element(~namespaceUri, ~props, tagName, children)

let div = (~props: array<prop>=[], children: array<child>): child => make(~props, "div", children)
let span = (~props: array<prop>=[], children: array<child>): child => make(~props, "span", children)
let p = (~props: array<prop>=[], children: array<child>): child => make(~props, "p", children)
let a = (~props: array<prop>=[], children: array<child>): child => make(~props, "a", children)
let button = (~props: array<prop>=[], children: array<child>): child => make(~props, "button", children)
let input = (~props: array<prop>=[]): child => make(~props, "input", [])
let ul = (~props: array<prop>=[], children: array<child>): child => make(~props, "ul", children)
let li = (~props: array<prop>=[], children: array<child>): child => make(~props, "li", children)
let h1 = (~props: array<prop>=[], children: array<child>): child => make(~props, "h1", children)
let h2 = (~props: array<prop>=[], children: array<child>): child => make(~props, "h2", children)
let h3 = (~props: array<prop>=[], children: array<child>): child => make(~props, "h3", children)
let h4 = (~props: array<prop>=[], children: array<child>): child => make(~props, "h4", children)
let h5 = (~props: array<prop>=[], children: array<child>): child => make(~props, "h5", children)
let h6 = (~props: array<prop>=[], children: array<child>): child => make(~props, "h6", children)
let section = (~props: array<prop>=[], children: array<child>): child => make(~props, "section", children)
let article = (~props: array<prop>=[], children: array<child>): child => make(~props, "article", children)
let header = (~props: array<prop>=[], children: array<child>): child => make(~props, "header", children)
let footer = (~props: array<prop>=[], children: array<child>): child => make(~props, "footer", children)
let nav = (~props: array<prop>=[], children: array<child>): child => make(~props, "nav", children)
let main = (~props: array<prop>=[], children: array<child>): child => make(~props, "main", children)
let form = (~props: array<prop>=[], children: array<child>): child => make(~props, "form", children)
let label = (~props: array<prop>=[], children: array<child>): child => make(~props, "label", children)
let textarea = (~props: array<prop>=[], children: array<child>): child => make(~props, "textarea", children)
let select = (~props: array<prop>=[], children: array<child>): child => make(~props, "select", children)
let option = (~props: array<prop>=[], children: array<child>): child => make(~props, "option", children)
let img = (~props: array<prop>=[]): child => make(~props, "img", [])

let svgNs = "http://www.w3.org/2000/svg"

/**
 * Record type returned by tagsNs — groups namespaced tag constructors.
 */
type tagsNs = {
  svg: (array<prop>, array<child>) => child,
  circle: (array<prop>, array<child>) => child,
  path: (array<prop>, array<child>) => child,
  rect: (array<prop>, array<child>) => child,
  line: (array<prop>, array<child>) => child,
  polyline: (array<prop>, array<child>) => child,
  polygon: (array<prop>, array<child>) => child,
  ellipse: (array<prop>, array<child>) => child,
  text: (array<prop>, array<child>) => child,
  g: (array<prop>, array<child>) => child,
  defs: (array<prop>, array<child>) => child,
  use: (array<prop>, array<child>) => child,
  clipPath: (array<prop>, array<child>) => child,
  mask: (array<prop>, array<child>) => child,
}

/**
 * Returns a tag-functions record bound to the given namespaceURI.
 * This allows creation of SVG, MathML, or other namespaced elements.
 * Usage: VanRs.tagsNs("http://www.w3.org/2000/svg").circle([], [])
 */
let tagsNs = (namespaceUri: string): tagsNs => {
  {
    svg: (props, children) => makeNs(~namespaceUri, ~props, "svg", children),
    circle: (props, children) => makeNs(~namespaceUri, ~props, "circle", children),
    path: (props, children) => makeNs(~namespaceUri, ~props, "path", children),
    rect: (props, children) => makeNs(~namespaceUri, ~props, "rect", children),
    line: (props, children) => makeNs(~namespaceUri, ~props, "line", children),
    polyline: (props, children) => makeNs(~namespaceUri, ~props, "polyline", children),
    polygon: (props, children) => makeNs(~namespaceUri, ~props, "polygon", children),
    ellipse: (props, children) => makeNs(~namespaceUri, ~props, "ellipse", children),
    text: (props, children) => makeNs(~namespaceUri, ~props, "text", children),
    g: (props, children) => makeNs(~namespaceUri, ~props, "g", children),
    defs: (props, children) => makeNs(~namespaceUri, ~props, "defs", children),
    use: (props, children) => makeNs(~namespaceUri, ~props, "use", children),
    clipPath: (props, children) => makeNs(~namespaceUri, ~props, "clipPath", children),
    mask: (props, children) => makeNs(~namespaceUri, ~props, "mask", children),
  }
}

let svg = (~props: array<prop>=[], children: array<child>): child => makeNs(~namespaceUri=svgNs, ~props, "svg", children)
let circle = (~props: array<prop>=[], children: array<child>): child =>
  makeNs(~namespaceUri=svgNs, ~props, "circle", children)
let path = (~props: array<prop>=[], children: array<child>): child =>
  makeNs(~namespaceUri=svgNs, ~props, "path", children)
