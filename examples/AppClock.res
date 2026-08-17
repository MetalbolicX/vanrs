@scope("window") external setInterval: (unit => unit, int) => float = "setInterval"
@scope("window") external clearInterval: float => unit = "clearInterval"

let timerId = ref(0.0)

let app = (elapsed): VanRs.child => {
  VanRs.div(
    ~props=[VanRs.attr("class", "clock-demo")],
    [
      VanRs.h2([VanRs.text("Elapsed seconds")]),
      VanRs.span(
        ~props=[VanRs.attr("class", "clock-value")],
        [VanRs.stateInt(elapsed)],
      ),
      VanRs.p(
        ~props=[VanRs.attr("class", "clock-hint")],
        [VanRs.text("Updates every second")],
      ),
    ],
  )
}

let makeApp = (container) => {
  let elapsed = VanRs.state(0)
  timerId.contents = setInterval(
    () => VanRs.set(elapsed, VanRs.get(elapsed) + 1),
    1000,
  )
  let ui = app(elapsed)
  VanRs.add(container, [ui])->ignore
}

let stopClock = (): unit => clearInterval(timerId.contents)
