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

let makeApp = App.makeApp

let withContainer = createTestWith(~setup=DomHelpers.makeContainer, ~teardown=DomHelpers.removeContainer)

let withContainerAsync =
  createTestAsyncWith(~setup=DomHelpers.makeContainer, ~teardown=DomHelpers.removeContainer)

let getInput = (container): option<VanRsDom.element> =>
  DomHelpers.querySelector(container, "#new-todo-input")

let getTodoCount = (container): int => {
  switch DomHelpers.querySelector(container, ".todo-list") {
  | Some(list) => DomHelpers.childElementCount(list)
  | None => 0
  }
}

let getTodoLabelTexts = (container): array<string> => {
  let labels = []
  let rec addLabels = (idx, max) =>
    if idx < max {
      let selector = ".todo-list li:nth-child(" ++ Int.toString(idx + 1) ++ ") .label"
      switch DomHelpers.querySelector(container, selector) {
      | Some(el) =>
        let text = DomHelpers.textContentStr(el)
        if text != "" {
          addLabels(idx + 1, max)->Array.concat([text])
        } else {
          addLabels(idx + 1, max)
        }
      | None => addLabels(idx + 1, max)
      }
    } else {
      labels
    }
  let count = getTodoCount(container)
  addLabels(0, count)
}

let getCountText = (container): option<string> =>
  switch DomHelpers.querySelector(container, ".todo-count") {
  | Some(el) => Some(DomHelpers.textContentStr(el))
  | None => None
  }

let clickFilterButton = (container, label): unit => {
  let rec findButton = (idx, max) =>
    if idx < max {
      let selector = ".todo-list li:nth-child(" ++ Int.toString(idx + 1) ++ ")"
      switch DomHelpers.querySelector(container, selector) {
      | Some(li) =>
        switch DomHelpers.firstElementChild(li) {
        | Some(child) =>
          let text = DomHelpers.textContentStr(child)
          if text == label {
            DomHelpers.click(child)
          } else {
            findButton(idx + 1, max)
          }
        | None => findButton(idx + 1, max)
        }
      | None => findButton(idx + 1, max)
      }
    } else {
      ()
    }
  findButton(0, 3)
}

let isItemCompleted = (el): bool => {
  switch DomHelpers.getAttribute(el, "class") {
  | Some(cls) => cls->String.includes("completed")
  | None => false
  }
}

let getTodoItemClass = (idx, container): option<string> => {
  let selector = ".todo-list li:nth-child(" ++ Int.toString(idx + 1) ++ ")"
  switch DomHelpers.querySelector(container, selector) {
  | Some(li) => DomHelpers.getAttribute(li, "class")
  | None => None
  }
}

withContainerAsync("e2e: factory mounts app and renders initial todos", (container, done) => {
  ignore(makeApp(container))

  ignore(VanRsDom.setTimeout(() => {
    switch getInput(container) {
    | Some(input) =>
      switch DomHelpers.getAttribute(input, "placeholder") {
      | Some("What needs to be done?") => ()
      | _ => failWith("Expected input placeholder")
      }
    | None => failWith("Expected new-todo input")
    }

    let labels = getTodoLabelTexts(container)
    isIntEqualTo(3, labels->Array.length, ~message="Expected 3 pre-populated todos")

    let countText = getCountText(container)
    switch countText {
    | Some(text) =>
      isTruthy(
        text->String.includes("2 items left"),
        ~message="Expected '2 items left' count text (3 todos, 1 completed, 2 active)",
      )
    | None => failWith("Expected todo count element")
    }

    switch DomHelpers.querySelector(container, ".filters li button") {
    | Some(_) => ()
    | None => failWith("Expected filter buttons")
    }

    done()
  }, 0))
})

withContainerAsync("e2e: factory result is a mounted element", (container, done) => {
  ignore(makeApp(container))

  switch DomHelpers.querySelector(container, ".app-shell") {
  | Some(appElement) =>
    switch DomHelpers.tagName(appElement) {
    | "DIV" => ()
    | other => failWith("Expected DIV as root element, got: " ++ other)
    }

    switch DomHelpers.getAttribute(appElement, "class") {
    | Some(cls) =>
      isTruthy(cls->String.includes("app-shell"), ~message="Expected app-shell class")
    | None => failWith("Expected class on app root")
    }
  | None => failWith("Expected .app-shell root element mounted in container")
  }

  done()
})

withContainerAsync("e2e: app has correct todomvc structure", (container, done) => {
  ignore(makeApp(container))

  ignore(VanRsDom.setTimeout(() => {
    switch DomHelpers.querySelector(container, "section.card.todomvc") {
    | Some(_) => ()
    | None => failWith("Expected todomvc section")
    }

    switch DomHelpers.querySelector(container, "section.card.todomvc h1") {
    | Some(h1) =>
      isTextEqualTo("Todos", DomHelpers.textContentStr(h1))
    | None => failWith("Expected h1 with 'Todos'")
    }

    switch DomHelpers.querySelector(container, "form.todo-form") {
    | Some(_) => ()
    | None => failWith("Expected todo form")
    }

    switch DomHelpers.querySelector(container, "ul.todo-list") {
    | Some(_) => ()
    | None => failWith("Expected todo-list ul")
    }

    switch DomHelpers.querySelector(container, "ul.filters") {
    | Some(filters) =>
      let childCount = DomHelpers.childElementCount(filters)
      isIntEqualTo(3, childCount, ~message="Expected 3 filter buttons")
    | None => failWith("Expected filters ul")
    }

    switch DomHelpers.querySelector(container, ".clear-completed") {
    | Some(_) => ()
    | None => failWith("Expected clear-completed button")
    }

    done()
  }, 0))
})

withContainerAsync("e2e: pre-populated todos have correct structure", (container, done) => {
  ignore(makeApp(container))

  ignore(VanRsDom.setTimeout(() => {
    let firstItemSelector = ".todo-list li:first-child"
    switch DomHelpers.querySelector(container, firstItemSelector) {
    | Some(item) =>
      switch DomHelpers.getAttribute(item, "class") {
      | Some(cls) =>
        isTruthy(cls->String.includes("todo-item"), ~message="Expected todo-item class")
        isTruthy(cls->String.includes("completed"), ~message="First todo should be completed")
      | None => failWith("Expected class on first todo item")
      }

      switch DomHelpers.querySelector(item, ".toggle") {
      | Some(toggle) => ()
      | None => failWith("Expected toggle checkbox in first todo")
      }

      switch DomHelpers.querySelector(item, ".label") {
      | Some(label) =>
        isTextEqualTo("Build a tiny reactive UI", DomHelpers.textContentStr(label))
      | None => failWith("Expected label in first todo")
      }

      switch DomHelpers.querySelector(item, ".destroy") {
      | Some(btn) =>
        isTextEqualTo("Delete", DomHelpers.textContentStr(btn))
      | None => failWith("Expected destroy button in first todo")
      }
    | None => failWith("Expected first todo item")
    }

    done()
  }, 0))
})
