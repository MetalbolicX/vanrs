/**
 * L0 FFI seam — VanRsVan.res
 *
 * Raw FFI externals targeting vanjs-core v1.6.1.
 * Every external maps to exactly one vanjs export.
 * No logic, no wrappers. Compile-time unchecked — runtime tests only.
 */

/* ===========================================================================
   Abstract types
   =========================================================================== */

type van
type stateT
type tags
type tagFunc

/* ===========================================================================
   van object — default export from vanjs-core
   Using "default" as import path, then accessing properties via @get/@send
   =========================================================================== */

@module("vanjs-core") external van: van = "default"

/* ===========================================================================
   state — single function: state(initVal?) where no-arg gives undefined
   =========================================================================== */

@send external state: (van, 'a) => stateT = "state"

/* ===========================================================================
   val property — getter + setter on State<T>
   =========================================================================== */

@get external val: stateT => 'a = "val"
@set external setVal: (stateT, 'a) => unit = "val"

/* ===========================================================================
   rawVal and oldVal — readonly properties on State<T>
   =========================================================================== */

@get external rawVal: stateT => 'a = "rawVal"
@get external oldVal: stateT => 'a = "oldVal"

/* ===========================================================================
   derive — (f: () => T) => State<T>
   =========================================================================== */

@send external derive: (van, () => 'a) => stateT = "derive"
@send external deriveWithDom: (van, () => 'a, option<stateT>, VanRsDom.node) => stateT = "derive"

/* ===========================================================================
   add — (dom: Element, child: ChildDom) => Element
   =========================================================================== */

@send external add: (van, VanRsDom.element, VanRsDom.node) => VanRsDom.element = "add"
@send external addNode: (van, VanRsDom.node, VanRsDom.node) => VanRsDom.node = "add"

/* ===========================================================================
   tags — Tags & ((namespaceURI: string) => Tags)
   =========================================================================== */

@get external tags: van => tags = "tags"
@send external tagsNs: (van, string) => tags = "tags"

@get external tagsDiv: tags => tagFunc = "div"
@get external tagsSpan: tags => tagFunc = "span"
@get external tagsButton: tags => tagFunc = "button"
@get external tagsUl: tags => tagFunc = "ul"
@get external tagsLi: tags => tagFunc = "li"

/* ===========================================================================
   hydrate
   =========================================================================== */

@send external hydrate: (van, VanRsDom.node, VanRsDom.node => VanRsDom.node) => VanRsDom.node = "hydrate"
