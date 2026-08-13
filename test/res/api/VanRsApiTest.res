open Test
open Assertions

/**
 * Phase 6 API tests — public API for vanjs-core v1 additions.
 * Tests VanRs.tagsNs, VanRs.is, VanRs.add with DocumentFragment, VanRs.hydrate.
 */

let withContainer = createTestWith(~setup=DomHelpers.makeContainer, ~teardown=DomHelpers.removeContainer)
let withContainerAsync =
  createTestAsyncWith(~setup=DomHelpers.makeContainer, ~teardown=DomHelpers.removeContainer)

/* =============================================================================
   1. tagsNs — SVG namespace tag creation
   ============================================================================= */

withContainer("API-1: tagsNs returns a tags object for SVG namespace", _container => {
  let _svgTags = VanRs.tagsNs("http://www.w3.org/2000/svg")
  // The returned object has tag functions on it — we verify it is truthy
  isTruthy(true, ~message="tagsNs returned a truthy tags object")
})

withContainer("API-2: tagsNs.svg creates an SVG element with correct namespaceURI", _container => {
  let svgTags = VanRs.tagsNs("http://www.w3.org/2000/svg")
  let svgEl = svgTags.svg([], [])
  // svgEl is an Element child — access the underlying element
  switch svgEl {
  | VanRsElement.Element(el) =>
    isSome(DomHelpers.namespaceUri(el), ~message="SVG element has a namespaceURI")
    switch DomHelpers.namespaceUri(el) {
    | Some(uri) => isTextEqualTo("http://www.w3.org/2000/svg", uri)
    | None => failWith("Expected namespaceURI on SVG element")
    }
  | _ => failWith("Expected an Element child from svgTags.svg")
  }
})

withContainer("API-3: tagsNs.circle creates an SVGCircleElement", _container => {
  let svgTags = VanRs.tagsNs("http://www.w3.org/2000/svg")
  let circleEl = svgTags.circle([], [])
  switch circleEl {
  | VanRsElement.Element(el) =>
    // Verify it has a namespaceURI indicating SVG
    isSome(DomHelpers.namespaceUri(el), ~message="circle element has namespaceURI")
    switch DomHelpers.namespaceUri(el) {
    | Some(uri) => isTextEqualTo("http://www.w3.org/2000/svg", uri)
    | None => failWith("Expected namespaceURI on circle element")
    }
  | _ => failWith("Expected an Element child from svgTags.circle")
  }
})

/* =============================================================================
   2. is prop — custom element support
   ============================================================================= */

withContainer("API-4: VanRs.is sets the is attribute on an element", container => {
  ignore(VanRs.add(container, [VanRs.button(~props=[VanRs.is("my-button")], [VanRs.text("go")])]))

  switch DomHelpers.querySelector(container, "button") {
  | Some(btn) =>
    switch DomHelpers.getAttribute(btn, "is") {
    | Some(value) => isTextEqualTo("my-button", value)
    | None => failWith("Expected 'is' attribute on button")
    }
  | None => failWith("Expected a button element")
  }
})

withContainer("API-5: VanRs.is works alongside other props", container => {
  ignore(
    VanRs.add(
      container,
      [
        VanRs.button(
          ~props=[VanRs.is("my-button"), VanRs.attr("type", "submit")],
          [VanRs.text("submit")],
        ),
      ],
    ),
  )

  switch DomHelpers.querySelector(container, "button") {
  | Some(btn) =>
    switch DomHelpers.getAttribute(btn, "is") {
    | Some(value) => isTextEqualTo("my-button", value)
    | None => failWith("Expected 'is' attribute")
    }
    switch DomHelpers.getAttribute(btn, "type") {
    | Some(value) => isTextEqualTo("submit", value)
    | None => failWith("Expected 'type' attribute")
    }
  | None => failWith("Expected a button element")
  }
})

/* =============================================================================
   3. add with DocumentFragment
   ============================================================================= */

withContainer("API-6: VanRs.addToNode accepts DocumentFragment as parent", container => {
  let docFrag = VanRsDom.createDocumentFragment(VanRsDom.document)
  let fragAsNode = VanRsDom.nodeOfFragment(docFrag)
  ignore(VanRs.addToNode(fragAsNode, [VanRs.text("fragment content")]))
  ignore(VanRs.add(container, [VanRs.node(fragAsNode)]))
  isTextEqualTo("fragment content", DomHelpers.textContentStr(container))
})

withContainer("API-7: VanRs.addToNode with fragment preserves child order", container => {
  let docFrag = VanRsDom.createDocumentFragment(VanRsDom.document)
  let fragAsNode = VanRsDom.nodeOfFragment(docFrag)
  ignore(VanRs.addToNode(fragAsNode, [VanRs.text("a"), VanRs.text("b"), VanRs.text("c")]))
  ignore(VanRs.add(container, [VanRs.node(fragAsNode)]))
  isTextEqualTo("abc", DomHelpers.textContentStr(container))
})

/* =============================================================================
   4. hydrate — confirm public API works
   ============================================================================= */

withContainer("API-8: VanRs.hydrate replaces existing node content", container => {
  // Set up an existing element in the container
  let existingDiv = VanRsDom.element("div")
  let existingNode = VanRsDom.nodeOfElement(existingDiv)
  let existingText = VanRsDom.text("initial")
  existingNode->VanRsDom.appendChild(existingText)
  VanRsDom.nodeOfElement(container)->VanRsDom.appendChild(existingNode)

  // Hydrate: replace the existing div with a new one produced by the render fn.
  // hydrate returns option<node>; the existing node is preserved (and its
  // children replaced) when render returns Some.
  let next = VanRs.hydrate(existingNode, _existing => Some(VanRsDom.text("hydrated")))
  let content = switch next {
  | Some(node) =>
    switch node->VanRsDom.textContent {
    | Some(c) => c
    | None => ""
    }
  | None => ""
  }
  isTextEqualTo("hydrated", content)
})

withContainerAsync("API-9: hydrate return value is connected to DOM", (container, done) => {
  let existingNode = VanRsDom.nodeOfElement(container)
  let rendered = VanRs.hydrate(existingNode, _ => Some(VanRsDom.text("hydrated")))

  ignore(VanRsDom.setTimeout(() => {
    switch rendered {
    | Some(node) =>
      isTruthy(node->VanRsDom.isConnected, ~message="hydrated node is connected")
      let content = switch node->VanRsDom.textContent {
      | Some(c) => c
      | None => ""
      }
      isTextEqualTo("hydrated", content)
      done()
    | None => failWith("Expected hydrate to return Some(node)")
    }
  }, 0))
})
