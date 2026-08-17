type document
type node
type element
type textNode
type fragment
type event

@val external document: document = "document"

@send external createElement: (document, string) => element = "createElement"
@send external createElementNs: (document, string, string) => element = "createElementNS"
@send external createTextNode: (document, string) => textNode = "createTextNode"
@send external createDocumentFragment: document => fragment = "createDocumentFragment"
@send @return(nullable)
external getElementById: (document, string) => option<element> = "getElementById"
@get external bodyElement: document => element = "body"

external nodeOfElement: element => node = "%identity"
external nodeOfText: textNode => node = "%identity"
external nodeOfFragment: fragment => node = "%identity"
external elementOfNode: node => element = "%identity"

@send external appendChild: (node, node) => unit = "appendChild"
@send external replaceWith: (node, node) => unit = "replaceWith"
@send external remove: node => unit = "remove"
@get external isConnected: node => bool = "isConnected"
@get @return(nullable) external parentNode: node => option<node> = "parentNode"
@send external insertBefore: (node, node, node) => unit = "insertBefore"

type nodeList
@get external childNodes: node => nodeList = "childNodes"
@get external nodeListLength: nodeList => int = "length"
@send @return(nullable) external nodeListItem: (nodeList, int) => option<node> = "item"
@get external nodeType: node => int = "nodeType"
@get @return(nullable) external textContent: node => option<string> = "textContent"
@set external setNodeValue: (node, string) => unit = "nodeValue"

@send external setAttribute: (element, string, string) => unit = "setAttribute"
@send external removeAttribute: (element, string) => unit = "removeAttribute"
@send external addEventListener: (element, string, event => unit) => unit = "addEventListener"
@send external removeEventListener: (element, string, event => unit) => unit = "removeEventListener"

/* Store a reactive state on a node to keep it alive for the node's lifetime.
   Uses a JS property _vanRsWatcher to hold the state reference. */
@set external setWatcher: (node, 'a) => unit = "_vanRsWatcher"
@get external getWatcher: (node) => option<'a> = "_vanRsWatcher"

@val external queueMicrotask: (unit => unit) => unit = "queueMicrotask"
@val external setTimeout: (unit => unit, int) => int = "setTimeout"

let text = (value: string): node => document->createTextNode(value)->nodeOfText

let element = (tagName: string): element => document->createElement(tagName)

let elementNs = (~namespaceUri: string, tagName: string): element =>
  document->createElementNs(namespaceUri, tagName)

let fragment = (): node => document->createDocumentFragment->nodeOfFragment

let byId = (id: string): option<element> => document->getElementById(id)

let body = (): element => document->bodyElement
