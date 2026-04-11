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

let stringOfInt = (value: int): string => Int.toString(value)
let stringOfFloat = (value: float): string => Float.toString(value)
let stringOfBool = (value: bool): string => value ? "true" : "false"

let setBoolAttribute = (dom: VanRsDom.element, name: string, value: bool): unit => {
  if value {
    dom->VanRsDom.setAttribute(name, "")
  } else {
    dom->VanRsDom.removeAttribute(name)
  }
}

let setStringAttribute = (dom: VanRsDom.element, name: string, value: string): unit => {
  dom->VanRsDom.setAttribute(name, value)
}

let rec childToNode = (value: child): option<VanRsDom.node> =>
  switch value {
  | Null => None
  | Text(text) => Some(VanRsDom.text(text))
  | Int(number) => Some(VanRsDom.text(stringOfInt(number)))
  | Float(number) => Some(VanRsDom.text(stringOfFloat(number)))
  | Bool(booleanValue) => Some(VanRsDom.text(stringOfBool(booleanValue)))
  | Node(node) => Some(node)
  | Element(element) => Some(VanRsDom.nodeOfElement(element))
  | Fragment(children) =>
    let fragment = VanRsDom.fragment()
    children->Array.forEach(child => {
      switch childToNode(child) {
      | Some(node) => fragment->VanRsDom.appendChild(node)
      | None => ()
      }
    })
    Some(fragment)
  | StateText(stateValue) =>
    let domNode = VanRsDom.text(VanRsState.get(stateValue))
    VanRsState.watch(~dom=domNode, () => {
      domNode->VanRsDom.setNodeValue(VanRsState.get(stateValue))
    })
    Some(domNode)
  | StateInt(stateValue) =>
    let domNode = VanRsDom.text(stringOfInt(VanRsState.get(stateValue)))
    VanRsState.watch(~dom=domNode, () => {
      domNode->VanRsDom.setNodeValue(stringOfInt(VanRsState.get(stateValue)))
    })
    Some(domNode)
  | StateFloat(stateValue) =>
    let domNode = VanRsDom.text(stringOfFloat(VanRsState.get(stateValue)))
    VanRsState.watch(~dom=domNode, () => {
      domNode->VanRsDom.setNodeValue(stringOfFloat(VanRsState.get(stateValue)))
    })
    Some(domNode)
  | StateBool(stateValue) =>
    let domNode = VanRsDom.text(stringOfBool(VanRsState.get(stateValue)))
    VanRsState.watch(~dom=domNode, () => {
      domNode->VanRsDom.setNodeValue(stringOfBool(VanRsState.get(stateValue)))
    })
    Some(domNode)
  | Derived(render) =>
    Some(VanRsState.bindNode(_previous => childToNode(render())))
  | Stateful(render) =>
    Some(VanRsState.bindNode(render))
  }

let addChild = (parent: VanRsDom.node, nextChild: child): unit => {
  switch childToNode(nextChild) {
  | Some(node) => parent->VanRsDom.appendChild(node)
  | None => ()
  }
}

let applyProp = (dom: VanRsDom.element, property: prop): unit => {
  let domNode = VanRsDom.nodeOfElement(dom)

  switch property {
  | Attr(name, value) => setStringAttribute(dom, name, value)
  | BoolAttr(name, value) => setBoolAttribute(dom, name, value)
  | IntAttr(name, value) => setStringAttribute(dom, name, stringOfInt(value))
  | FloatAttr(name, value) => setStringAttribute(dom, name, stringOfFloat(value))
  | On(eventName, handler) => dom->VanRsDom.addEventListener(eventName, handler)
  | StateAttr(name, stateValue) =>
    VanRsState.watch(~dom=domNode, () => setStringAttribute(dom, name, VanRsState.get(stateValue)))
  | StateBoolAttr(name, stateValue) =>
    VanRsState.watch(~dom=domNode, () => setBoolAttribute(dom, name, VanRsState.get(stateValue)))
  | StateIntAttr(name, stateValue) =>
    VanRsState.watch(~dom=domNode, () => setStringAttribute(dom, name, stringOfInt(VanRsState.get(stateValue))))
  | StateFloatAttr(name, stateValue) =>
    VanRsState.watch(~dom=domNode, () =>
      setStringAttribute(dom, name, stringOfFloat(VanRsState.get(stateValue)))
    )
  | StateOn(eventName, stateValue) =>
    let previousHandler: ref<option<eventHandler>> = ref(None)
    VanRsState.watch(~dom=domNode, () => {
      let nextHandler = VanRsState.get(stateValue)
      switch previousHandler.contents {
      | Some(handler) => dom->VanRsDom.removeEventListener(eventName, handler)
      | None => ()
      }
      dom->VanRsDom.addEventListener(eventName, nextHandler)
      previousHandler.contents = Some(nextHandler)
    })
  | DerivedAttr(name, deriveValue) =>
    VanRsState.watch(~dom=domNode, () => setStringAttribute(dom, name, deriveValue()))
  | DerivedBoolAttr(name, deriveValue) =>
    VanRsState.watch(~dom=domNode, () => setBoolAttribute(dom, name, deriveValue()))
  | DerivedIntAttr(name, deriveValue) =>
    VanRsState.watch(~dom=domNode, () => setStringAttribute(dom, name, stringOfInt(deriveValue())))
  | DerivedFloatAttr(name, deriveValue) =>
    VanRsState.watch(~dom=domNode, () => setStringAttribute(dom, name, stringOfFloat(deriveValue())))
  | DerivedOn(eventName, deriveValue) =>
    let previousHandler: ref<option<eventHandler>> = ref(None)
    VanRsState.watch(~dom=domNode, () => {
      let nextHandler = deriveValue()
      switch previousHandler.contents {
      | Some(handler) => dom->VanRsDom.removeEventListener(eventName, handler)
      | None => ()
      }
      dom->VanRsDom.addEventListener(eventName, nextHandler)
      previousHandler.contents = Some(nextHandler)
    })
  }
}

let element = (~namespaceUri: option<string>=?, tagName: string, ~props: array<prop>=[], children: array<child>): child => {
  let dom = switch namespaceUri {
  | Some(uri) => VanRsDom.elementNs(~namespaceUri=uri, tagName)
  | None => VanRsDom.element(tagName)
  }

  props->Array.forEach(property => applyProp(dom, property))

  let domNode = VanRsDom.nodeOfElement(dom)
  children->Array.forEach(child => addChild(domNode, child))

  Element(dom)
}

let add = (parent: VanRsDom.element, children: array<child>): VanRsDom.element => {
  let parentNode = VanRsDom.nodeOfElement(parent)
  children->Array.forEach(child => addChild(parentNode, child))
  parent
}

let hydrate = (existing: VanRsDom.node, render: option<VanRsDom.node> => option<VanRsDom.node>): option<VanRsDom.node> => {
  let next = VanRsState.bindNode(render)
  if existing !== next {
    existing->VanRsDom.replaceWith(next)
  }
  Some(next)
}
