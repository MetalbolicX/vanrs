open Test
open Assertions

let withContainer = createTestWith(~setup=DomHelpers.makeContainer, ~teardown=DomHelpers.removeContainer)

let withContainerAsync =
  createTestAsyncWith(~setup=DomHelpers.makeContainer, ~teardown=DomHelpers.removeContainer)

withContainerAsync("counter DOM updates when state changes", (container, done) => {
  let count = VanRs.state(0)

  let app =
    VanRs.div([
      VanRs.p([VanRs.text("count: "), VanRs.stateInt(count)]),
      VanRs.p(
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
    ])

  ignore(VanRs.add(container, [app]))
  VanRs.set(count, 3)

  ignore(VanRsDom.setTimeout(() => {
    switch DomHelpers.querySelector(container, "p") {
    | Some(pEl) => isTextEqualTo("count: 3", DomHelpers.textContentStr(pEl))
    | None => failWith("Expected first paragraph in counter app")
    }

    switch DomHelpers.querySelector(container, "p[data-even]") {
    | Some(parityEl) =>
      switch DomHelpers.getAttribute(parityEl, "data-even") {
      | Some(value) => isTextEqualTo("no", value)
      | None => failWith("Expected data-even attribute")
      }
    | None => failWith("Expected parity paragraph with data-even")
    }
    done()
  }, 0))
})

withContainerAsync("event handler updates state and reactive text", (container, done) => {
  let count = VanRs.state(0)

  let app =
    VanRs.div([
      VanRs.button(
        ~props=[VanRs.on("click", _event => VanRs.set(count, VanRs.get(count) + 1))],
        [VanRs.text("increment")],
      ),
      VanRs.span([VanRs.stateInt(count)]),
    ])

  ignore(VanRs.add(container, [app]))

  switch DomHelpers.querySelector(container, "button") {
  | Some(buttonEl) =>
    DomHelpers.click(buttonEl)
  | None => failWith("Expected increment button")
  }

  switch DomHelpers.querySelector(container, "span") {
    | Some(spanEl) => isTextEqualTo("0", DomHelpers.textContentStr(spanEl))
    | None => failWith("Expected count span")
  }

  ignore(VanRsDom.setTimeout(() => {
    switch DomHelpers.querySelector(container, "span") {
    | Some(spanEl) => isTextEqualTo("1", DomHelpers.textContentStr(spanEl))
    | None => failWith("Expected count span")
    }
    done()
  }, 0))
})

withContainerAsync("shared state updates multiple reactive children", (container, done) => {
  let value = VanRs.state(1)
  let app = VanRs.div([VanRs.span([VanRs.stateInt(value)]), VanRs.p([VanRs.stateInt(value)])])

  ignore(VanRs.add(container, [app]))
  VanRs.set(value, 9)

  ignore(VanRsDom.setTimeout(() => {
    switch DomHelpers.querySelector(container, "span") {
    | Some(spanEl) => isTextEqualTo("9", DomHelpers.textContentStr(spanEl))
    | None => failWith("Expected span element")
    }
    switch DomHelpers.querySelector(container, "p") {
    | Some(pEl) => isTextEqualTo("9", DomHelpers.textContentStr(pEl))
    | None => failWith("Expected paragraph element")
    }
    done()
  }, 0))
})

withContainer("hydrate replaces existing node", container => {
  let oldNode = VanRsDom.text("old")
  VanRsDom.nodeOfElement(container)->VanRsDom.appendChild(oldNode)

  let _hydrated = VanRs.hydrate(oldNode, _previous => Some(VanRsDom.text("new")))
  // Verify the text was replaced - this confirms hydrate returned a valid node
  isTextEqualTo("new", DomHelpers.textContentStr(container))
})

withContainerAsync("hydrate keeps reactive binding alive", (container, done) => {
  let count = VanRs.state(1)
  let oldNode = VanRsDom.text("old")
  VanRsDom.nodeOfElement(container)->VanRsDom.appendChild(oldNode)

  ignore(VanRs.hydrate(oldNode, _previous => Some(VanRsDom.text(Int.toString(VanRs.get(count))))))

  VanRs.set(count, 4)

  ignore(VanRsDom.setTimeout(() => {
    isTextEqualTo("4", DomHelpers.textContentStr(container))
    done()
  }, 0))
})

withContainerAsync("derived child can switch element shape", (container, done) => {
  let showTitle = VanRs.state(true)

  let app =
    VanRs.div([
      VanRs.derived(() =>
        if VanRs.get(showTitle) {
          VanRs.h2([VanRs.text("title")])
        } else {
          VanRs.p([VanRs.text("fallback")])
        }
      ),
    ])

  ignore(VanRs.add(container, [app]))
  VanRs.set(showTitle, false)

  ignore(VanRsDom.setTimeout(() => {
    isNone(DomHelpers.querySelector(container, "h2"))
    switch DomHelpers.querySelector(container, "p") {
    | Some(pEl) => isTextEqualTo("fallback", DomHelpers.textContentStr(pEl))
    | None => failWith("Expected fallback paragraph")
    }
    done()
  }, 0))
})

withContainerAsync("derivedAttr can remove boolean attribute", (container, done) => {
  let active = VanRs.state(true)
  let app =
    VanRs.div(
      ~props=[VanRs.derivedBoolAttr("hidden", () => !VanRs.get(active))],
      [VanRs.text("panel")],
    )

  ignore(VanRs.add(container, [app]))

  switch DomHelpers.querySelector(container, "div") {
  | Some(divEl) =>
    isNone(DomHelpers.getAttribute(divEl, "hidden"))
    VanRs.set(active, false)

    ignore(VanRsDom.setTimeout(() => {
      isSome(DomHelpers.getAttribute(divEl, "hidden"))
      VanRs.set(active, true)

      ignore(VanRsDom.setTimeout(() => {
        isNone(DomHelpers.getAttribute(divEl, "hidden"))
        done()
      }, 0))
    }, 0))
  | None => failWith("Expected panel div")
  }
})
