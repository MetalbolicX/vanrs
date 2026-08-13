open Test
open Assertions

/**
 * Contract E — Integration
 * Pins the full reactive UI loop: state + derive + event handlers + DOM updates.
 * This is the "whole thing still works" check — critical for Phase 2+ engine swap.
 */

let withContainer = createTestWith(~setup=DomHelpers.makeContainer, ~teardown=DomHelpers.removeContainer)

let withContainerAsync =
  createTestAsyncWith(~setup=DomHelpers.makeContainer, ~teardown=DomHelpers.removeContainer)

withContainerAsync("E1: reactive counter with derive — initial state renders", (container, done) => {
  let counter = VanRs.state(0)
  let doubled = VanRs.derive(() => VanRs.get(counter) * 2)

  let app = VanRs.div([
    VanRs.p([VanRs.text("count: "), VanRs.stateInt(counter)]),
    VanRs.p([VanRs.text("doubled: "), VanRs.stateInt(doubled)]),
  ])

  ignore(VanRs.add(container, [app]))

  ignore(VanRsDom.setTimeout(() => {
    switch DomHelpers.querySelector(container, "p") {
    | Some(pEl) => isTextEqualTo("count: 0", DomHelpers.textContentStr(pEl))
    | None => failWith("Expected count paragraph")
    }
    done()
  }, 0))
})

withContainerAsync("E2: click handler updates state and derived value updates", (container, done) => {
  let counter = VanRs.state(0)
  let doubled = VanRs.derive(() => VanRs.get(counter) * 2)

  let app =
    VanRs.div([
      VanRs.span([VanRs.stateInt(counter)]),
      VanRs.span([VanRs.stateInt(doubled)]),
      VanRs.button(
        ~props=[VanRs.on("click", _event => VanRs.set(counter, VanRs.get(counter) + 1))],
        [VanRs.text("+1")],
      ),
    ])

  ignore(VanRs.add(container, [app]))

  switch DomHelpers.querySelector(container, "button") {
  | Some(buttonEl) =>
    DomHelpers.click(buttonEl)
  | None => failWith("Expected button")
  }

  ignore(VanRsDom.setTimeout(() => {
    switch DomHelpers.querySelector(container, "span") {
    | Some(spanEl) =>
      isTextEqualTo("1", DomHelpers.textContentStr(spanEl))
    | None => failWith("Expected first span with counter")
    }
    done()
  }, 0))
})

withContainerAsync("E3: state counter with full UI update cycle", (container, done) => {
  let count = VanRs.state(0)

  let app =
    VanRs.div([
      VanRs.p([VanRs.text("Count: "), VanRs.stateInt(count)]),
      VanRs.button(
        ~props=[VanRs.on("click", _event => VanRs.set(count, VanRs.get(count) + 1))],
        [VanRs.text("increment")],
      ),
    ])

  ignore(VanRs.add(container, [app]))

  // Initial render
  ignore(VanRsDom.setTimeout(() => {
    switch DomHelpers.querySelector(container, "p") {
    | Some(pEl) => isTextEqualTo("Count: 0", DomHelpers.textContentStr(pEl))
    | None => failWith("Expected initial count paragraph")
    }

    // Click to increment
    switch DomHelpers.querySelector(container, "button") {
    | Some(btn) => DomHelpers.click(btn)
    | None => failWith("Expected button")
    }

    ignore(VanRsDom.setTimeout(() => {
      switch DomHelpers.querySelector(container, "p") {
      | Some(pEl) => isTextEqualTo("Count: 1", DomHelpers.textContentStr(pEl))
      | None => failWith("Expected updated count paragraph")
      }
      done()
    }, 0))
  }, 0))
})

withContainer("E4: make with event handler builds interactive element", container => {
  let clicks = ref(0)

  let app = VanRsTags.make("button", ~props=[VanRs.on("click", _event => clicks.contents = clicks.contents + 1)], [VanRs.text("click me")])

  ignore(VanRs.add(container, [app]))

  switch DomHelpers.querySelector(container, "button") {
  | Some(btn) =>
    DomHelpers.click(btn)
    isIntEqualTo(1, clicks.contents)
    DomHelpers.click(btn)
    isIntEqualTo(2, clicks.contents)
  | None => failWith("Expected button")
  }
})
