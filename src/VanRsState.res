type rec core = {
  id: int,
  mutable bindings: array<binding>,
  mutable listeners: array<listener>,
  mutable hasChanged: unit => bool,
  mutable syncOld: unit => unit,
}
and binding = {
  bindingId: int,
  mutable bindingRun: unit => unit,
  mutable bindingDeps: array<core>,
  mutable bindingDom: option<VanRsDom.node>,
}
and listener = {
  listenerId: int,
  mutable listenerRun: unit => unit,
  mutable listenerDeps: array<core>,
  mutable listenerDom: option<VanRsDom.node>,
}

type deps = {
  mutable getters: array<core>,
  mutable setters: array<core>,
}

type captured<'a> = {
  result: 'a,
  deps: deps,
}

type state<'a> = {
  core: core,
  mutable rawVal: 'a,
  mutable oldVal: 'a,
}

let nextId = ref(0)
let currentDeps: ref<option<deps>> = ref(None)
let changedCores: ref<array<core>> = ref([])
let isFlushScheduled = ref(false)
let statesToGc: ref<option<array<core>>> = ref(None)
let gcCycleInMs = 1000

let makeId = (): int => {
  nextId.contents = nextId.contents + 1
  nextId.contents
}

let hasCore = (items: array<core>, target: core): bool =>
  items->Array.some(item => item.id == target.id)

let hasBinding = (items: array<binding>, target: binding): bool =>
  items->Array.some(item => item.bindingId == target.bindingId)

let hasListener = (items: array<listener>, target: listener): bool =>
  items->Array.some(item => item.listenerId == target.listenerId)

let addUniqueCore = (items: array<core>, target: core): array<core> =>
  if hasCore(items, target) { items } else { [...items, target] }

let addUniqueCoreRef = (itemsRef: ref<array<core>>, target: core): unit => {
  itemsRef.contents = addUniqueCore(itemsRef.contents, target)
}

let depsWithoutSetters = (input: deps): array<core> =>
  input.getters->Belt.Array.keep(getter => !(input.setters->Array.some(setter => setter.id == getter.id)))

let withCapturedDeps = (f: unit => 'a): captured<'a> => {
  let deps = {getters: [], setters: []}
  let previousDeps = currentDeps.contents
  currentDeps.contents = Some(deps)
  let result = f()
  currentDeps.contents = previousDeps
  {result: result, deps: deps}
}

let removeBindingFromCore = (targetCore: core, bindingId: int): unit => {
  targetCore.bindings =
    targetCore.bindings->Belt.Array.keep(binding => binding.bindingId != bindingId)
}

let removeListenerFromCore = (targetCore: core, listenerId: int): unit => {
  targetCore.listeners =
    targetCore.listeners->Belt.Array.keep(listener => listener.listenerId != listenerId)
}

let addBindingToCore = (targetCore: core, targetBinding: binding): unit => {
  if !hasBinding(targetCore.bindings, targetBinding) {
    targetCore.bindings = [...targetCore.bindings, targetBinding]
  }
}

let addListenerToCore = (targetCore: core, targetListener: listener): unit => {
  if !hasListener(targetCore.listeners, targetListener) {
    targetCore.listeners = [...targetCore.listeners, targetListener]
  }
}

let keepConnectedBindings = (items: array<binding>): array<binding> =>
  items->Belt.Array.keep(item =>
    switch item.bindingDom {
    | Some(dom) => dom->VanRsDom.isConnected
    | None => true
    }
  )

let keepConnectedListeners = (items: array<listener>): array<listener> =>
  items->Belt.Array.keep(item =>
    switch item.listenerDom {
    | Some(dom) => dom->VanRsDom.isConnected
    | None => true
    }
  )

let runGc = (): unit => {
  switch statesToGc.contents {
  | None => ()
  | Some(cores) =>
    cores->Array.forEach(targetCore => {
      targetCore.bindings = keepConnectedBindings(targetCore.bindings)
      targetCore.listeners = keepConnectedListeners(targetCore.listeners)
    })
    statesToGc.contents = None
  }
}

let addStateToGc = (targetCore: core): unit => {
  switch statesToGc.contents {
  | None =>
    statesToGc.contents = Some([targetCore])
    ignore(VanRsDom.setTimeout(runGc, gcCycleInMs))
  | Some(cores) =>
    if !hasCore(cores, targetCore) {
      statesToGc.contents = Some([...cores, targetCore])
    }
  }
}

let collectListeners = (cores: array<core>): array<listener> => {
  let output = ref([])
  cores->Array.forEach(targetCore => {
    targetCore.listeners = keepConnectedListeners(targetCore.listeners)
    targetCore.listeners->Array.forEach(item => {
      if !hasListener(output.contents, item) {
        output.contents = [...output.contents, item]
      }
    })
  })
  output.contents
}

let collectBindings = (cores: array<core>): array<binding> => {
  let output = ref([])
  cores->Array.forEach(targetCore => {
    targetCore.bindings = keepConnectedBindings(targetCore.bindings)
    targetCore.bindings->Array.forEach(item => {
      if !hasBinding(output.contents, item) {
        output.contents = [...output.contents, item]
      }
    })
  })
  output.contents
}

let onlyChanged = (cores: array<core>): array<core> =>
  cores->Belt.Array.keep(targetCore => targetCore.hasChanged())

let rec flush = (): unit => {
  let changedAccumulated = ref([])

  let rec runDerived = (iteration: int): unit => {
    let changedNow = onlyChanged(changedCores.contents)
    changedCores.contents = []

    changedNow->Array.forEach(targetCore => addUniqueCoreRef(changedAccumulated, targetCore))

    if iteration < 100 && changedNow->Array.length > 0 {
      let listeners = collectListeners(changedNow)
      listeners->Array.forEach(listener => listener.listenerRun())
      runDerived(iteration + 1)
    }
  }

  runDerived(0)

  let bindings = collectBindings(changedAccumulated.contents)
  bindings->Array.forEach(binding => binding.bindingRun())

  changedAccumulated.contents->Array.forEach(targetCore => targetCore.syncOld())

  isFlushScheduled.contents = false

  if changedCores.contents->Array.length > 0 {
    scheduleFlush()
  }
}
and scheduleFlush = (): unit => {
  if !isFlushScheduled.contents {
    isFlushScheduled.contents = true
    VanRsDom.queueMicrotask(flush)
  }
}

let state = (initial: 'a): state<'a> => {
  let id = makeId()
  let rec stateValue: state<'a> = {
    core: coreValue,
    rawVal: initial,
    oldVal: initial,
  }
  and coreValue: core = {
    id: id,
    bindings: [],
    listeners: [],
    hasChanged: () => stateValue.rawVal !== stateValue.oldVal,
    syncOld: () => stateValue.oldVal = stateValue.rawVal,
  }
  stateValue
}

let get = (input: state<'a>): 'a => {
  switch currentDeps.contents {
  | Some(deps) => deps.getters = addUniqueCore(deps.getters, input.core)
  | None => ()
  }
  input.rawVal
}

let raw = (input: state<'a>): 'a => input.rawVal

let old = (input: state<'a>): 'a => {
  switch currentDeps.contents {
  | Some(deps) => deps.getters = addUniqueCore(deps.getters, input.core)
  | None => ()
  }
  input.oldVal
}

let set = (input: state<'a>, nextValue: 'a): unit => {
  switch currentDeps.contents {
  | Some(deps) => deps.setters = addUniqueCore(deps.setters, input.core)
  | None => ()
  }

  if input.rawVal !== nextValue {
    input.rawVal = nextValue

    let targetCore = input.core
    if targetCore.bindings->Array.length > 0 || targetCore.listeners->Array.length > 0 {
      changedCores.contents = addUniqueCore(changedCores.contents, targetCore)
      scheduleFlush()
    } else {
      input.oldVal = nextValue
    }
  }
}

let derive = (f: unit => 'a): state<'a> => {
  let firstRun = withCapturedDeps(f)
  let derivedState = state(firstRun.result)

  let listenerId = makeId()
  let rec derivedListener: listener = {
    listenerId: listenerId,
    listenerRun: () => {
      derivedListener.listenerDeps->Array.forEach(dep =>
        removeListenerFromCore(dep, derivedListener.listenerId)
      )

      let captured = withCapturedDeps(f)
      set(derivedState, captured.result)

      let nextDeps = depsWithoutSetters(captured.deps)
      derivedListener.listenerDeps = nextDeps
      nextDeps->Array.forEach(dep => {
        addStateToGc(dep)
        addListenerToCore(dep, derivedListener)
      })
    },
    listenerDeps: [],
    listenerDom: None,
  }

  let initialDeps = depsWithoutSetters(firstRun.deps)
  derivedListener.listenerDeps = initialDeps
  initialDeps->Array.forEach(dep => {
    addStateToGc(dep)
    addListenerToCore(dep, derivedListener)
  })

  derivedState
}

let watch = (~dom=?, f: unit => unit): unit => {
  let firstRun = withCapturedDeps(() => {
    f()
  })

  let listenerId = makeId()
  let rec sideEffectListener: listener = {
    listenerId: listenerId,
    listenerRun: () => {
      sideEffectListener.listenerDeps->Array.forEach(dep =>
        removeListenerFromCore(dep, sideEffectListener.listenerId)
      )

      let captured = withCapturedDeps(() => {
        f()
      })

      let nextDeps = depsWithoutSetters(captured.deps)
      sideEffectListener.listenerDeps = nextDeps
      nextDeps->Array.forEach(dep => {
        addStateToGc(dep)
        addListenerToCore(dep, sideEffectListener)
      })
    },
    listenerDeps: [],
    listenerDom: dom,
  }

  let initialDeps = depsWithoutSetters(firstRun.deps)
  sideEffectListener.listenerDeps = initialDeps
  initialDeps->Array.forEach(dep => {
    addStateToGc(dep)
    addListenerToCore(dep, sideEffectListener)
  })
}

let bindNode = (render: option<VanRsDom.node> => option<VanRsDom.node>): VanRsDom.node => {
  let firstRun = withCapturedDeps(() => render(None))
  let firstDom = switch firstRun.result {
  | Some(node) => node
  | None => VanRsDom.text("")
  }

  let bindingId = makeId()
  let rec domBinding: binding = {
    bindingId: bindingId,
    bindingRun: () => {
      domBinding.bindingDeps->Array.forEach(dep =>
        removeBindingFromCore(dep, domBinding.bindingId)
      )

      let captured = withCapturedDeps(() => render(domBinding.bindingDom))

      switch (domBinding.bindingDom, captured.result) {
      | (Some(previousDom), Some(nextDom)) =>
        if previousDom !== nextDom {
          previousDom->VanRsDom.replaceWith(nextDom)
        }
        domBinding.bindingDom = Some(nextDom)
      | (Some(previousDom), None) =>
        previousDom->VanRsDom.remove
        domBinding.bindingDom = None
      | (None, _) => ()
      }

      let nextDeps = switch domBinding.bindingDom {
      | Some(_) => depsWithoutSetters(captured.deps)
      | None => []
      }

      domBinding.bindingDeps = nextDeps
      nextDeps->Array.forEach(dep => {
        addStateToGc(dep)
        addBindingToCore(dep, domBinding)
      })
    },
    bindingDeps: [],
    bindingDom: Some(firstDom),
  }

  let initialDeps = depsWithoutSetters(firstRun.deps)
  domBinding.bindingDeps = initialDeps
  initialDeps->Array.forEach(dep => {
    addStateToGc(dep)
    addBindingToCore(dep, domBinding)
  })

  firstDom
}
