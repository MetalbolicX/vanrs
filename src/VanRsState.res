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

/* Fragment tracking is the key correctness fix for derived-with-children.

   The render fn may return a DocumentFragment (when the user writes
   `derived(() => items->Array.map(...)->VanRs.fragment)`). After the caller
   appendChild's the returned node, the DOM flattens the fragment: its
   CHILDREN move into the parent, and the fragment itself becomes empty
   and detached. A previous implementation stored the fragment ref as
   `previousNode` and checked `previousNode.isConnected` on every update —
   that guard was permanently false (a flattened fragment is detached),
   so `replaceWith` on the fragment never fired and the DOM never updated.

   The fix: treat the render result as an ARRAY of nodes that we track
   individually. When the render returns a fragment, snapshot its children
   (must be done BEFORE any insertion flattens it). For non-fragment nodes
   (text, element), the array is `[node]`. For `None`, the array is `[]`.

   The public signature still returns the original `initial` node so the
   caller's `appendChild` flattens fragments exactly as before; we only
   patch the DOM with the tracked nodes on reactive updates. */

/* nodeType constants — DocumentFragment is 11. */
let documentFragmentNodeType = 11

/* Snapshot the children of a node (typically a DocumentFragment) into an
   array, preserving order. Must be called BEFORE the fragment is appended
   to a parent, otherwise the fragment is already empty. */
let snapshotChildren = (node: VanRsDom.node): array<VanRsDom.node> => {
  let list = VanRsDom.childNodes(node)
  let len = VanRsDom.nodeListLength(list)
  let rec collect = (idx, acc) =>
    if idx < 0 {
      acc
    } else {
      switch VanRsDom.nodeListItem(list, idx) {
      | Some(child) => collect(idx - 1, Array.concat([child], acc))
      | None => collect(idx - 1, acc)
      }
    }
  collect(len - 1, [])
}

/* Normalize a render result into the array of nodes that actually end up
   in the DOM after the caller appends. Fragments contribute their children
   (taken at the moment render returns, so the fragment is still populated);
   non-fragment nodes contribute themselves; None contributes nothing. */
let normalizeRender = (opt: option<VanRsDom.node>): array<VanRsDom.node> =>
  switch opt {
  | None => []
  | Some(node) =>
    if VanRsDom.nodeType(node) === documentFragmentNodeType {
      snapshotChildren(node)
    } else {
      [node]
    }
  }

/* Empty-fragment render → use an empty text node as the anchor so
   `insertBefore` has a stable reference inside the parent. */
let anchorFor = (nodes: array<VanRsDom.node>): array<VanRsDom.node> =>
  if Array.length(nodes) === 0 {
    [VanRsDom.text("")]
  } else {
    nodes
  }

let bindNode = (render: option<VanRsDom.node> => option<VanRsDom.node>): VanRsDom.node => {
  let initialOpt = render(None)
  let initialNodes = anchorFor(normalizeRender(initialOpt))
  /* Return the original render result so callers' appendChild still flattens
     fragments as before (DOM moves children into the parent and leaves the
     fragment detached and empty). We track the normalized children separately
     for patching because the original container has been consumed by flatten. */
  let initial = switch initialOpt {
  | Some(node) => node
  | None =>
    switch initialNodes[0] {
    | Some(first) => first
    | None => VanRsDom.text("")
    }
  }
  /* previousNodes tracks the nodes currently mounted in the DOM. We must NOT
     refresh this on the first sync evaluation of the listener (it runs before
     the caller has had a chance to appendChild the initial node, so the
     render's fresh output is not yet connected). Refreshing then would make
     every subsequent update look at unconnected nodes.

     Strategy: the first sync evaluation is a no-op (skipped by the
     isConnected guard). Only run real patching logic once the old nodes are
     actually in the document — i.e. when state changes after mount.

     Invariant: previousNodes is ALWAYS non-empty (anchorFor guarantees this
     on initial; the update path also stores anchorFor(nextNodes) below).
     So Array.getUnsafe(oldNodes, 0) is safe. */
  let previousNodes: ref<array<VanRsDom.node>> = ref(initialNodes)
  let mounted: ref<bool> = ref(false)
  let listener: state<unit> = VanRsVan.derive(
    VanRsVan.van,
    (): unit => {
      let oldNodes = previousNodes.contents
      let anchor = Array.getUnsafe(oldNodes, 0)
      /* Always call render — even on the first sync eval — so that the
         render fn's reads of state.val get registered as dependencies of
         this listener. Without this, the listener body captures NO deps
         on the first run and never re-fires on subsequent state changes. */
      let nextNodes = normalizeRender(render(Some(anchor)))
      if !mounted.contents || !(anchor->VanRsDom.isConnected) {
        mounted := true
      } else {
        switch anchor->VanRsDom.parentNode {
        | Some(parent) =>
          /* Always store a non-empty array so the next iteration has a
             valid anchor. An empty render inserts an empty text node as
             the placeholder; this also preserves the invariant above. */
          let nextAnchored = anchorFor(nextNodes)
          Array.forEach(nextAnchored, n => parent->VanRsDom.insertBefore(n, anchor))
          Array.forEach(oldNodes, n => n->VanRsDom.remove)
          previousNodes.contents = nextAnchored
        | None => ()
        }
      }
    },
  )
  let _ = listener->VanRsVan.val
  initial
}
