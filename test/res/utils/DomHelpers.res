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

// Set input value on vanjs element (triggers reactive update) then dispatch input event
let setInputValue = (container: VanRsDom.element, selector: string, value: string): unit => {
  ignore(%raw(`(function(container, selector, value) {
    // Get the vanjs-wrapped element and set value through vanjs proxy
    var vanjsEls = container.querySelectorAll(selector);
    if (vanjsEls && vanjsEls.length > 0) {
      var el = vanjsEls[0];
      el.value = value;
    }
  })`)(container, selector, value))
}

@get external innerHTML: VanRsDom.element => string = "innerHTML"

// Dispatch input event using initEvent (older API that may bypass JSDOM validation)
let dispatchInputEvent = (container: VanRsDom.element, selector: string): unit => {
  ignore(%raw(`(function(container, selector) {
    var rawBody = document.body;
    var el = rawBody.querySelector(selector);
    if (el) {
      var event = document.createEvent("Event");
      event.initEvent("input", true, true);
      el.dispatchEvent(event);
    }
  })`)(container, selector))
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
