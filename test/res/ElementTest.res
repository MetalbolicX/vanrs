open Test
open Assertions

let withContainer = createTestWith(~setup=DomHelpers.makeContainer, ~teardown=DomHelpers.removeContainer)

let withContainerAsync =
  createTestAsyncWith(~setup=DomHelpers.makeContainer, ~teardown=DomHelpers.removeContainer)

withContainer("element builds node with text child", container => {
  ignore(VanRs.add(container, [VanRs.element("div", [VanRs.text("hello")])]))

  switch DomHelpers.querySelector(container, "div") {
  | Some(divEl) =>
    isTruthy(DomHelpers.tagName(divEl) == "DIV" || DomHelpers.tagName(divEl) == "div")
    isTextEqualTo("hello", DomHelpers.textContentStr(divEl))
  | None => failWith("Expected a div element")
  }
})

withContainer("attr applies attribute", container => {
  ignore(
    VanRs.add(container, [VanRs.element("button", ~props=[VanRs.attr("type", "button")], [VanRs.text("x")])]),
  )

  switch DomHelpers.querySelector(container, "button") {
  | Some(button) =>
    isSome(DomHelpers.getAttribute(button, "type"))
    switch DomHelpers.getAttribute(button, "type") {
    | Some(value) => isTextEqualTo("button", value)
    | None => failWith("Expected type attribute")
    }
  | None => failWith("Expected a button element")
  }
})

withContainer("boolAttr true sets empty attribute", container => {
  ignore(VanRs.add(container, [VanRs.element("input", ~props=[VanRs.boolAttr("disabled", true)], [])]))

  switch DomHelpers.querySelector(container, "input") {
  | Some(inputEl) => isSome(DomHelpers.getAttribute(inputEl, "disabled"))
  | None => failWith("Expected an input element")
  }
})

withContainer("boolAttr false removes attribute", container => {
  ignore(VanRs.add(container, [VanRs.element("input", ~props=[VanRs.boolAttr("disabled", false)], [])]))

  switch DomHelpers.querySelector(container, "input") {
  | Some(inputEl) => isNone(DomHelpers.getAttribute(inputEl, "disabled"))
  | None => failWith("Expected an input element")
  }
})

withContainer("intAttr and floatAttr stringify values", container => {
  ignore(
    VanRs.add(
      container,
      [
        VanRs.element(
          "div",
          ~props=[VanRs.intAttr("data-i", 7), VanRs.floatAttr("data-f", 3.5)],
          [VanRs.text("attrs")],
        ),
      ],
    ),
  )

  switch DomHelpers.querySelector(container, "div") {
  | Some(divEl) =>
    switch DomHelpers.getAttribute(divEl, "data-i") {
    | Some(value) => isTextEqualTo("7", value)
    | None => failWith("Expected data-i attribute")
    }
    switch DomHelpers.getAttribute(divEl, "data-f") {
    | Some(value) => isTextEqualTo("3.5", value)
    | None => failWith("Expected data-f attribute")
    }
  | None => failWith("Expected a div element")
  }
})

withContainer("on registers click handler", container => {
  let clicked = ref(0)

  ignore(
    VanRs.add(
      container,
      [
        VanRs.element(
          "button",
          ~props=[VanRs.on("click", _event => clicked.contents = clicked.contents + 1)],
          [VanRs.text("go")],
        ),
      ],
    ),
  )

  switch DomHelpers.querySelector(container, "button") {
  | Some(button) =>
    DomHelpers.click(button)
    isIntEqualTo(1, clicked.contents)
  | None => failWith("Expected a button element")
  }
})

withContainer("fragment appends all children", container => {
  ignore(
    VanRs.add(
      container,
      [
        VanRs.div([VanRs.fragment([VanRs.span([VanRs.text("a")]), VanRs.span([VanRs.text("b")])])]),
      ],
    ),
  )

  switch DomHelpers.querySelector(container, "div") {
  | Some(divEl) => isIntEqualTo(2, DomHelpers.childElementCount(divEl))
  | None => failWith("Expected a div element")
  }
})

withContainer("null child does not append node", container => {
  ignore(VanRs.add(container, [VanRs.div([VanRs.nullChild, VanRs.text("ok")])]))

  switch DomHelpers.querySelector(container, "div") {
  | Some(divEl) =>
    isIntEqualTo(0, DomHelpers.childElementCount(divEl))
    isTextEqualTo("ok", DomHelpers.textContentStr(divEl))
  | None => failWith("Expected a div element")
  }
})

withContainer("add appends children to existing parent", container => {
  let parent = VanRsDom.element("section")
  ignore(VanRs.add(container, [VanRs.elementChild(parent)]))
  ignore(VanRs.add(parent, [VanRs.p([VanRs.text("child")])]))

  switch DomHelpers.querySelector(container, "section") {
  | Some(sectionEl) => isIntEqualTo(1, DomHelpers.childElementCount(sectionEl))
  | None => failWith("Expected a section element")
  }
})

withContainerAsync("stateText child updates after state change", (container, done) => {
  let message = VanRs.state("first")
  ignore(VanRs.add(container, [VanRs.p([VanRs.stateText(message)])]))

  VanRs.set(message, "second")

  ignore(VanRsDom.setTimeout(() => {
    switch DomHelpers.querySelector(container, "p") {
    | Some(pEl) => isTextEqualTo("second", DomHelpers.textContentStr(pEl))
    | None => failWith("Expected a paragraph element")
    }
    done()
  }, 0))
})

withContainerAsync("stateInt child updates after state change", (container, done) => {
  let value = VanRs.state(1)
  ignore(VanRs.add(container, [VanRs.p([VanRs.stateInt(value)])]))

  VanRs.set(value, 9)

  ignore(VanRsDom.setTimeout(() => {
    switch DomHelpers.querySelector(container, "p") {
    | Some(pEl) => isTextEqualTo("9", DomHelpers.textContentStr(pEl))
    | None => failWith("Expected a paragraph element")
    }
    done()
  }, 0))
})

withContainerAsync("stateAttr updates attribute value", (container, done) => {
  let label = VanRs.state("one")
  ignore(VanRs.add(container, [VanRs.div(~props=[VanRs.stateAttr("data-label", label)], [VanRs.text("x")])]))

  VanRs.set(label, "two")

  ignore(VanRsDom.setTimeout(() => {
    switch DomHelpers.querySelector(container, "div") {
    | Some(divEl) =>
      switch DomHelpers.getAttribute(divEl, "data-label") {
      | Some(value) => isTextEqualTo("two", value)
      | None => failWith("Expected data-label attribute")
      }
    | None => failWith("Expected a div element")
    }
    done()
  }, 0))
})

withContainerAsync("derivedAttr reacts to dependent state", (container, done) => {
  let count = VanRs.state(0)

  ignore(
    VanRs.add(
      container,
      [
        VanRs.div(
          ~props=[
            VanRs.derivedAttr("data-even", () => {
              if VanRs.get(count) % 2 == 0 {
                "yes"
              } else {
                "no"
              }
            }),
          ],
          [VanRs.text("parity")],
        ),
      ],
    ),
  )

  VanRs.set(count, 1)

  ignore(VanRsDom.setTimeout(() => {
    switch DomHelpers.querySelector(container, "div") {
    | Some(divEl) =>
      switch DomHelpers.getAttribute(divEl, "data-even") {
      | Some(value) => isTextEqualTo("no", value)
      | None => failWith("Expected data-even attribute")
      }
    | None => failWith("Expected a div element")
    }
    done()
  }, 0))
})

withContainerAsync("derived child re-renders when dependencies change", (container, done) => {
  let count = VanRs.state(1)
  ignore(
    VanRs.add(
      container,
      [VanRs.div([VanRs.derived(() => VanRs.text(Int.toString(VanRs.get(count) * 2)))])],
    ),
  )

  VanRs.set(count, 3)

  ignore(VanRsDom.setTimeout(() => {
    switch DomHelpers.querySelector(container, "div") {
    | Some(divEl) => isTextEqualTo("6", DomHelpers.textContentStr(divEl))
    | None => failWith("Expected a div element")
    }
    done()
  }, 0))
})

withContainerAsync("stateBool child renders boolean strings and updates", (container, done) => {
  let value = VanRs.state(true)
  ignore(VanRs.add(container, [VanRs.p([VanRs.stateBool(value)])]))

  VanRs.set(value, false)

  ignore(VanRsDom.setTimeout(() => {
    switch DomHelpers.querySelector(container, "p") {
    | Some(pEl) => isTextEqualTo("false", DomHelpers.textContentStr(pEl))
    | None => failWith("Expected a paragraph element")
    }
    done()
  }, 0))
})

withContainerAsync("stateFloat child updates with stringified float", (container, done) => {
  let value = VanRs.state(1.25)
  ignore(VanRs.add(container, [VanRs.p([VanRs.stateFloat(value)])]))

  VanRs.set(value, 2.5)

  ignore(VanRsDom.setTimeout(() => {
    switch DomHelpers.querySelector(container, "p") {
    | Some(pEl) => isTextEqualTo("2.5", DomHelpers.textContentStr(pEl))
    | None => failWith("Expected a paragraph element")
    }
    done()
  }, 0))
})

withContainerAsync("stateBoolAttr toggles attribute on and off", (container, done) => {
  let disabled = VanRs.state(false)
  ignore(VanRs.add(container, [VanRs.input(~props=[VanRs.stateBoolAttr("disabled", disabled)])]))

  switch DomHelpers.querySelector(container, "input") {
  | Some(inputEl) =>
    isNone(DomHelpers.getAttribute(inputEl, "disabled"))
    VanRs.set(disabled, true)

    ignore(VanRsDom.setTimeout(() => {
      isSome(DomHelpers.getAttribute(inputEl, "disabled"))
      VanRs.set(disabled, false)

      ignore(VanRsDom.setTimeout(() => {
        isNone(DomHelpers.getAttribute(inputEl, "disabled"))
        done()
      }, 0))
    }, 0))
  | None => failWith("Expected an input element")
  }
})

withContainerAsync("stateOn swaps event handlers when state changes", (container, done) => {
  let clicksA = ref(0)
  let clicksB = ref(0)
  let handlerState = VanRs.state((_event: VanRs.event) => clicksA.contents = clicksA.contents + 1)

  ignore(
    VanRs.add(
      container,
      [VanRs.button(~props=[VanRs.stateOn("click", handlerState)], [VanRs.text("tap")])],
    ),
  )

  switch DomHelpers.querySelector(container, "button") {
  | Some(button) =>
    DomHelpers.click(button)
    isIntEqualTo(1, clicksA.contents)
    isIntEqualTo(0, clicksB.contents)

    VanRs.set(handlerState, (_event: VanRs.event) => clicksB.contents = clicksB.contents + 1)

    ignore(VanRsDom.setTimeout(() => {
      DomHelpers.click(button)
      isIntEqualTo(1, clicksA.contents)
      isIntEqualTo(1, clicksB.contents)
      done()
    }, 0))
  | None => failWith("Expected a button element")
  }
})

withContainerAsync("derivedOn swaps event handlers when dependencies change", (container, done) => {
  let mode = VanRs.state(true)
  let clicksA = ref(0)
  let clicksB = ref(0)

  ignore(
    VanRs.add(
      container,
      [
        VanRs.button(
          ~props=[
            VanRs.derivedOn("click", () =>
              if VanRs.get(mode) {
                (_event: VanRs.event) => clicksA.contents = clicksA.contents + 1
              } else {
                (_event: VanRs.event) => clicksB.contents = clicksB.contents + 1
              }
            ),
          ],
          [VanRs.text("tap")],
        ),
      ],
    ),
  )

  switch DomHelpers.querySelector(container, "button") {
  | Some(button) =>
    DomHelpers.click(button)
    isIntEqualTo(1, clicksA.contents)
    isIntEqualTo(0, clicksB.contents)

    VanRs.set(mode, false)

    ignore(VanRsDom.setTimeout(() => {
      DomHelpers.click(button)
      isIntEqualTo(1, clicksA.contents)
      isIntEqualTo(1, clicksB.contents)
      done()
    }, 0))
  | None => failWith("Expected a button element")
  }
})

withContainerAsync("stateful child can remove itself", (container, done) => {
  let visible = VanRs.state(true)

  ignore(
    VanRs.add(
      container,
      [
        VanRs.stateful(_previous => {
          if VanRs.get(visible) {
            Some(VanRsDom.text("visible"))
          } else {
            None
          }
        }),
      ],
    ),
  )

  isTextEqualTo("visible", DomHelpers.textContentStr(container))
  VanRs.set(visible, false)

  ignore(VanRsDom.setTimeout(() => {
    isTextEqualTo("", DomHelpers.textContentStr(container))
    done()
  }, 0))
})
