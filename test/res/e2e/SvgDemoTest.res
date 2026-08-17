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

let makeApp = AppSvg.makeApp

let withContainerAsync =
  createTestAsyncWith(~setup=DomHelpers.makeContainer, ~teardown=DomHelpers.removeContainer)

let svgNs = "http://www.w3.org/2000/svg"

withContainerAsync("svg demo mounts in the svg namespace", (container, done) => {
  ignore(makeApp(container))

  ignore(VanRsDom.setTimeout(() => {
    switch DomHelpers.querySelector(container, ".svg-demo") {
    | Some(_) => ()
    | None => failWith("Expected .svg-demo root element")
    }

    switch DomHelpers.querySelector(container, "svg.demo-svg") {
    | Some(svgEl) =>
      switch DomHelpers.namespaceUri(svgEl) {
      | Some(ns) =>
        isTextEqualTo(svgNs, ns, ~message="Expected SVG namespace on root svg")
      | None => failWith("Expected namespaceURI on svg element")
      }
    | None => failWith("Expected svg.demo-svg element")
    }

    switch DomHelpers.querySelector(container, ".svg-demo circle") {
    | Some(circleEl) =>
      switch DomHelpers.namespaceUri(circleEl) {
      | Some(ns) =>
        isTextEqualTo(svgNs, ns, ~message="Expected SVG namespace on circle")
      | None => failWith("Expected namespaceURI on circle element")
      }
    | None => failWith("Expected circle element")
    }

    switch DomHelpers.querySelector(container, ".svg-demo rect") {
    | Some(rectEl) =>
      switch DomHelpers.namespaceUri(rectEl) {
      | Some(ns) =>
        isTextEqualTo(svgNs, ns, ~message="Expected SVG namespace on rect")
      | None => failWith("Expected namespaceURI on rect element")
      }
    | None => failWith("Expected rect element")
    }

    switch DomHelpers.querySelector(container, ".svg-demo path") {
    | Some(pathEl) =>
      switch DomHelpers.namespaceUri(pathEl) {
      | Some(ns) =>
        isTextEqualTo(svgNs, ns, ~message="Expected SVG namespace on path")
      | None => failWith("Expected namespaceURI on path element")
      }
    | None => failWith("Expected path element")
    }

    done()
  }, 0))
})

withContainerAsync("radius reacts to grow and shrink", (container, done) => {
  ignore(makeApp(container))

  ignore(VanRsDom.setTimeout(() => {
    switch DomHelpers.querySelector(container, ".svg-demo circle") {
    | Some(circleEl) =>
      switch DomHelpers.getAttribute(circleEl, "r") {
      | Some(r) =>
        isTextEqualTo("20", r, ~message="Initial radius should be 20")
      | None => failWith("Expected r attribute on circle")
      }
    | None => failWith("Expected circle element")
    }

    switch DomHelpers.querySelector(container, ".svg-demo .grow") {
    | Some(growBtn) => DomHelpers.click(growBtn)
    | None => failWith("Expected grow button")
    }

    ignore(VanRsDom.setTimeout(() => {
      switch DomHelpers.querySelector(container, ".svg-demo circle") {
      | Some(circleEl) =>
        switch DomHelpers.getAttribute(circleEl, "r") {
        | Some(r) =>
          isTextEqualTo("24", r, ~message="Radius should be 24 after grow")
        | None => failWith("Expected r attribute on circle after grow")
        }
      | None => failWith("Expected circle element after grow")
      }

      // Shrink 5 times to reach minimum of 4
      let rec shrinkN = (n, callback) =>
        if n <= 0 {
          callback()
        } else {
          switch DomHelpers.querySelector(container, ".svg-demo .shrink") {
          | Some(shrinkBtn) =>
            DomHelpers.click(shrinkBtn)
            shrinkN(n - 1, callback)
          | None => failWith("Expected shrink button")
          }
        }

      shrinkN(5, () => {
        ignore(VanRsDom.setTimeout(() => {
          switch DomHelpers.querySelector(container, ".svg-demo circle") {
          | Some(circleEl) =>
            switch DomHelpers.getAttribute(circleEl, "r") {
            | Some(r) =>
              isTextEqualTo("4", r, ~message="Radius should be clamped at 4 after 5 shrinks")
            | None => failWith("Expected r attribute on circle after shrinks")
            }
          | None => failWith("Expected circle element after shrinks")
          }
          done()
        }, 0))
      })
    }, 0))
  }, 0))
})