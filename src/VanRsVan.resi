/**
 * L0 FFI seam — VanRsVan.resi
 *
 * Raw externals for vanjs-core v1.6.1 default export.
 * No logic, no wrappers — pure binding surface.
 */

/* Abstract types */
type van
type stateT
type tags
type tagFunc

/* van object */
@module("vanjs-core") external van: van = "default"

/* state — uses @send to call van.state */
@send external state: (van, 'a) => stateT = "state"

/* val property — getter and setter */
@get external val: stateT => 'a = "val"
@set external setVal: (stateT, 'a) => unit = "val"

/* rawVal and oldVal — readonly properties */
@get external rawVal: stateT => 'a = "rawVal"
@get external oldVal: stateT => 'a = "oldVal"

/* derive */
@send external derive: (van, () => 'a) => stateT = "derive"
@send external deriveWithDom: (van, () => 'a, option<stateT>, VanRsDom.node) => stateT = "derive"

/* add */
@send external add: (van, VanRsDom.element, VanRsDom.node) => VanRsDom.element = "add"
@send external addNode: (van, VanRsDom.node, VanRsDom.node) => VanRsDom.node = "add"

/* tags — both the static object and the namespace function */
@get external tags: van => tags = "tags"
@send external tagsNs: (van, string) => tags = "tags"

/* Individual tag functions */
@get external tagsDiv: tags => tagFunc = "div"
@get external tagsSpan: tags => tagFunc = "span"
@get external tagsButton: tags => tagFunc = "button"
@get external tagsUl: tags => tagFunc = "ul"
@get external tagsLi: tags => tagFunc = "li"

/* hydrate */
@send external hydrate: (van, VanRsDom.node, VanRsDom.node => VanRsDom.node) => VanRsDom.node = "hydrate"
