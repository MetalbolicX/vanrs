open Test
open Assertions

/**
 * Contract C — DOM mounting
 * Pins the mounting API: VanRs.add and VanRsDom.createElement.
 */

let withContainer = createTestWith(~setup=DomHelpers.makeContainer, ~teardown=DomHelpers.removeContainer)

withContainer("C1: VanRs.add mounts child into parent", container => {
  ignore(VanRs.add(container, [VanRs.div([VanRs.text("mounted")])]))

  switch DomHelpers.querySelector(container, "div") {
  | Some(divEl) => isTextEqualTo("mounted", DomHelpers.textContentStr(divEl))
  | None => failWith("Expected mounted div")
  }
})

withContainer("C2: after add, parent reflects children added", container => {
  isIntEqualTo(0, DomHelpers.childElementCount(container))

  ignore(VanRs.add(container, [VanRs.div([VanRs.text("one")])]))
  isIntEqualTo(1, DomHelpers.childElementCount(container))

  ignore(VanRs.add(container, [VanRs.span([VanRs.text("two")])]))
  isIntEqualTo(2, DomHelpers.childElementCount(container))
})

withContainer("C3: VanRsDom.element creates a real DOM element", container => {
  let el = VanRsDom.element("article")
  let parentNode = VanRsDom.nodeOfElement(container)
  let elNode = VanRsDom.nodeOfElement(el)
  parentNode->VanRsDom.appendChild(elNode)

  switch DomHelpers.querySelector(container, "article") {
  | Some(_articleEl) => isTruthy(true) // element exists
  | None => failWith("Expected article element")
  }
})

withContainer("C4: VanRs.add accepts multiple children", container => {
  ignore(VanRs.add(container, [
    VanRs.div([VanRs.text("a")]),
    VanRs.div([VanRs.text("b")]),
  ]))

  isIntEqualTo(2, DomHelpers.childElementCount(container))
})

withContainer("C5: VanRs.add returns the parent element", container => {
  let result = VanRs.add(container, [VanRs.text("test")])
  isTruthy(DomHelpers.tagName(result) == "DIV" || DomHelpers.tagName(result) == "div")
})
