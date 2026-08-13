open Test
open Assertions

/**
 * Contract B — DSL construction
 * Pins the Tag DSL: VanRsTags.make, nested construction, and raw DOM wrapping.
 *
 * NOTE: The actual Tags API is a direct-construction helper, NOT a builder pattern.
 * Tags.make(...) returns a child directly (VanRsElement.element under the hood).
 * There is no addChild/build chain — children are passed as an array argument.
 */

let withContainer = createTestWith(~setup=DomHelpers.makeContainer, ~teardown=DomHelpers.removeContainer)

withContainer("B1: VanRsTags.make creates an element child", container => {
  let child = VanRsTags.make("div", [VanRs.text("hello")])
  ignore(VanRs.add(container, [child]))

  switch DomHelpers.querySelector(container, "div") {
  | Some(divEl) => isTextEqualTo("hello", DomHelpers.textContentStr(divEl))
  | None => failWith("Expected div from Tags.make")
  }
})

withContainer("B2: Tags.make with text child produces correct textContent", container => {
  let child = VanRsTags.make("span", [VanRs.text("world")])
  ignore(VanRs.add(container, [child]))

  switch DomHelpers.querySelector(container, "span") {
  | Some(spanEl) => isTextEqualTo("world", DomHelpers.textContentStr(spanEl))
  | None => failWith("Expected span from Tags.make")
  }
})

withContainer("B3: Nested Tags.make produces nested DOM", container => {
  // Tags.make takes children as array — use nested array to build hierarchy
  let child = VanRsTags.make("div", [
    VanRsTags.make("span", [VanRs.text("nested")])
  ])
  ignore(VanRs.add(container, [child]))

  switch DomHelpers.querySelector(container, "div") {
  | Some(divEl) =>
    switch DomHelpers.querySelector(divEl, "span") {
    | Some(spanEl) => isTextEqualTo("nested", DomHelpers.textContentStr(spanEl))
    | None => failWith("Expected nested span inside div")
    }
  | None => failWith("Expected outer div")
  }
})

withContainer("B4: VanRs.elementChild wraps raw DOM node into child", container => {
  let rawEl = VanRsDom.element("p")
  let wrapped = VanRs.elementChild(rawEl)
  ignore(VanRs.add(container, [wrapped]))

  switch DomHelpers.querySelector(container, "p") {
  | Some(pEl) => isTextEqualTo("", DomHelpers.textContentStr(pEl))
  | None => failWith("Expected p element from elementChild")
  }
})

withContainer("B5: Tags.make with props applies attributes", container => {
  let child = VanRsTags.make(~props=[VanRs.attr("data-id", "b5")], "section", [])
  ignore(VanRs.add(container, [child]))

  switch DomHelpers.querySelector(container, "section") {
  | Some(sectionEl) =>
    switch DomHelpers.getAttribute(sectionEl, "data-id") {
    | Some(value) => isTextEqualTo("b5", value)
    | None => failWith("Expected data-id attribute")
    }
  | None => failWith("Expected section element")
  }
})
