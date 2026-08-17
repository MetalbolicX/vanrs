let svgNs = "http://www.w3.org/2000/svg"

let app = (): VanRs.child => {
  let radius = VanRs.state(20)
  let grow = _event => VanRs.set(radius, VanRs.get(radius) + 4)
  let shrink = _event =>
    VanRs.set(radius, VanRs.get(radius) - 4 < 4 ? 4 : VanRs.get(radius) - 4)

  VanRs.div(
    ~props=[VanRs.attr("class", "svg-demo")],
    [
      VanRs.h2([VanRs.text("SVG + reactive attributes")]),
      VanRs.makeNs(
        ~namespaceUri=svgNs,
        ~props=[VanRs.attr("viewBox", "0 0 240 120"), VanRs.attr("class", "demo-svg")],
        "svg",
        [
          VanRs.circle(
            ~props=[
              VanRs.attr("cx", "60"),
              VanRs.attr("cy", "60"),
              VanRs.attr("fill", "coral"),
              VanRs.derivedIntAttr("r", () => VanRs.get(radius)),
            ],
            [],
          ),
          VanRs.makeNs(
            ~namespaceUri=svgNs,
            ~props=[
              VanRs.attr("x", "120"), VanRs.attr("y", "30"),
              VanRs.attr("width", "80"), VanRs.attr("height", "60"),
              VanRs.attr("fill", "teal"),
            ],
            "rect",
            [],
          ),
          VanRs.path(
            ~props=[VanRs.attr("d", "M10 110 L 230 110"), VanRs.attr("stroke", "dimgray")],
            [],
          ),
        ],
      ),
      VanRs.div(
        ~props=[VanRs.attr("class", "svg-controls")],
        [
          VanRs.button(~props=[VanRs.attr("class", "grow"), VanRs.on("click", grow)], [VanRs.text("+ Radius")]),
          VanRs.button(~props=[VanRs.attr("class", "shrink"), VanRs.on("click", shrink)], [VanRs.text("− Radius")]),
          VanRs.span(~props=[VanRs.attr("class", "radius-value")], [VanRs.stateInt(radius)]),
        ],
      ),
    ],
  )
}

let makeApp = (container: VanRs.element): VanRs.element =>
  VanRs.add(container, [app()])