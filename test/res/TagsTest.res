open Test
open Assertions

let withContainer = createTestWith(~setup=DomHelpers.makeContainer, ~teardown=DomHelpers.removeContainer)

withContainer("div tag creates div element", container => {
  ignore(VanRs.add(container, [VanRs.div([VanRs.text("root")])]))

  switch DomHelpers.querySelector(container, "div") {
  | Some(divEl) => isTextEqualTo("root", DomHelpers.textContentStr(divEl))
  | None => failWith("Expected div tag to render")
  }
})

withContainer("span tag creates span element", container => {
  ignore(VanRs.add(container, [VanRs.span([VanRs.text("inline")])]))

  switch DomHelpers.querySelector(container, "span") {
  | Some(spanEl) => isTextEqualTo("inline", DomHelpers.textContentStr(spanEl))
  | None => failWith("Expected span tag to render")
  }
})

withContainer("button forwards props", container => {
  ignore(VanRs.add(container, [VanRs.button(~props=[VanRs.attr("type", "button")], [VanRs.text("tap")])]))

  switch DomHelpers.querySelector(container, "button") {
  | Some(buttonEl) =>
    switch DomHelpers.getAttribute(buttonEl, "type") {
    | Some(value) => isTextEqualTo("button", value)
    | None => failWith("Expected button type attribute")
    }
  | None => failWith("Expected button tag to render")
  }
})

withContainer("input and img void tags render", container => {
  ignore(VanRs.add(container, [VanRs.input(), VanRs.img(~props=[VanRs.attr("alt", "img")])]))

  isSome(DomHelpers.querySelector(container, "input"))
  switch DomHelpers.querySelector(container, "img") {
  | Some(imgEl) =>
    switch DomHelpers.getAttribute(imgEl, "alt") {
    | Some(value) => isTextEqualTo("img", value)
    | None => failWith("Expected img alt attribute")
    }
  | None => failWith("Expected img tag to render")
  }
})

withContainer("make creates custom html tag", container => {
  ignore(VanRs.add(container, [VanRs.make("section", [VanRs.text("custom")])]))

  switch DomHelpers.querySelector(container, "section") {
  | Some(sectionEl) => isTextEqualTo("custom", DomHelpers.textContentStr(sectionEl))
  | None => failWith("Expected section tag to render")
  }
})

withContainer("svg helper creates namespaced element", container => {
  ignore(VanRs.add(container, [VanRs.svg([VanRs.circle([])])]))

  switch DomHelpers.querySelector(container, "svg") {
  | Some(svgEl) =>
    switch DomHelpers.namespaceUri(svgEl) {
    | Some(uri) => isTextEqualTo("http://www.w3.org/2000/svg", uri)
    | None => failWith("Expected svg namespace uri")
    }
  | None => failWith("Expected svg tag to render")
  }
})

withContainer("circle helper creates namespaced child", container => {
  ignore(VanRs.add(container, [VanRs.svg([VanRs.circle(~props=[VanRs.attr("r", "5")], [])])]))

  switch DomHelpers.querySelector(container, "circle") {
  | Some(circleEl) =>
    switch DomHelpers.namespaceUri(circleEl) {
    | Some(uri) => isTextEqualTo("http://www.w3.org/2000/svg", uri)
    | None => failWith("Expected circle namespace uri")
    }
    switch DomHelpers.getAttribute(circleEl, "r") {
    | Some(value) => isTextEqualTo("5", value)
    | None => failWith("Expected circle r attribute")
    }
  | None => failWith("Expected circle tag to render")
  }
})

withContainer("nested semantic tags append correctly", container => {
  ignore(
    VanRs.add(
      container,
      [VanRs.main([VanRs.section([VanRs.article([VanRs.h2([VanRs.text("Title")]), VanRs.p([VanRs.text("Body")])])])])],
    ),
  )

  isSome(DomHelpers.querySelector(container, "main"))
  isSome(DomHelpers.querySelector(container, "section"))
  isSome(DomHelpers.querySelector(container, "article"))
  switch DomHelpers.querySelector(container, "h2") {
  | Some(h2El) => isTextEqualTo("Title", DomHelpers.textContentStr(h2El))
  | None => failWith("Expected h2 in nested semantic structure")
  }
})
