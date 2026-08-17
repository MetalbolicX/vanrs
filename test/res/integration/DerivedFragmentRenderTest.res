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

type item = { text: string, completed: bool }

let withContainerAsync =
  createTestAsyncWith(~setup=DomHelpers.makeContainer, ~teardown=DomHelpers.removeContainer)

let getCount = (container): int => {
  switch DomHelpers.querySelector(container, "ul") {
  | Some(ul) => DomHelpers.childElementCount(ul)
  | None => 0
  }
}

let getFirstLiClass = (container): option<string> => {
  switch DomHelpers.querySelector(container, "ul li:nth-child(1)") {
  | Some(li) => DomHelpers.getAttribute(li, "class")
  | None => None
  }
}

/* =============================================================================
   1. derived fragment appends children when state grows
   ============================================================================= */
withContainerAsync("derived fragment appends children when state grows", (container, done) => {
  let items = VanRs.state([{ text: "a", completed: false }, { text: "b", completed: false }])

  let _ = VanRs.add(container, [
    VanRs.ul([
      VanRs.derived(() =>
        VanRs.get(items)->Array.map(item =>
          VanRs.li(
            ~props=[VanRs.attr("class", if item.completed { "done" } else { "todo" })],
            [VanRs.text(item.text)]
          )
        )->VanRs.fragment
      )
    ])
  ])

  let initialCount = getCount(container)
  VanRs.set(items, [{ text: "a", completed: false }, { text: "b", completed: false }, { text: "c", completed: false }])
  ignore(VanRsDom.setTimeout(() => {
    let finalCount = getCount(container)
    isIntEqualTo(2, initialCount, ~message=`Expected initial 2 children, got ${Int.toString(initialCount)}`)
    isIntEqualTo(3, finalCount, ~message=`Expected 3 children after growing, got ${Int.toString(finalCount)}`)
    done()
  }, 0))
})

/* =============================================================================
   2. derived fragment removes children when state shrinks
   ============================================================================= */
withContainerAsync("derived fragment removes children when state shrinks", (container, done) => {
  let items = VanRs.state([{ text: "a", completed: false }, { text: "b", completed: false }])

  let _ = VanRs.add(container, [
    VanRs.ul([
      VanRs.derived(() =>
        VanRs.get(items)->Array.map(item =>
          VanRs.li(
            ~props=[VanRs.attr("class", if item.completed { "done" } else { "todo" })],
            [VanRs.text(item.text)]
          )
        )->VanRs.fragment
      )
    ])
  ])

  VanRs.set(items, [{ text: "a", completed: false }])
  ignore(VanRsDom.setTimeout(() => {
    let count = getCount(container)
    isIntEqualTo(1, count, ~message=`Expected 1 child after shrinking, got ${Int.toString(count)}`)
    done()
  }, 0))
})

/* =============================================================================
   3. derived fragment re-renders child content on toggle
   ============================================================================= */
withContainerAsync("derived fragment re-renders child content on toggle", (container, done) => {
  let items = VanRs.state([{ text: "task", completed: false }])

  let _ = VanRs.add(container, [
    VanRs.ul([
      VanRs.derived(() =>
        VanRs.get(items)->Array.map(item =>
          VanRs.li(
            ~props=[VanRs.attr("class", if item.completed { "done" } else { "todo" })],
            [VanRs.text(item.text)]
          )
        )->VanRs.fragment
      )
    ])
  ])

  VanRs.set(items, [{ text: "task", completed: true }])
  ignore(VanRsDom.setTimeout(() => {
    let finalClass = getFirstLiClass(container)
    switch finalClass {
    | Some(c) => isTextEqualTo("done", c, ~message=`Expected class "done" after toggle, got "${c}"`)
    | None => failWith("Expected class to exist after toggle")
    }
    done()
  }, 0))
})

/* =============================================================================
   4. derived single node still replaces (regression guard)
   ============================================================================= */
withContainerAsync("derived single node still replaces", (container, done) => {
  let label = VanRs.state("first")

  let _ = VanRs.add(container, [
    VanRs.span([
      VanRs.derived(() => VanRs.text(VanRs.get(label)))
    ])
  ])

  let mountedSpanOpt = DomHelpers.querySelector(container, "span")
  if mountedSpanOpt->Option.isNone {
    failWith("span not found")
  }
  let mountedSpan = mountedSpanOpt->Option.getOrThrow

  let initialText = DomHelpers.textContentStr(mountedSpan)

  VanRs.set(label, "second")
  ignore(VanRsDom.setTimeout(() => {
    let afterFirst = DomHelpers.textContentStr(mountedSpan)
    VanRs.set(label, "third")
    ignore(VanRsDom.setTimeout(() => {
      let afterSecond = DomHelpers.textContentStr(mountedSpan)
      isTextEqualTo("first", initialText, ~message=`Expected initial "first", got "${initialText}"`)
      isTextEqualTo("second", afterFirst, ~message=`Expected "second" after first set, got "${afterFirst}"`)
      isTextEqualTo("third", afterSecond, ~message=`Expected "third" after second set, got "${afterSecond}"`)
      done()
    }, 0))
  }, 0))
})

/* =============================================================================
   5. derived fragment to empty removes all children
   ============================================================================= */
withContainerAsync("derived fragment to empty removes all children", (container, done) => {
  let items = VanRs.state([{ text: "a", completed: false }, { text: "b", completed: false }])

  let _ = VanRs.add(container, [
    VanRs.ul([
      VanRs.derived(() =>
        VanRs.get(items)->Array.map(item =>
          VanRs.li(
            ~props=[VanRs.attr("class", if item.completed { "done" } else { "todo" })],
            [VanRs.text(item.text)]
          )
        )->VanRs.fragment
      )
    ])
  ])

  VanRs.set(items, [])
  ignore(VanRsDom.setTimeout(() => {
    let count = getCount(container)
    isIntEqualTo(0, count, ~message=`Expected 0 children after emptying, got ${Int.toString(count)}`)
    done()
  }, 0))
})
