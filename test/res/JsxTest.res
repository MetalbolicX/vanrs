open Test
open Assertions

let withContainer = createTestWith(~setup=DomHelpers.makeContainer, ~teardown=DomHelpers.removeContainer)

let withContainerAsync =
  createTestAsyncWith(~setup=DomHelpers.makeContainer, ~teardown=DomHelpers.removeContainer)

withContainer("jsx renders basic element and text child", container => {
  let app = <div className="card"> {VanRs.text("hello jsx")} </div>

  ignore(VanRs.add(container, [app]))

  switch DomHelpers.querySelector(container, "div.card") {
  | Some(divEl) => isTextEqualTo("hello jsx", DomHelpers.textContentStr(divEl))
  | None => failWith("Expected jsx div with class card")
  }
})

withContainer("jsx event prop maps to dom listener", container => {
  let clicks = ref(0)
  let app = <button onClick={_event => clicks.contents = clicks.contents + 1}> {VanRs.text("tap")} </button>

  ignore(VanRs.add(container, [app]))

  switch DomHelpers.querySelector(container, "button") {
  | Some(buttonEl) =>
    DomHelpers.click(buttonEl)
    isIntEqualTo(1, clicks.contents)
  | None => failWith("Expected jsx button element")
  }
})

withContainer("jsx fragments append multiple children", container => {
  let app =
    <div>
      <>
        {VanRs.span([VanRs.text("a")])}
        {VanRs.span([VanRs.text("b")])}
      </>
    </div>

  ignore(VanRs.add(container, [app]))

  switch DomHelpers.querySelector(container, "div") {
  | Some(divEl) =>
    isIntEqualTo(2, DomHelpers.childElementCount(divEl))
    isSome(DomHelpers.querySelector(divEl, "span"))
  | None => failWith("Expected jsx div container")
  }
})

withContainer("jsx custom tag uses automatic dash-case conversion", container => {
  let app = <myWidget className="wc" />

  ignore(VanRs.add(container, [app]))

  switch DomHelpers.querySelector(container, "my-widget") {
  | Some(widgetEl) =>
    switch DomHelpers.getAttribute(widgetEl, "class") {
    | Some(value) => isTextEqualTo("wc", value)
    | None => failWith("Expected class attribute on custom element")
    }
  | None => failWith("Expected <my-widget> custom element")
  }
})

withContainerAsync("jsx state value as bool attr updates", (container, done) => {
  let disabled = VanRs.state(false)
  let app = <button disabled=disabled> {VanRs.text("state")} </button>

  ignore(VanRs.add(container, [app]))

  switch DomHelpers.querySelector(container, "button") {
  | Some(buttonEl) =>
    isNone(DomHelpers.getAttribute(buttonEl, "disabled"))
    VanRs.set(disabled, true)

    ignore(VanRsDom.setTimeout(() => {
      isSome(DomHelpers.getAttribute(buttonEl, "disabled"))
      done()
    }, 0))
  | None => failWith("Expected jsx button")
  }
})

withContainerAsync("jsx derived attr updates class", (container, done) => {
  let value = VanRs.state(0)
  let app = <div className={VanRs.derive(() => VanRs.get(value) == 0 ? "cold" : "hot")} />

  ignore(VanRs.add(container, [app]))

  switch DomHelpers.querySelector(container, "div") {
  | Some(divEl) =>
    switch DomHelpers.getAttribute(divEl, "class") {
    | Some(initialClass) => isTextEqualTo("cold", initialClass)
    | None => failWith("Expected initial class")
    }

    VanRs.set(value, 1)

    ignore(VanRsDom.setTimeout(() => {
      switch DomHelpers.getAttribute(divEl, "class") {
      | Some(nextClass) => isTextEqualTo("hot", nextClass)
      | None => failWith("Expected updated class")
      }
      done()
    }, 0))
  | None => failWith("Expected jsx div")
  }
})

withContainer("jsx htmlFor maps to for attribute", container => {
  let app = <label htmlFor="field-id"> {VanRs.text("Name")} </label>

  ignore(VanRs.add(container, [app]))

  switch DomHelpers.querySelector(container, "label") {
  | Some(labelEl) =>
    switch DomHelpers.getAttribute(labelEl, "for") {
    | Some(value) => isTextEqualTo("field-id", value)
    | None => failWith("Expected for attribute")
    }
  | None => failWith("Expected jsx label")
  }
})

withContainer("jsx dataSelected maps to data-selected attribute", container => {
  let app = <button dataSelected="yes"> {VanRs.text("ok")} </button>

  ignore(VanRs.add(container, [app]))

  switch DomHelpers.querySelector(container, "button") {
  | Some(btnEl) =>
    switch DomHelpers.getAttribute(btnEl, "data-selected") {
    | Some(value) => isTextEqualTo("yes", value)
    | None => failWith("Expected data-selected attribute")
    }
  | None => failWith("Expected jsx button")
  }
})
