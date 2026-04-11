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

let svg = (~props: array<prop>=[], children: array<child>): child => makeNs(~namespaceUri=svgNs, ~props, "svg", children)
let circle = (~props: array<prop>=[], children: array<child>): child =>
  makeNs(~namespaceUri=svgNs, ~props, "circle", children)
let path = (~props: array<prop>=[], children: array<child>): child =>
  makeNs(~namespaceUri=svgNs, ~props, "path", children)
