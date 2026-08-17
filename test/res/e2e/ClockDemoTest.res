// JSDOM polyfill: Node.prototype.replaceWith is missing in JSDOM, and vanjs-core
// uses textNode.replaceWith(...) for reactive text updates. This runs once at
// module load, before any test triggers a reactive update.
ignore(%raw(`
(function(){
  if (typeof Node !== "undefined" && !Node.prototype.replaceWith) {
    Node.prototype.replaceWith = function (...nodes) {
      const parent = this.parentNode;
      if (!parent) return;
      const next = this.nextSibling;
      for (const node of nodes) {
        parent.insertBefore(node, next);
      }
      parent.removeChild(this);
    };
  }
})()
`))

open Test
open Assertions

let makeApp = AppClock.makeApp

let removeContainerAndStopClock = (container): unit => {
  AppClock.stopClock()
  DomHelpers.removeContainer(container)
}

let withContainerAsync =
  createTestAsyncWith(
    ~setup=DomHelpers.makeContainer,
    ~teardown=removeContainerAndStopClock,
  )

withContainerAsync("clock mounts showing zero", (container, done) => {
  ignore(makeApp(container))

  switch DomHelpers.querySelector(container, ".clock-value") {
  | Some(el) =>
    isTextEqualTo("0", DomHelpers.textContentStr(el))
  | None => failWith("Expected .clock-value element")
  }

  switch DomHelpers.querySelector(container, ".clock-hint") {
  | Some(_) => ()
  | None => failWith("Expected .clock-hint element")
  }

  done()
})

withContainerAsync("clock value advances after a second", (container, done) => {
  ignore(makeApp(container))

  switch DomHelpers.querySelector(container, ".clock-value") {
  | Some(el) =>
    isTextEqualTo("0", DomHelpers.textContentStr(el))
  | None => failWith("Expected .clock-value element")
  }

  // Wait ~1200 ms then re-read — tolerant of scheduling jitter.
  ignore(VanRsDom.setTimeout(() => {
    switch DomHelpers.querySelector(container, ".clock-value") {
    | Some(el) =>
      let text = DomHelpers.textContentStr(el)
      let isValid = text == "1" || text == "2"
      isTruthy(isValid, ~message="Expected clock value to be '1' or '2' after ~1.2s, got: " ++ text)
    | None => failWith("Expected .clock-value element after waiting")
    }
    done()
  }, 1200))
})
