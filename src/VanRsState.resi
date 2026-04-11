type state<'a>

let state: 'a => state<'a>
let get: state<'a> => 'a
let set: (state<'a>, 'a) => unit
let raw: state<'a> => 'a
let old: state<'a> => 'a

let derive: (unit => 'a) => state<'a>
let watch: (~dom: VanRsDom.node=?, unit => unit) => unit
let bindNode: (option<VanRsDom.node> => option<VanRsDom.node>) => VanRsDom.node
