open Test
open Assertions

let withContainer = createTestWith(~setup=DomHelpers.makeContainer, ~teardown=DomHelpers.removeContainer)

let withContainerAsync =
  createTestAsyncWith(~setup=DomHelpers.makeContainer, ~teardown=DomHelpers.removeContainer)

// SVG namespace tests

withContainer("jsx <rect> creates SVG namespace element", container => {
  let app = <rect className="test-rect" />

  ignore(VanRs.add(container, [app]))

  switch DomHelpers.querySelector(container, "rect") {
  | Some(rectEl) =>
    switch DomHelpers.namespaceUri(rectEl) {
    | Some(ns) => isTruthy(String.includes("2000/svg", ns), ~message="rect should have SVG namespace")
    | None => failWith("Expected namespaceURI on rect element")
    }
  | None => failWith("Expected <rect> SVG element")
  }
})

withContainer("jsx <g> creates SVG namespace element", container => {
  let app = <g />

  ignore(VanRs.add(container, [app]))

  switch DomHelpers.querySelector(container, "g") {
  | Some(gEl) =>
    switch DomHelpers.namespaceUri(gEl) {
    | Some(ns) => isTruthy(String.includes("2000/svg", ns), ~message="g should have SVG namespace")
    | None => failWith("Expected namespaceURI on g element")
    }
  | None => failWith("Expected <g> SVG element")
  }
})

withContainer("jsx <polygon> creates SVG namespace element", container => {
  let app = <polygon />

  ignore(VanRs.add(container, [app]))

  switch DomHelpers.querySelector(container, "polygon") {
  | Some(polyEl) =>
    switch DomHelpers.namespaceUri(polyEl) {
    | Some(ns) => isTruthy(String.includes("2000/svg", ns), ~message="polygon should have SVG namespace")
    | None => failWith("Expected namespaceURI on polygon element")
    }
  | None => failWith("Expected <polygon> SVG element")
  }
})

withContainer("jsx <clipPath> creates SVG namespace element (case-sensitive)", container => {
  let app = <clipPath id="my-clip" />

  ignore(VanRs.add(container, [app]))

  switch DomHelpers.querySelector(container, "clipPath") {
  | Some(clipEl) =>
    switch DomHelpers.namespaceUri(clipEl) {
    | Some(ns) => isTruthy(String.includes("2000/svg", ns), ~message="clipPath should have SVG namespace")
    | None => failWith("Expected namespaceURI on clipPath element")
    }
  | None => failWith("Expected <clipPath> SVG element")
  }
})

withContainer("jsx <linearGradient> creates SVG namespace element (case-sensitive)", container => {
  let app = <linearGradient id="my-grad" />

  ignore(VanRs.add(container, [app]))

  switch DomHelpers.querySelector(container, "linearGradient") {
  | Some(gradEl) =>
    switch DomHelpers.namespaceUri(gradEl) {
    | Some(ns) => isTruthy(String.includes("2000/svg", ns), ~message="linearGradient should have SVG namespace")
    | None => failWith("Expected namespaceURI on linearGradient element")
    }
  | None => failWith("Expected <linearGradient> SVG element")
  }
})

// MathML namespace tests

withContainer("jsx <math> creates MathML namespace element", container => {
  let app = <math />

  ignore(VanRs.add(container, [app]))

  switch DomHelpers.querySelector(container, "math") {
  | Some(mathEl) =>
    switch DomHelpers.namespaceUri(mathEl) {
    | Some(ns) => isTruthy(String.includes("1998/Math/MathML", ns), ~message="math should have MathML namespace")
    | None => failWith("Expected namespaceURI on math element")
    }
  | None => failWith("Expected <math> MathML element")
  }
})

withContainer("jsx <mi> child of <math> has MathML namespace", container => {
  let app = <math> <mi> {VanRs.text("x")} </mi> </math>

  ignore(VanRs.add(container, [app]))

  switch DomHelpers.querySelector(container, "mi") {
  | Some(miEl) =>
    switch DomHelpers.namespaceUri(miEl) {
    | Some(ns) => isTruthy(String.includes("1998/Math/MathML", ns), ~message="mi should have MathML namespace")
    | None => failWith("Expected namespaceURI on mi element")
    }
  | None => failWith("Expected <mi> MathML element")
  }
})

withContainer("jsx <mrow> child of <math> has MathML namespace", container => {
  let app = <math> <mrow> <mi> {VanRs.text("a")} </mi> <mrow /> </mrow> </math>

  ignore(VanRs.add(container, [app]))

  switch DomHelpers.querySelector(container, "mrow") {
  | Some(mrowEl) =>
    switch DomHelpers.namespaceUri(mrowEl) {
    | Some(ns) => isTruthy(String.includes("1998/Math/MathML", ns), ~message="mrow should have MathML namespace")
    | None => failWith("Expected namespaceURI on mrow element")
    }
  | None => failWith("Expected <mrow> MathML element")
  }
})

// HTML fallback test

withContainer("jsx <div> still creates HTML namespace element", container => {
  let app = <div className="test-div" />

  ignore(VanRs.add(container, [app]))

  switch DomHelpers.querySelector(container, "div") {
  | Some(divEl) =>
    switch DomHelpers.namespaceUri(divEl) {
    | Some(ns) =>
      isTruthy(
        !String.includes("2000/svg", ns) && !String.includes("1998/Math/MathML", ns),
        ~message="div should NOT have SVG or MathML namespace",
      )
    | None => failWith("Expected namespaceURI on div element")
    }
  | None => failWith("Expected <div> HTML element")
  }
})
