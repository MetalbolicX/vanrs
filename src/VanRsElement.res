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
    let watcher = VanRsState.watch(() => {
      domNode->VanRsDom.setNodeValue(VanRsState.get(stateValue))
    })
    domNode->VanRsDom.setWatcher(watcher)
    Some(domNode)
  | StateInt(stateValue) =>
    let domNode = VanRsDom.text(stringOfInt(VanRsState.get(stateValue)))
    let watcher = VanRsState.watch(() => {
      domNode->VanRsDom.setNodeValue(stringOfInt(VanRsState.get(stateValue)))
    })
    domNode->VanRsDom.setWatcher(watcher)
    Some(domNode)
  | StateFloat(stateValue) =>
    let domNode = VanRsDom.text(stringOfFloat(VanRsState.get(stateValue)))
    let watcher = VanRsState.watch(() => {
      domNode->VanRsDom.setNodeValue(stringOfFloat(VanRsState.get(stateValue)))
    })
    domNode->VanRsDom.setWatcher(watcher)
    Some(domNode)
  | StateBool(stateValue) =>
    let domNode = VanRsDom.text(stringOfBool(VanRsState.get(stateValue)))
    let watcher = VanRsState.watch(() => {
      domNode->VanRsDom.setNodeValue(stringOfBool(VanRsState.get(stateValue)))
    })
    domNode->VanRsDom.setWatcher(watcher)
    Some(domNode)
  | Derived(render) =>
    /* Track the previous node to handle element type changes.
       When dependencies change and render() produces a different node type,
       we call replaceWith to update the DOM. */
    let previousNode: ref<option<VanRsDom.node>> = ref(None)
    Some(VanRsState.bindNode(_previous => {
      let newNodeOpt = childToNode(render())
      switch (previousNode.contents, newNodeOpt) {
      | (Some(oldNode), Some(newNode)) =>
        /* Different node type produced - replace the old one */
        oldNode->VanRsDom.replaceWith(newNode)
        previousNode.contents = Some(newNode)
      | (None, Some(newNode)) =>
        /* First render - store the node */
        previousNode.contents = Some(newNode)
      | (Some(_), None) =>
        /* Node removed - clear the tracker */
        previousNode.contents = None
      | (None, None) => ()
      }
      newNodeOpt
    }))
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
    let watcher = VanRsState.watch(() => setStringAttribute(dom, name, VanRsState.get(stateValue)))
    domNode->VanRsDom.setWatcher(watcher)
  | StateBoolAttr(name, stateValue) =>
    let watcher = VanRsState.watch(() => setBoolAttribute(dom, name, VanRsState.get(stateValue)))
    domNode->VanRsDom.setWatcher(watcher)
  | StateIntAttr(name, stateValue) =>
    let watcher = VanRsState.watch(() => setStringAttribute(dom, name, stringOfInt(VanRsState.get(stateValue))))
    domNode->VanRsDom.setWatcher(watcher)
  | StateFloatAttr(name, stateValue) =>
    let watcher = VanRsState.watch(() =>
      setStringAttribute(dom, name, stringOfFloat(VanRsState.get(stateValue)))
    )
    domNode->VanRsDom.setWatcher(watcher)
  | StateOn(eventName, stateValue) =>
    let previousHandler: ref<option<eventHandler>> = ref(None)
    let watcher = VanRsState.watch(() => {
      let nextHandler = VanRsState.get(stateValue)
      switch previousHandler.contents {
      | Some(handler) => dom->VanRsDom.removeEventListener(eventName, handler)
      | None => ()
      }
      dom->VanRsDom.addEventListener(eventName, nextHandler)
      previousHandler.contents = Some(nextHandler)
    })
    domNode->VanRsDom.setWatcher(watcher)
  | DerivedAttr(name, deriveValue) =>
    let watcher = VanRsState.watch(() => setStringAttribute(dom, name, deriveValue()))
    domNode->VanRsDom.setWatcher(watcher)
  | DerivedBoolAttr(name, deriveValue) =>
    let watcher = VanRsState.watch(() => setBoolAttribute(dom, name, deriveValue()))
    domNode->VanRsDom.setWatcher(watcher)
  | DerivedIntAttr(name, deriveValue) =>
    let watcher = VanRsState.watch(() => setStringAttribute(dom, name, stringOfInt(deriveValue())))
    domNode->VanRsDom.setWatcher(watcher)
  | DerivedFloatAttr(name, deriveValue) =>
    let watcher = VanRsState.watch(() => setStringAttribute(dom, name, stringOfFloat(deriveValue())))
    domNode->VanRsDom.setWatcher(watcher)
  | DerivedOn(eventName, deriveValue) =>
    let previousHandler: ref<option<eventHandler>> = ref(None)
    let watcher = VanRsState.watch(() => {
      let nextHandler = deriveValue()
      switch previousHandler.contents {
      | Some(handler) => dom->VanRsDom.removeEventListener(eventName, handler)
      | None => ()
      }
      dom->VanRsDom.addEventListener(eventName, nextHandler)
      previousHandler.contents = Some(nextHandler)
    })
    domNode->VanRsDom.setWatcher(watcher)
  | Is(customElementTag) => setStringAttribute(dom, "is", customElementTag)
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
  children->Array.forEach(child => addChild(VanRsDom.nodeOfElement(parent), child))
  parent
}

/* addToNode: parent type is VanRsDom.node so DocumentFragment and other
   non-element nodes can be used as mount points (vanjs v1 capability).
   Returns VanRsDom.node since the parent may be a fragment. */
let addToNode = (parent: VanRsDom.node, children: array<child>): VanRsDom.node => {
  children->Array.forEach(child => addChild(parent, child))
  parent
}

let hydrate = (existing: VanRsDom.node, render: option<VanRsDom.node> => option<VanRsDom.node>): option<VanRsDom.node> => {
  /* Resolve the render fn once. If the caller wants reactive updates tied to
     state deps, they should wrap the render fn accordingly (Phase 4+5
     bindNode pattern); vanjs's reactive binding pathway requires internal
     access and is a documented known divergence. */
  switch render(Some(existing)) {
  | Some(next) =>
    if existing !== next {
      ignore(VanRsDom.replaceWith(existing, next))
    }
    Some(next)
  | None => Some(existing)
  }
}
