/* Phase 3+4: state<'a> is an alias for VanRsVan.stateT (the vanjs state type).
   All state/val/get/set/raw/old/derive delegate to VanRsVan externals.
   bindNode uses van.hydrate to establish reactive DOM bindings.
   watch uses van.derive (the ~dom GC tracking issue is separate). */
type state<'a> = VanRsVan.stateT

let state = (initial: 'a): state<'a> =>
  VanRsVan.state(VanRsVan.van, initial)

let get = (input: state<'a>): 'a => VanRsVan.val(input)

let raw = (input: state<'a>): 'a => VanRsVan.rawVal(input)

let old = (input: state<'a>): 'a => VanRsVan.oldVal(input)

let set = (input: state<'a>, nextValue: 'a): unit =>
  VanRsVan.setVal(input, nextValue)

let derive = (f: unit => 'a): state<'a> => VanRsVan.derive(VanRsVan.van, f)

/* watch and bindNode use van.derive as a dep-tracking listener.
   van.derive(f) returns a State<T> that re-runs f (via updateDoms) when any
   state.val accessed inside f changes. The fn's side effects (replaceWith,
   DOM updates) happen on each re-run. Consumers manage their own DOM via
   closures (e.g. previousNode ref + replaceWith); bindNode only triggers
   the callback when deps change and returns the initial node.

   NOTE: van.hydrate is NOT used here because it would do its own
   replaceWith (via internal update(placeholder, ...)), double-replacing
   nodes the consumer already manages. */

/* watch: re-run f on every dep change for its side effects. */
let watch = (~dom as _dom=?, f: unit => unit): unit => {
  let listener: state<unit> = VanRsVan.derive(VanRsVan.van, f)
  ignore(VanRsVan.val(listener))
}

/* bindNode: call render(None) once for the initial node, then set up a
   listener that re-calls render(Some(initial)) on every dep change so the
   consumer's closure can reconcile the DOM (replaceWith etc.). */
let bindNode = (render: option<VanRsDom.node> => option<VanRsDom.node>): VanRsDom.node => {
  let initialOpt = render(None)
  let initial = switch initialOpt {
  | Some(node) => node
  | None => VanRsDom.text("")
  }
  let listener: state<unit> = VanRsVan.derive(
    VanRsVan.van,
    (): unit => ignore(render(Some(initial))),
  )
  ignore(VanRsVan.val(listener))
  initial
}
