type node = VanRsDom.node
type element = VanRsDom.element
type fragment = VanRsDom.fragment
type event = VanRsDom.event
type state<'a> = VanRsState.state<'a>
type child = VanRsElement.child
type prop = VanRsElement.prop

let state = VanRsState.state
let get = VanRsState.get
let set = VanRsState.set
let raw = VanRsState.raw
let old = VanRsState.old
let derive = VanRsState.derive
let watch = VanRsState.watch

let nodeById = VanRsDom.byId
let body = VanRsDom.body
let textNode = VanRsDom.text
let nodeOfElement = VanRsDom.nodeOfElement
let nodeOfFragment = VanRsDom.nodeOfFragment

let nullChild: child = VanRsElement.Null
let text = (value: string): child => VanRsElement.Text(value)
let int = (value: int): child => VanRsElement.Int(value)
let float = (value: float): child => VanRsElement.Float(value)
let bool = (value: bool): child => VanRsElement.Bool(value)
let node = (value: node): child => VanRsElement.Node(value)
let elementChild = (value: element): child => VanRsElement.Element(value)
let stateText = (value: state<string>): child => VanRsElement.StateText(value)
let stateInt = (value: state<int>): child => VanRsElement.StateInt(value)
let stateFloat = (value: state<float>): child => VanRsElement.StateFloat(value)
let stateBool = (value: state<bool>): child => VanRsElement.StateBool(value)
let derived = (render: unit => child): child => VanRsElement.Derived(render)
let stateful = (render: option<node> => option<node>): child => VanRsElement.Stateful(render)
let fragment = (children: array<child>): child => VanRsElement.Fragment(children)

let attr = (name: string, value: string): prop => VanRsElement.Attr(name, value)
let boolAttr = (name: string, value: bool): prop => VanRsElement.BoolAttr(name, value)
let intAttr = (name: string, value: int): prop => VanRsElement.IntAttr(name, value)
let floatAttr = (name: string, value: float): prop => VanRsElement.FloatAttr(name, value)
let on = (eventName: string, handler: event => unit): prop => VanRsElement.On(eventName, handler)
let stateAttr = (name: string, value: state<string>): prop => VanRsElement.StateAttr(name, value)
let stateBoolAttr = (name: string, value: state<bool>): prop => VanRsElement.StateBoolAttr(name, value)
let stateIntAttr = (name: string, value: state<int>): prop => VanRsElement.StateIntAttr(name, value)
let stateFloatAttr = (name: string, value: state<float>): prop => VanRsElement.StateFloatAttr(name, value)
let stateOn = (eventName: string, handlerState: state<event => unit>): prop =>
  VanRsElement.StateOn(eventName, handlerState)
let derivedAttr = (name: string, deriveValue: unit => string): prop =>
  VanRsElement.DerivedAttr(name, deriveValue)
let derivedBoolAttr = (name: string, deriveValue: unit => bool): prop =>
  VanRsElement.DerivedBoolAttr(name, deriveValue)
let derivedIntAttr = (name: string, deriveValue: unit => int): prop =>
  VanRsElement.DerivedIntAttr(name, deriveValue)
let derivedFloatAttr = (name: string, deriveValue: unit => float): prop =>
  VanRsElement.DerivedFloatAttr(name, deriveValue)
let derivedOn = (eventName: string, deriveHandler: unit => event => unit): prop =>
  VanRsElement.DerivedOn(eventName, deriveHandler)
let is = (customElementTag: string): prop => VanRsElement.Is(customElementTag)

let element = VanRsElement.element
let add = VanRsElement.add
let addToNode = VanRsElement.addToNode
let hydrate = VanRsElement.hydrate

let make = VanRsTags.make
let makeNs = VanRsTags.makeNs
let tagsNs = VanRsTags.tagsNs

let div = VanRsTags.div
let span = VanRsTags.span
let p = VanRsTags.p
let a = VanRsTags.a
let button = VanRsTags.button
let input = VanRsTags.input
let ul = VanRsTags.ul
let li = VanRsTags.li
let h1 = VanRsTags.h1
let h2 = VanRsTags.h2
let h3 = VanRsTags.h3
let h4 = VanRsTags.h4
let h5 = VanRsTags.h5
let h6 = VanRsTags.h6
let section = VanRsTags.section
let article = VanRsTags.article
let header = VanRsTags.header
let footer = VanRsTags.footer
let nav = VanRsTags.nav
let main = VanRsTags.main
let form = VanRsTags.form
let label = VanRsTags.label
let textarea = VanRsTags.textarea
let select = VanRsTags.select
let option = VanRsTags.option
let img = VanRsTags.img

let svg = VanRsTags.svg
let circle = VanRsTags.circle
let path = VanRsTags.path

let safeUrl = VanRsSecure.safeUrl

module Jsx = VanRsJsx
