type child = VanRsElement.child
type prop = VanRsElement.prop

let make: (~props: array<prop>=?, string, array<child>) => child
let makeNs: (~namespaceUri: string, ~props: array<prop>=?, string, array<child>) => child

let div: (~props: array<prop>=?, array<child>) => child
let span: (~props: array<prop>=?, array<child>) => child
let p: (~props: array<prop>=?, array<child>) => child
let a: (~props: array<prop>=?, array<child>) => child
let button: (~props: array<prop>=?, array<child>) => child
let input: (~props: array<prop>=?) => child
let ul: (~props: array<prop>=?, array<child>) => child
let li: (~props: array<prop>=?, array<child>) => child
let h1: (~props: array<prop>=?, array<child>) => child
let h2: (~props: array<prop>=?, array<child>) => child
let h3: (~props: array<prop>=?, array<child>) => child
let h4: (~props: array<prop>=?, array<child>) => child
let h5: (~props: array<prop>=?, array<child>) => child
let h6: (~props: array<prop>=?, array<child>) => child
let section: (~props: array<prop>=?, array<child>) => child
let article: (~props: array<prop>=?, array<child>) => child
let header: (~props: array<prop>=?, array<child>) => child
let footer: (~props: array<prop>=?, array<child>) => child
let nav: (~props: array<prop>=?, array<child>) => child
let main: (~props: array<prop>=?, array<child>) => child
let form: (~props: array<prop>=?, array<child>) => child
let label: (~props: array<prop>=?, array<child>) => child
let textarea: (~props: array<prop>=?, array<child>) => child
let select: (~props: array<prop>=?, array<child>) => child
let option: (~props: array<prop>=?, array<child>) => child
let img: (~props: array<prop>=?) => child

let svg: (~props: array<prop>=?, array<child>) => child
let circle: (~props: array<prop>=?, array<child>) => child
let path: (~props: array<prop>=?, array<child>) => child
