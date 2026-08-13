@get external tagName: VanRsDom.element => string = "tagName"

@send @return(nullable)
external getAttribute: (VanRsDom.element, string) => option<string> = "getAttribute"

@get external childElementCount: VanRsDom.element => int = "childElementCount"

@get @return(nullable)
external firstElementChild: VanRsDom.element => option<VanRsDom.element> = "firstElementChild"

@get external textContentStr: VanRsDom.element => string = "textContent"

@send @return(nullable)
external querySelector: (VanRsDom.element, string) => option<VanRsDom.element> = "querySelector"

@get external namespaceUri: VanRsDom.element => option<string> = "namespaceURI"

type eventInit = {bubbles?: bool, cancelable?: bool}

@new external makeEvent: (string, eventInit) => VanRsDom.event = "Event"

@new external makeEventSimple: string => VanRsDom.event = "Event"

@send external dispatchEvent: (VanRsDom.element, VanRsDom.event) => bool = "dispatchEvent"

@send external click: VanRsDom.element => unit = "click"

@set external setInputValue: (VanRsDom.element, string) => unit = "value"

let dispatchInputEvent = (el: VanRsDom.element): unit => {
  let event: VanRsDom.event = makeEventSimple("change")
  ignore(dispatchEvent(el, event))
}

let makeContainer = (): VanRsDom.element => {
  let container = VanRsDom.element("div")
  let body = VanRsDom.body()
  VanRsDom.nodeOfElement(body)->VanRsDom.appendChild(VanRsDom.nodeOfElement(container))
  container
}

let removeContainer = (container: VanRsDom.element): unit => {
  VanRsDom.nodeOfElement(container)->VanRsDom.remove
}
