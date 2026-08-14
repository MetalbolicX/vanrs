type node = VanRsDom.node
type element = VanRsDom.element
type fragment = VanRsDom.fragment
type event = VanRsDom.event
type state<'a> = VanRsState.state<'a>
type child = VanRsElement.child
type prop = VanRsElement.prop

let state: 'a => state<'a>
let get: state<'a> => 'a
let set: (state<'a>, 'a) => unit
let raw: state<'a> => 'a
let old: state<'a> => 'a
let derive: (unit => 'a) => state<'a>
let watch: (~dom: node=?, unit => unit) => unit

let nodeById: string => option<element>
let body: unit => element
let textNode: string => node
let nodeOfElement: element => node
let nodeOfFragment: VanRsDom.fragment => node

let nullChild: child
let text: string => child
let int: int => child
let float: float => child
let bool: bool => child
let node: node => child
let elementChild: element => child
let stateText: state<string> => child
let stateInt: state<int> => child
let stateFloat: state<float> => child
let stateBool: state<bool> => child
let derived: (unit => child) => child
let stateful: (option<node> => option<node>) => child
let fragment: array<child> => child

let attr: (string, string) => prop
let boolAttr: (string, bool) => prop
let intAttr: (string, int) => prop
let floatAttr: (string, float) => prop
let on: (string, event => unit) => prop
let stateAttr: (string, state<string>) => prop
let stateBoolAttr: (string, state<bool>) => prop
let stateIntAttr: (string, state<int>) => prop
let stateFloatAttr: (string, state<float>) => prop
let stateOn: (string, state<event => unit>) => prop
let derivedAttr: (string, unit => string) => prop
let derivedBoolAttr: (string, unit => bool) => prop
let derivedIntAttr: (string, unit => int) => prop
let derivedFloatAttr: (string, unit => float) => prop
let derivedOn: (string, unit => event => unit) => prop
let is: string => prop

let element: (~namespaceUri: string=?, string, ~props: array<prop>=?, array<child>) => child
let add: (element, array<child>) => element
let addToNode: (node, array<child>) => node
let hydrate: (node, option<node> => option<node>) => option<node>

let make: (~props: array<prop>=?, string, array<child>) => child
let makeNs: (~namespaceUri: string, ~props: array<prop>=?, string, array<child>) => child
let tagsNs: string => VanRsTags.tagsNs

let div: (~props: array<prop>=?, array<child>) => child
let span: (~props: array<prop>=?, array<child>) => child
let p: (~props: array<prop>=?, array<child>) => child
let a: (~props: array<prop>=?, array<child>) => child
let button: (~props: array<prop>=?, array<child>) => child
let input: (~props: array<prop>=?) => child
let ul: (~props: array<prop>=?, array<child>) => child
let li: (~props: array<prop>=?, array<child>) => child
let h1: (~props: array<prop>=?, array<child>) => child
let h2: (~props: array<prop>=?, array<child>) => child
let h3: (~props: array<prop>=?, array<child>) => child
let h4: (~props: array<prop>=?, array<child>) => child
let h5: (~props: array<prop>=?, array<child>) => child
let h6: (~props: array<prop>=?, array<child>) => child
let section: (~props: array<prop>=?, array<child>) => child
let article: (~props: array<prop>=?, array<child>) => child
let header: (~props: array<prop>=?, array<child>) => child
let footer: (~props: array<prop>=?, array<child>) => child
let nav: (~props: array<prop>=?, array<child>) => child
let main: (~props: array<prop>=?, array<child>) => child
let form: (~props: array<prop>=?, array<child>) => child
let label: (~props: array<prop>=?, array<child>) => child
let textarea: (~props: array<prop>=?, array<child>) => child
let select: (~props: array<prop>=?, array<child>) => child
let option: (~props: array<prop>=?, array<child>) => child
let img: (~props: array<prop>=?) => child

let svg: (~props: array<prop>=?, array<child>) => child
let circle: (~props: array<prop>=?, array<child>) => child
let path: (~props: array<prop>=?, array<child>) => child

let safeUrl: string => string

module Jsx = VanRsJsx
