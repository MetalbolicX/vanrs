/* Phase 3+4: state<'a> is an alias for VanRsVan.stateT (the vanjs state type).
   All state/val/get/set/raw/old/derive delegate to VanRsVan externals.
   bindNode uses van.derive to establish reactive DOM bindings. */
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
   DOM updates) happen on each re-run.

   NOTE: van.derive's initial evaluation happens synchronously during setup.
   At that point the node returned by the render fn may not be connected to
   the document yet, so bindNode must not reconcile the DOM until the node
   is actually connected (isConnected). */

/* watch: re-run f on every dep change for its side effects.
   The ~dom argument is forwarded to van.derive so vanjs-core can garbage
   collect the listener when the dom is disconnected. */
let watch = (~dom: option<VanRsDom.node>=?, f: unit => unit): unit => {
  switch dom {
  | Some(domNode) =>
    let listener: state<unit> = VanRsVan.deriveWithDom(VanRsVan.van, f, None, domNode)
    let _ = listener->VanRsVan.val
    ()
  | None =>
    let listener: state<unit> = VanRsVan.derive(VanRsVan.van, f)
    let _ = listener->VanRsVan.val
    ()
  }
}

/* bindNode: call render(None) once for the initial node, then set up a
   listener that re-calls render(Some(previous)) on every dep change and
   reconciles the DOM:
   - Some(next)  -> replaceWith previous node (only when connected)
   - None        -> remove previous node (only when connected)
   The isConnected guard skips the synchronous initial evaluation, which
   runs before the returned node is appended to the document. */
let bindNode = (render: option<VanRsDom.node> => option<VanRsDom.node>): VanRsDom.node => {
  let initialOpt = render(None)
  let initial = switch initialOpt {
  | Some(node) => node
  | None => VanRsDom.text("")
  }
  let previousNode: ref<VanRsDom.node> = ref(initial)
  let listener: state<unit> = VanRsVan.derive(
    VanRsVan.van,
    (): unit =>
      switch render(Some(previousNode.contents)) {
      | Some(next) =>
        if previousNode.contents->VanRsDom.isConnected && previousNode.contents !== next {
          previousNode.contents->VanRsDom.replaceWith(next)
          previousNode.contents = next
        }
      | None =>
        if previousNode.contents->VanRsDom.isConnected {
          previousNode.contents->VanRsDom.remove
        }
      },
  )
  let _ = listener->VanRsVan.val
  initial
}
