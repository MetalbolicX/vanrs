type eventHandler = VanRsDom.event => unit

type rec child =
  | Null
  | Text(string)
  | Int(int)
  | Float(float)
  | Bool(bool)
  | Node(VanRsDom.node)
  | Element(VanRsDom.element)
  | StateText(VanRsState.state<string>)
  | StateInt(VanRsState.state<int>)
  | StateFloat(VanRsState.state<float>)
  | StateBool(VanRsState.state<bool>)
  | Derived(unit => child)
  | Stateful(option<VanRsDom.node> => option<VanRsDom.node>)
  | Fragment(array<child>)

type prop =
  | Attr(string, string)
  | BoolAttr(string, bool)
  | IntAttr(string, int)
  | FloatAttr(string, float)
  | On(string, eventHandler)
  | StateAttr(string, VanRsState.state<string>)
  | StateBoolAttr(string, VanRsState.state<bool>)
  | StateIntAttr(string, VanRsState.state<int>)
  | StateFloatAttr(string, VanRsState.state<float>)
  | StateOn(string, VanRsState.state<eventHandler>)
  | DerivedAttr(string, unit => string)
  | DerivedBoolAttr(string, unit => bool)
  | DerivedIntAttr(string, unit => int)
  | DerivedFloatAttr(string, unit => float)
  | DerivedOn(string, unit => eventHandler)
  | Is(string)

let element: (~namespaceUri: string=?, string, ~props: array<prop>=?, array<child>) => child
let add: (VanRsDom.element, array<child>) => VanRsDom.element
let addToNode: (VanRsDom.node, array<child>) => VanRsDom.node
let hydrate: (VanRsDom.node, option<VanRsDom.node> => option<VanRsDom.node>) => option<VanRsDom.node>
