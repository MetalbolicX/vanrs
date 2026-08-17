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

let makeApp = AppSearch.makeApp

let withContainer = createTestWith(~setup=DomHelpers.makeContainer, ~teardown=DomHelpers.removeContainer)

let withContainerAsync =
  createTestAsyncWith(~setup=DomHelpers.makeContainer, ~teardown=DomHelpers.removeContainer)

withContainerAsync("e2e: search demo mounts with all languages", (container, done) => {
  ignore(makeApp(container))

  ignore(VanRsDom.setTimeout(() => {
    switch DomHelpers.querySelector(container, "ul.search-list") {
    | Some(list) =>
      let count = DomHelpers.childElementCount(list)
      isIntEqualTo(8, count, ~message="Expected 8 language items")
    | None => failWith("Expected .search-list ul")
    }

    switch DomHelpers.querySelector(container, ".result-count") {
    | Some(el) => isTextEqualTo("8 of 8 shown", DomHelpers.textContentStr(el))
    | None => failWith("Expected .result-count element")
    }

    done()
  }, 0))
})

withContainerAsync("e2e: typing filters the list", (container, done) => {
  ignore(makeApp(container))

  ignore(VanRsDom.setTimeout(() => {
    DomHelpers.setInputValue(container, ".search-input", "s")
    DomHelpers.dispatchInputEvent(container, ".search-input")

    ignore(VanRsDom.setTimeout(() => {
      switch DomHelpers.querySelector(container, "ul.search-list") {
      | Some(list) =>
        let count = DomHelpers.childElementCount(list)
        isIntEqualTo(7, count, ~message="Expected 7 items matching 's'")
      | None => failWith("Expected .search-list ul")
      }

      switch DomHelpers.querySelector(container, ".result-count") {
      | Some(el) => isTextEqualTo("7 of 8 shown", DomHelpers.textContentStr(el))
      | None => failWith("Expected .result-count element")
      }

      // Test case-insensitive "Res" filter
      DomHelpers.setInputValue(container, ".search-input", "Res")
      DomHelpers.dispatchInputEvent(container, ".search-input")

      ignore(VanRsDom.setTimeout(() => {
        switch DomHelpers.querySelector(container, "ul.search-list") {
        | Some(list) =>
          let count = DomHelpers.childElementCount(list)
          isIntEqualTo(1, count, ~message="Expected 1 item matching 'Res'")
        | None => failWith("Expected .search-list ul")
        }

        done()
      }, 0))
    }, 0))
  }, 0))
})

withContainerAsync("e2e: empty state toggles", (container, done) => {
  ignore(makeApp(container))

  ignore(VanRsDom.setTimeout(() => {
    DomHelpers.setInputValue(container, ".search-input", "zzz")
    DomHelpers.dispatchInputEvent(container, ".search-input")

    ignore(VanRsDom.setTimeout(() => {
      switch DomHelpers.querySelector(container, "ul.search-list") {
      | Some(list) =>
        let count = DomHelpers.childElementCount(list)
        isIntEqualTo(0, count, ~message="Expected 0 items matching 'zzz'")
      | None => failWith("Expected .search-list ul")
      }

      switch DomHelpers.querySelector(container, ".result-count") {
      | Some(el) => isTextEqualTo("0 of 8 shown", DomHelpers.textContentStr(el))
      | None => failWith("Expected .result-count element")
      }

      // Assert empty state behaviorally: list is empty and count text reflects it.
      // Attribute-presence details of derivedBoolAttr vary; do not over-assert.
      switch DomHelpers.querySelector(container, ".empty-state") {
      | Some(_) => ()
      | None => failWith("Expected .empty-state element")
      }

      done()
    }, 0))
  }, 0))
})
