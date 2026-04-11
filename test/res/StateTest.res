open Test
open Assertions

test("state/get returns initial value", () => {
  let value = VanRs.state(1)
  isIntEqualTo(1, VanRs.get(value))
})

test("set updates value immediately", () => {
  let value = VanRs.state(1)
  VanRs.set(value, 3)
  isIntEqualTo(3, VanRs.get(value))
  isIntEqualTo(3, VanRs.raw(value))
})

test("derive computes initial value", () => {
  let base = VanRs.state(2)
  let doubled = VanRs.derive(() => VanRs.get(base) * 2)
  isIntEqualTo(4, VanRs.get(doubled))
})

test("set without listeners keeps old in sync", () => {
  let value = VanRs.state(10)
  VanRs.set(value, 20)
  isIntEqualTo(20, VanRs.old(value))
})

testAsync("old tracks previous value until scheduled flush", done => {
  let value = VanRs.state(1)
  ignore(VanRs.derive(() => VanRs.get(value) + 1))

  VanRs.set(value, 2)
  isIntEqualTo(1, VanRs.old(value))

  ignore(VanRsDom.setTimeout(() => {
    isIntEqualTo(2, VanRs.old(value))
    done()
  }, 0))
})

testAsync("derive updates after dependency changes", done => {
  let count = VanRs.state(1)
  let doubled = VanRs.derive(() => VanRs.get(count) * 2)

  VanRs.set(count, 5)

  ignore(VanRsDom.setTimeout(() => {
    isIntEqualTo(10, VanRs.get(doubled))
    done()
  }, 0))
})

testAsync("watch runs initial and update side effects", done => {
  let count = VanRs.state(1)
  let seen = ref(0)

  VanRs.watch(() => {
    seen.contents = VanRs.get(count)
  })

  isIntEqualTo(1, seen.contents)
  VanRs.set(count, 7)

  ignore(VanRsDom.setTimeout(() => {
    isIntEqualTo(7, seen.contents)
    done()
  }, 0))
})

testAsync("chained derives propagate through graph", done => {
  let a = VanRs.state(1)
  let b = VanRs.derive(() => VanRs.get(a) + 1)
  let c = VanRs.derive(() => VanRs.get(b) * 2)

  VanRs.set(a, 2)

  ignore(VanRsDom.setTimeout(() => {
    isIntEqualTo(3, VanRs.get(b))
    isIntEqualTo(6, VanRs.get(c))
    done()
  }, 0))
})

testAsync("multiple sets in one tick resolve to latest value", done => {
  let a = VanRs.state(0)
  let doubled = VanRs.derive(() => VanRs.get(a) * 2)

  VanRs.set(a, 1)
  VanRs.set(a, 2)
  VanRs.set(a, 4)

  ignore(VanRsDom.setTimeout(() => {
    isIntEqualTo(8, VanRs.get(doubled))
    done()
  }, 0))
})

testAsync("setting same value does not rerun watchers", done => {
  let value = VanRs.state(5)
  let runs = ref(0)

  VanRs.watch(() => {
    ignore(VanRs.get(value))
    runs.contents = runs.contents + 1
  })

  isIntEqualTo(1, runs.contents)
  VanRs.set(value, 5)

  ignore(VanRsDom.setTimeout(() => {
    isIntEqualTo(1, runs.contents)
    done()
  }, 0))
})

testAsync("derive excludes setter-only dependencies", done => {
  let source = VanRs.state(1)
  let mirror = VanRs.state(0)
  let runs = ref(0)

  let _derived = VanRs.derive(() => {
    runs.contents = runs.contents + 1
    let next = VanRs.get(source)
    VanRs.set(mirror, next)
    next
  })

  isIntEqualTo(1, runs.contents)
  isIntEqualTo(1, VanRs.get(mirror))

  VanRs.set(mirror, 99)

  ignore(VanRsDom.setTimeout(() => {
    isIntEqualTo(1, runs.contents)
    VanRs.set(source, 4)

    ignore(VanRsDom.setTimeout(() => {
      isIntEqualTo(2, runs.contents)
      isIntEqualTo(4, VanRs.get(mirror))
      done()
    }, 0))
  }, 0))
})

testAsync("watch with disconnected dom is skipped", done => {
  let value = VanRs.state(0)
  let runs = ref(0)
  let container = DomHelpers.makeContainer()
  let dom = VanRsDom.text("watch")

  VanRsDom.nodeOfElement(container)->VanRsDom.appendChild(dom)

  VanRs.watch(~dom, () => {
    ignore(VanRs.get(value))
    runs.contents = runs.contents + 1
  })

  isIntEqualTo(1, runs.contents)
  dom->VanRsDom.remove
  VanRs.set(value, 1)

  ignore(VanRsDom.setTimeout(() => {
    isIntEqualTo(1, runs.contents)
    DomHelpers.removeContainer(container)
    done()
  }, 0))
})
