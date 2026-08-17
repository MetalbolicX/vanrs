// node_modules/.pnpm/@rescript+runtime@12.3.0/node_modules/@rescript/runtime/lib/es6/Primitive_option.js
function some(x) {
  if (x === void 0) {
    return {
      BS_PRIVATE_NESTED_SOME_NONE: 0
    };
  } else if (x !== null && x.BS_PRIVATE_NESTED_SOME_NONE !== void 0) {
    return {
      BS_PRIVATE_NESTED_SOME_NONE: x.BS_PRIVATE_NESTED_SOME_NONE + 1 | 0
    };
  } else {
    return x;
  }
}
function fromNullable(x) {
  if (x == null) {
    return;
  } else {
    return some(x);
  }
}
function valFromOption(x) {
  if (x === null || x.BS_PRIVATE_NESTED_SOME_NONE === void 0) {
    return x;
  }
  let depth = x.BS_PRIVATE_NESTED_SOME_NONE;
  if (depth === 0) {
    return;
  } else {
    return {
      BS_PRIVATE_NESTED_SOME_NONE: depth - 1 | 0
    };
  }
}

// src/VanRsDom.res.mjs
function text(value) {
  return document.createTextNode(value);
}
function element(tagName) {
  return document.createElement(tagName);
}
function elementNs(namespaceUri, tagName) {
  return document.createElementNS(namespaceUri, tagName);
}
function fragment() {
  return document.createDocumentFragment();
}
function byId(id) {
  return fromNullable(document.getElementById(id));
}

// node_modules/.pnpm/vanjs-core@1.6.1/node_modules/vanjs-core/src/van.js
var protoOf = Object.getPrototypeOf;
var changedStates;
var derivedStates;
var curDeps;
var curNewDerives;
var alwaysConnectedDom = {
  isConnected: 1
};
var gcCycleInMs = 1e3;
var statesToGc;
var propSetterCache = {};
var objProto = protoOf(alwaysConnectedDom);
var funcProto = protoOf(protoOf);
var _undefined;
var addAndScheduleOnFirst = (set3, s, f, waitMs) => (set3 ?? (waitMs ? setTimeout(f, waitMs) : queueMicrotask(f), /* @__PURE__ */ new Set())).add(s);
var runAndCaptureDeps = (f, deps, arg) => {
  let prevDeps = curDeps;
  curDeps = deps;
  try {
    return f(arg);
  } catch (e) {
    console.error(e);
    return arg;
  } finally {
    curDeps = prevDeps;
  }
};
var keepConnected = (l) => l.filter((b) => b._dom?.isConnected);
var addStatesToGc = (d) => statesToGc = addAndScheduleOnFirst(statesToGc, d, () => {
  for (let s of statesToGc) s._bindings = keepConnected(s._bindings), s._listeners = keepConnected(s._listeners);
  statesToGc = _undefined;
}, gcCycleInMs);
var stateProto = {
  get val() {
    curDeps?._getters?.add(this);
    return this.rawVal;
  },
  get oldVal() {
    curDeps?._getters?.add(this);
    return this._oldVal;
  },
  set val(v) {
    curDeps?._setters?.add(this);
    if (v !== this.rawVal) {
      this.rawVal = v;
      this._bindings.length + this._listeners.length ? (derivedStates?.add(this), changedStates = addAndScheduleOnFirst(changedStates, this, updateDoms)) : this._oldVal = v;
    }
  }
};
var state = (initVal) => ({
  __proto__: stateProto,
  rawVal: initVal,
  _oldVal: initVal,
  _bindings: [],
  _listeners: []
});
var bind = (f, dom) => {
  let deps = {
    _getters: /* @__PURE__ */ new Set(),
    _setters: /* @__PURE__ */ new Set()
  }, binding = {
    f
  }, prevNewDerives = curNewDerives;
  curNewDerives = [];
  let newDom = runAndCaptureDeps(f, deps, dom);
  newDom = (newDom ?? document).nodeType ? newDom : new Text(newDom);
  for (let d of deps._getters) deps._setters.has(d) || (addStatesToGc(d), d._bindings.push(binding));
  for (let l of curNewDerives) l._dom = newDom;
  curNewDerives = prevNewDerives;
  return binding._dom = newDom;
};
var derive = (f, s = state(), dom) => {
  let deps = {
    _getters: /* @__PURE__ */ new Set(),
    _setters: /* @__PURE__ */ new Set()
  }, listener = {
    f,
    s
  };
  listener._dom = dom ?? curNewDerives?.push(listener) ?? alwaysConnectedDom;
  s.val = runAndCaptureDeps(f, deps, s.rawVal);
  for (let d of deps._getters) deps._setters.has(d) || (addStatesToGc(d), d._listeners.push(listener));
  return s;
};
var add = (dom, ...children) => {
  for (let c2 of children.flat(Infinity)) {
    let protoOfC = protoOf(c2 ?? 0);
    let child = protoOfC === stateProto ? bind(() => c2.val) : protoOfC === funcProto ? bind(c2) : c2;
    child != _undefined && dom.append(child);
  }
  return dom;
};
var tag = (ns, name, ...args) => {
  let [{ is, ...props }, ...children] = protoOf(args[0] ?? 0) === objProto ? args : [
    {},
    ...args
  ];
  let dom = ns ? document.createElementNS(ns, name, {
    is
  }) : document.createElement(name, {
    is
  });
  for (let [k, v] of Object.entries(props)) {
    let getPropDescriptor = (proto) => proto && (Object.getOwnPropertyDescriptor(proto, k) ?? getPropDescriptor(protoOf(proto)));
    let propSetter = !ns && !is && !name.includes("-") ? propSetterCache[name + "," + k] ??= getPropDescriptor(protoOf(dom))?.set ?? 0 : getPropDescriptor(protoOf(dom))?.set;
    let isEvent = k.startsWith("on");
    let setter = isEvent ? (v2, oldV) => {
      let event = k.slice(2);
      dom.removeEventListener(event, oldV);
      dom.addEventListener(event, v2);
    } : propSetter ? propSetter.bind(dom) : dom.setAttribute.bind(dom, k);
    let protoOfV = protoOf(v ?? 0);
    isEvent || protoOfV === funcProto && (v = derive(v), protoOfV = stateProto);
    protoOfV === stateProto ? bind(() => (setter(v.val, v._oldVal), dom)) : setter(v);
  }
  return add(dom, children);
};
var handler = (ns) => ({
  get: (_, name) => tag.bind(_undefined, ns, name)
});
var update = (dom, newDom) => newDom ? newDom !== dom && dom.replaceWith(newDom) : dom.remove();
var updateDoms = () => {
  let iterationsLeft = 100, derivedStatesArray = [
    ...changedStates
  ].filter((s) => s.rawVal !== s._oldVal);
  do {
    derivedStates = /* @__PURE__ */ new Set();
    for (let l of new Set(derivedStatesArray.flatMap((s) => s._listeners = keepConnected(s._listeners)))) derive(l.f, l.s, l._dom), l._dom = _undefined;
  } while (--iterationsLeft && (derivedStatesArray = [
    ...derivedStates
  ]).length);
  let changedStatesArray = [
    ...changedStates
  ].filter((s) => s.rawVal !== s._oldVal);
  changedStates = _undefined;
  for (let b of new Set(changedStatesArray.flatMap((s) => s._bindings = keepConnected(s._bindings)))) update(b._dom, bind(b.f, b._dom)), b._dom = _undefined;
  for (let s of changedStatesArray) s._oldVal = s.rawVal;
};
var van_default = {
  tags: new Proxy((ns) => new Proxy(tag, handler(ns)), handler()),
  hydrate: (dom, f) => update(dom, bind(f, dom)),
  add,
  state,
  derive
};

// src/VanRsState.res.mjs
function state2(initial) {
  return van_default.state(initial);
}
function get(input2) {
  return input2.val;
}
function raw(input2) {
  return input2.rawVal;
}
function set(input2, nextValue) {
  input2.val = nextValue;
}
function derive2(f) {
  return van_default.derive(f);
}
function watch(dom, f) {
  if (dom !== void 0) {
    van_default.derive(f, void 0, valFromOption(dom));
    return;
  }
  van_default.derive(f);
}
function normalizeRender(opt) {
  if (opt === void 0) {
    return [];
  }
  let node2 = valFromOption(opt);
  if (node2.nodeType === 11) {
    let list = node2.childNodes;
    let len = list.length;
    let _idx = len - 1 | 0;
    let _acc = [];
    while (true) {
      let acc = _acc;
      let idx = _idx;
      if (idx < 0) {
        return acc;
      }
      let child = list.item(idx);
      if (child == null) {
        _idx = idx - 1 | 0;
        continue;
      }
      _acc = [
        child
      ].concat(acc);
      _idx = idx - 1 | 0;
      continue;
    }
    ;
  } else {
    return [
      node2
    ];
  }
}
function anchorFor(nodes) {
  if (nodes.length === 0) {
    return [
      text("")
    ];
  } else {
    return nodes;
  }
}
function bindNode(render) {
  let initialOpt = render(void 0);
  let initialNodes = anchorFor(normalizeRender(initialOpt));
  let initial;
  if (initialOpt !== void 0) {
    initial = valFromOption(initialOpt);
  } else {
    let first = initialNodes[0];
    initial = first !== void 0 ? valFromOption(first) : text("");
  }
  let previousNodes = {
    contents: initialNodes
  };
  let mounted = {
    contents: false
  };
  van_default.derive(() => {
    let oldNodes = previousNodes.contents;
    let anchor = oldNodes[0];
    let nextNodes = normalizeRender(render(some(anchor)));
    if (!mounted.contents || !anchor.isConnected) {
      mounted.contents = true;
      return;
    }
    let parent = anchor.parentNode;
    if (parent == null) {
      return;
    }
    let nextAnchored = anchorFor(nextNodes);
    nextAnchored.forEach((n) => {
      parent.insertBefore(n, anchor);
    });
    oldNodes.forEach((n) => {
      n.remove();
    });
    previousNodes.contents = nextAnchored;
  });
  return initial;
}

// src/VanRsElement.res.mjs
function setBoolAttribute(dom, name, value) {
  if (value) {
    dom.setAttribute(name, "");
  } else {
    dom.removeAttribute(name);
  }
}
function setStringAttribute(dom, name, value) {
  dom.setAttribute(name, value);
}
function childToNode(value) {
  if (typeof value !== "object") {
    return;
  }
  switch (value.TAG) {
    case "Text":
      return some(text(value._0));
    case "Int":
    case "Float":
      return some(text(value._0.toString()));
    case "Bool":
      return some(text(value._0 ? "true" : "false"));
    case "Node":
    case "Element":
      return some(value._0);
    case "StateText":
      let stateValue = value._0;
      let domNode = text(get(stateValue));
      let watcher = watch(void 0, () => {
        domNode.nodeValue = get(stateValue);
      });
      domNode._vanRsWatcher = watcher;
      return some(domNode);
    case "StateInt":
      let stateValue$1 = value._0;
      let domNode$1 = text(get(stateValue$1).toString());
      let watcher$1 = watch(void 0, () => {
        domNode$1.nodeValue = get(stateValue$1).toString();
      });
      domNode$1._vanRsWatcher = watcher$1;
      return some(domNode$1);
    case "StateFloat":
      let stateValue$2 = value._0;
      let domNode$2 = text(get(stateValue$2).toString());
      let watcher$2 = watch(void 0, () => {
        domNode$2.nodeValue = get(stateValue$2).toString();
      });
      domNode$2._vanRsWatcher = watcher$2;
      return some(domNode$2);
    case "StateBool":
      let stateValue$3 = value._0;
      let value$1 = get(stateValue$3);
      let domNode$3 = text(value$1 ? "true" : "false");
      let watcher$3 = watch(void 0, () => {
        let value2 = get(stateValue$3);
        domNode$3.nodeValue = value2 ? "true" : "false";
      });
      domNode$3._vanRsWatcher = watcher$3;
      return some(domNode$3);
    case "Derived":
      let render = value._0;
      return some(bindNode((_previous) => childToNode(render())));
    case "Stateful":
      return some(bindNode(value._0));
    case "Fragment":
      let fragment3 = fragment();
      value._0.forEach((child) => {
        let node2 = childToNode(child);
        if (node2 !== void 0) {
          fragment3.appendChild(valFromOption(node2));
          return;
        }
      });
      return some(fragment3);
  }
}
function addChild(parent, nextChild) {
  let node2 = childToNode(nextChild);
  if (node2 !== void 0) {
    parent.appendChild(valFromOption(node2));
    return;
  }
}
function element2(namespaceUri, tagName, propsOpt, children) {
  let props = propsOpt !== void 0 ? propsOpt : [];
  let dom = namespaceUri !== void 0 ? elementNs(namespaceUri, tagName) : element(tagName);
  props.forEach((property) => {
    switch (property.TAG) {
      case "Attr":
        return setStringAttribute(dom, property._0, property._1);
      case "BoolAttr":
        return setBoolAttribute(dom, property._0, property._1);
      case "IntAttr":
      case "FloatAttr":
        return setStringAttribute(dom, property._0, property._1.toString());
      case "On":
        dom.addEventListener(property._0, property._1);
        return;
      case "StateAttr":
        let stateValue = property._1;
        let name = property._0;
        let watcher = watch(void 0, () => setStringAttribute(dom, name, get(stateValue)));
        dom._vanRsWatcher = watcher;
        return;
      case "StateBoolAttr":
        let stateValue$1 = property._1;
        let name$1 = property._0;
        let watcher$1 = watch(void 0, () => setBoolAttribute(dom, name$1, get(stateValue$1)));
        dom._vanRsWatcher = watcher$1;
        return;
      case "StateIntAttr":
        let stateValue$2 = property._1;
        let name$2 = property._0;
        let watcher$2 = watch(void 0, () => setStringAttribute(dom, name$2, get(stateValue$2).toString()));
        dom._vanRsWatcher = watcher$2;
        return;
      case "StateFloatAttr":
        let stateValue$3 = property._1;
        let name$3 = property._0;
        let watcher$3 = watch(void 0, () => setStringAttribute(dom, name$3, get(stateValue$3).toString()));
        dom._vanRsWatcher = watcher$3;
        return;
      case "StateOn":
        let stateValue$4 = property._1;
        let eventName2 = property._0;
        let previousHandler = {
          contents: void 0
        };
        let watcher$4 = watch(void 0, () => {
          let nextHandler = get(stateValue$4);
          let handler2 = previousHandler.contents;
          if (handler2 !== void 0) {
            dom.removeEventListener(eventName2, handler2);
          }
          dom.addEventListener(eventName2, nextHandler);
          previousHandler.contents = nextHandler;
        });
        dom._vanRsWatcher = watcher$4;
        return;
      case "DerivedAttr":
        let deriveValue = property._1;
        let name$4 = property._0;
        let watcher$5 = watch(void 0, () => setStringAttribute(dom, name$4, deriveValue()));
        dom._vanRsWatcher = watcher$5;
        return;
      case "DerivedBoolAttr":
        let deriveValue$1 = property._1;
        let name$5 = property._0;
        let watcher$6 = watch(void 0, () => setBoolAttribute(dom, name$5, deriveValue$1()));
        dom._vanRsWatcher = watcher$6;
        return;
      case "DerivedIntAttr":
        let deriveValue$2 = property._1;
        let name$6 = property._0;
        let watcher$7 = watch(void 0, () => setStringAttribute(dom, name$6, deriveValue$2().toString()));
        dom._vanRsWatcher = watcher$7;
        return;
      case "DerivedFloatAttr":
        let deriveValue$3 = property._1;
        let name$7 = property._0;
        let watcher$8 = watch(void 0, () => setStringAttribute(dom, name$7, deriveValue$3().toString()));
        dom._vanRsWatcher = watcher$8;
        return;
      case "DerivedOn":
        let deriveValue$4 = property._1;
        let eventName$1 = property._0;
        let previousHandler$1 = {
          contents: void 0
        };
        let watcher$9 = watch(void 0, () => {
          let nextHandler = deriveValue$4();
          let handler2 = previousHandler$1.contents;
          if (handler2 !== void 0) {
            dom.removeEventListener(eventName$1, handler2);
          }
          dom.addEventListener(eventName$1, nextHandler);
          previousHandler$1.contents = nextHandler;
        });
        dom._vanRsWatcher = watcher$9;
        return;
      case "Is":
        return setStringAttribute(dom, "is", property._0);
    }
  });
  children.forEach((child) => addChild(dom, child));
  return {
    TAG: "Element",
    _0: dom
  };
}
function add2(parent, children) {
  children.forEach((child) => addChild(parent, child));
  return parent;
}

// src/VanRsTags.res.mjs
function make(propsOpt, tagName, children) {
  let props = propsOpt !== void 0 ? propsOpt : [];
  return element2(void 0, tagName, props, children);
}
function makeNs(namespaceUri, propsOpt, tagName, children) {
  let props = propsOpt !== void 0 ? propsOpt : [];
  return element2(namespaceUri, tagName, props, children);
}

// src/VanRs.res.mjs
function text2(value) {
  return {
    TAG: "Text",
    _0: value
  };
}
function int(value) {
  return {
    TAG: "Int",
    _0: value
  };
}
function float(value) {
  return {
    TAG: "Float",
    _0: value
  };
}
function bool(value) {
  return {
    TAG: "Bool",
    _0: value
  };
}
function node(value) {
  return {
    TAG: "Node",
    _0: value
  };
}
function stateText(value) {
  return {
    TAG: "StateText",
    _0: value
  };
}
function stateInt(value) {
  return {
    TAG: "StateInt",
    _0: value
  };
}
function stateFloat(value) {
  return {
    TAG: "StateFloat",
    _0: value
  };
}
function stateBool(value) {
  return {
    TAG: "StateBool",
    _0: value
  };
}
function derived(render) {
  return {
    TAG: "Derived",
    _0: render
  };
}
function fragment2(children) {
  return {
    TAG: "Fragment",
    _0: children
  };
}
function attr(name, value) {
  return {
    TAG: "Attr",
    _0: name,
    _1: value
  };
}
function boolAttr(name, value) {
  return {
    TAG: "BoolAttr",
    _0: name,
    _1: value
  };
}
function intAttr(name, value) {
  return {
    TAG: "IntAttr",
    _0: name,
    _1: value
  };
}
function floatAttr(name, value) {
  return {
    TAG: "FloatAttr",
    _0: name,
    _1: value
  };
}
function on(eventName2, handler2) {
  return {
    TAG: "On",
    _0: eventName2,
    _1: handler2
  };
}
function stateAttr(name, value) {
  return {
    TAG: "StateAttr",
    _0: name,
    _1: value
  };
}
function stateBoolAttr(name, value) {
  return {
    TAG: "StateBoolAttr",
    _0: name,
    _1: value
  };
}
function stateIntAttr(name, value) {
  return {
    TAG: "StateIntAttr",
    _0: name,
    _1: value
  };
}
function stateFloatAttr(name, value) {
  return {
    TAG: "StateFloatAttr",
    _0: name,
    _1: value
  };
}
function stateOn(eventName2, handlerState) {
  return {
    TAG: "StateOn",
    _0: eventName2,
    _1: handlerState
  };
}
function derivedAttr(name, deriveValue) {
  return {
    TAG: "DerivedAttr",
    _0: name,
    _1: deriveValue
  };
}
function derivedBoolAttr(name, deriveValue) {
  return {
    TAG: "DerivedBoolAttr",
    _0: name,
    _1: deriveValue
  };
}
function derivedIntAttr(name, deriveValue) {
  return {
    TAG: "DerivedIntAttr",
    _0: name,
    _1: deriveValue
  };
}
function derivedFloatAttr(name, deriveValue) {
  return {
    TAG: "DerivedFloatAttr",
    _0: name,
    _1: deriveValue
  };
}
var state3 = state2;
var get2 = get;
var set2 = set;
var raw2 = raw;
var derive3 = derive2;
var nodeById = byId;
var nullChild = "Null";
var add3 = add2;
var make2 = make;
var makeNs2 = makeNs;

// src/VanRsJsxRuntime.mjs
var SVG_NS = "http://www.w3.org/2000/svg";
var MATHML_NS = "http://www.w3.org/1998/Math/MathML";
var SVG_TAGS = /* @__PURE__ */ new Set([
  "altGlyph",
  "altGlyphDef",
  "altGlyphItem",
  "animate",
  "animateMotion",
  "animateTransform",
  "circle",
  "clipPath",
  "colorProfile",
  "cursor",
  "defs",
  "desc",
  "discard",
  "ellipse",
  "feBlend",
  "feColorMatrix",
  "feComponentTransfer",
  "feComposite",
  "feConvolveMatrix",
  "feDiffuseLighting",
  "feDisplacementMap",
  "feDistantLight",
  "feDropShadow",
  "feFlood",
  "feFuncA",
  "feFuncB",
  "feFuncG",
  "feFuncR",
  "feGaussianBlur",
  "feImage",
  "feMerge",
  "feMergeNode",
  "feMorphology",
  "feOffset",
  "fePointLight",
  "feSpecularLighting",
  "feSpotLight",
  "feTile",
  "feTurbulence",
  "filter",
  "font",
  "foreignObject",
  "g",
  "glyph",
  "glyphRef",
  "hatch",
  "hatchpath",
  "hkern",
  "image",
  "line",
  "linearGradient",
  "marker",
  "mask",
  "mesh",
  "meshgradient",
  "meshpatch",
  "meshrow",
  "metadata",
  "mpath",
  "path",
  "pattern",
  "polygon",
  "polyline",
  "radialGradient",
  "rect",
  "set",
  "stop",
  "switch",
  "symbol",
  "text",
  "textPath",
  "tref",
  "tspan",
  "unknown",
  "use",
  "view",
  "vkern",
  "svg"
]);
var MATHML_TAGS = /* @__PURE__ */ new Set([
  "math",
  "mi",
  "mn",
  "mo",
  "ms",
  "mtext",
  "mfrac",
  "mrow",
  "msqrt",
  "mroot",
  "msub",
  "msup",
  "msubsup",
  "munder",
  "mover",
  "munderover",
  "mmultiscripts",
  "mprescripts",
  "none",
  "mtable",
  "mtr",
  "mlabeledtr",
  "mtd",
  "maction",
  "menclose",
  "merror",
  "mpadded",
  "mphantom",
  "mstyle",
  "semantics",
  "annotation",
  "annotation-xml"
]);
var isState = (value) => value !== null && typeof value === "object" && /* val is defined on the prototype for both state and derived state */
Object.getPrototypeOf(value) !== null && Object.getOwnPropertyDescriptor(Object.getPrototypeOf(value), "val") !== void 0 && typeof value.rawVal !== "undefined" && typeof value.oldVal !== "undefined";
var isChild = (value) => value !== null && typeof value === "object" && typeof value.TAG === "string";
var isNode = (value) => typeof Node !== "undefined" && value instanceof Node;
var normalizeCustomTagName = (tagName) => {
  if (tagName.includes("-")) {
    return tagName;
  }
  if (/[A-Z]/.test(tagName)) {
    return tagName.replace(/([a-z0-9])([A-Z])/g, "$1-$2").replace(/([A-Z])([A-Z][a-z])/g, "$1-$2").toLowerCase();
  }
  return tagName;
};
var attrName = (name) => {
  if (name === "className") {
    return "class";
  }
  if (name === "htmlFor") {
    return "for";
  }
  if (name === "dataSelected") {
    return "data-selected";
  }
  return name;
};
var eventName = (name) => name.slice(2).toLowerCase();
var toChild = (value) => {
  if (value === null || value === void 0) {
    return nullChild;
  }
  if (isChild(value)) {
    return value;
  }
  if (isState(value)) {
    const sample = raw2(value);
    switch (typeof sample) {
      case "string":
        return stateText(value);
      case "number":
        return Number.isInteger(sample) ? stateInt(value) : stateFloat(value);
      case "boolean":
        return stateBool(value);
      default:
        return derived(() => toChild(get2(value)));
    }
  }
  if (Array.isArray(value)) {
    return fragment2(value.map(toChild));
  }
  if (isNode(value)) {
    return node(value);
  }
  if (typeof value === "string") {
    return text2(value);
  }
  if (typeof value === "number") {
    return Number.isInteger(value) ? int(value) : float(value);
  }
  if (typeof value === "boolean") {
    return bool(value);
  }
  if (typeof value === "function") {
    return derived(() => toChild(value()));
  }
  return text2(String(value));
};
var toChildren = (children) => {
  if (children === void 0 || children === null) {
    return [];
  }
  if (Array.isArray(children)) {
    return children.map(toChild);
  }
  const child = toChild(children);
  if (child === nullChild) {
    return [];
  }
  return [
    child
  ];
};
var toStaticAttr = (name, value) => {
  const targetName = attrName(name);
  if (typeof value === "string") {
    return attr(targetName, value);
  }
  if (typeof value === "number") {
    return Number.isInteger(value) ? intAttr(targetName, value) : floatAttr(targetName, value);
  }
  if (typeof value === "boolean") {
    return boolAttr(targetName, value);
  }
  if (value === null || value === void 0) {
    return null;
  }
  return attr(targetName, String(value));
};
var toDerivedAttr = (name, deriveValue) => {
  const sample = deriveValue();
  const targetName = attrName(name);
  if (typeof sample === "string") {
    return derivedAttr(targetName, deriveValue);
  }
  if (typeof sample === "number") {
    return Number.isInteger(sample) ? derivedIntAttr(targetName, deriveValue) : derivedFloatAttr(targetName, deriveValue);
  }
  if (typeof sample === "boolean") {
    return derivedBoolAttr(targetName, deriveValue);
  }
  return derivedAttr(targetName, () => String(deriveValue()));
};
var toStateAttr = (name, stateValue) => {
  const sample = raw2(stateValue);
  const targetName = attrName(name);
  if (typeof sample === "string") {
    return stateAttr(targetName, stateValue);
  }
  if (typeof sample === "number") {
    return Number.isInteger(sample) ? stateIntAttr(targetName, stateValue) : stateFloatAttr(targetName, stateValue);
  }
  if (typeof sample === "boolean") {
    return stateBoolAttr(targetName, stateValue);
  }
  return stateAttr(targetName, derive3(() => String(get2(stateValue))));
};
var toProp = (name, value) => {
  if (name === "children" || name === "key" || name === "ref") {
    return null;
  }
  if (name.startsWith("on") && name.length > 2) {
    const domEventName = eventName(name);
    if (isState(value)) {
      return stateOn(domEventName, value);
    }
    if (typeof value === "function") {
      return on(domEventName, value);
    }
    return null;
  }
  if (isState(value)) {
    return toStateAttr(name, value);
  }
  if (typeof value === "function") {
    return toDerivedAttr(name, value);
  }
  return toStaticAttr(name, value);
};
var collectProps = (props) => {
  if (props === null || props === void 0) {
    return [];
  }
  return Object.entries(props).map(([name, value]) => toProp(name, value)).filter((prop) => prop !== null);
};
var renderDomElement = (tagName, props) => {
  const normalizedTag = normalizeCustomTagName(tagName);
  const propList = collectProps(props);
  const children = toChildren(props?.children);
  if (SVG_TAGS.has(tagName)) {
    return makeNs2(SVG_NS, propList, tagName, children);
  }
  if (MATHML_TAGS.has(normalizedTag)) {
    return makeNs2(MATHML_NS, propList, normalizedTag, children);
  }
  return make2(propList, normalizedTag, children);
};
var jsx = (component, props) => {
  if (typeof component === "string") {
    return renderDomElement(component, props);
  }
  if (typeof component === "function") {
    return component(props ?? {});
  }
  throw new Error("VanRs JSX received an unsupported component value");
};
var jsxs = (component, props) => jsx(component, props);
var jsxKeyed = (component, props, _key) => jsx(component, props);
var jsxsKeyed = (component, props, _key) => jsx(component, props);

// src/VanRsJsx.res.mjs
function array(items) {
  return {
    TAG: "Fragment",
    _0: items
  };
}
function jsx$1(prim0, prim1) {
  return jsx(prim0, prim1);
}
function jsxKeyed$1(prim0, prim1, prim2, prim3) {
  return jsxKeyed(prim0, prim1, prim2 !== void 0 ? valFromOption(prim2) : void 0);
}
function jsxs$1(prim0, prim1) {
  return jsxs(prim0, prim1);
}
function jsxsKeyed$1(prim0, prim1, prim2, prim3) {
  return jsxsKeyed(prim0, prim1, prim2 !== void 0 ? valFromOption(prim2) : void 0);
}
var $$null = "Null";
function Elements_someElement(prim) {
  return prim;
}
var Elements = {
  jsx: jsx$1,
  jsxKeyed: jsxKeyed$1,
  jsxs: jsxs$1,
  jsxsKeyed: jsxsKeyed$1,
  someElement: Elements_someElement
};

// node_modules/.pnpm/@rescript+runtime@12.3.0/node_modules/@rescript/runtime/lib/es6/Belt_Array.js
function concatMany(arrs) {
  let lenArrs = arrs.length;
  let totalLen = 0;
  for (let i = 0; i < lenArrs; ++i) {
    totalLen = totalLen + arrs[i].length | 0;
  }
  let result = new Array(totalLen);
  totalLen = 0;
  for (let j = 0; j < lenArrs; ++j) {
    let cur = arrs[j];
    for (let k = 0, k_finish = cur.length; k < k_finish; ++k) {
      result[totalLen] = cur[k];
      totalLen = totalLen + 1 | 0;
    }
  }
  return result;
}

// examples/AppJsx.res.mjs
function readInputValue(event) {
  let input2 = event.target;
  if (input2 !== void 0) {
    return valFromOption(input2).value;
  } else {
    return "";
  }
}
function clearNewTodoInput() {
  let el = nodeById("new-todo-input");
  if (el !== void 0) {
    valFromOption(el).value = "";
    return;
  }
}
function todoItem(todosState, item) {
  let itemClass = item.completed ? "todo-item completed" : "todo-item";
  return Elements.jsx("li", {
    className: itemClass,
    children: Elements.someElement(Elements.jsxs("div", {
      className: "view",
      children: array([
        Elements.jsx("input", {
          className: "toggle",
          type: "checkbox",
          checked: item.completed,
          onClick: (_event) => {
            let next = get2(todosState).map((todo) => {
              if (todo.id === item.id) {
                return {
                  id: todo.id,
                  title: todo.title,
                  completed: !todo.completed
                };
              } else {
                return todo;
              }
            });
            set2(todosState, next);
          }
        }),
        Elements.jsx("span", {
          className: "label",
          children: Elements.someElement(text2(item.title))
        }),
        Elements.jsx("button", {
          className: "destroy",
          onClick: (_event) => {
            let next = get2(todosState).filter((todo) => todo.id !== item.id);
            set2(todosState, next);
          },
          children: Elements.someElement(text2("Delete"))
        })
      ])
    }))
  });
}
function filterButton(label2, mode, filterState) {
  return Elements.jsx("li", {
    children: Elements.someElement(Elements.jsx("button", {
      dataSelected: () => {
        if (get2(filterState) === mode) {
          return "yes";
        } else {
          return "no";
        }
      },
      onClick: (_event) => set2(filterState, mode),
      children: Elements.someElement(text2(label2))
    }))
  });
}
function app() {
  let nextId = {
    contents: 4
  };
  let counter = state3(0);
  let todos = state3([
    {
      id: 1,
      title: "Build a tiny reactive UI",
      completed: true
    },
    {
      id: 2,
      title: "Ship this VanRs example",
      completed: false
    },
    {
      id: 3,
      title: "Experiment with derived state",
      completed: false
    }
  ]);
  let newTodo = state3("");
  let filter = state3("All");
  let visibleTodos = derive3(() => {
    let allTodos = get2(todos);
    let match = get2(filter);
    switch (match) {
      case "All":
        return allTodos;
      case "Active":
        return allTodos.filter((todo) => !todo.completed);
      case "Completed":
        return allTodos.filter((todo) => todo.completed);
    }
  });
  let hasTodos = derive3(() => get2(todos).length !== 0);
  let hasCompleted = derive3(() => get2(todos).some((todo) => todo.completed));
  let activeCount = derive3(() => get2(todos).filter((todo) => !todo.completed).length);
  let addTodo = () => {
    let title = get2(newTodo).trim();
    if (title === "") {
      return;
    }
    let id = nextId.contents;
    nextId.contents = nextId.contents + 1 | 0;
    let next = concatMany([
      get2(todos),
      [
        {
          id,
          title,
          completed: false
        }
      ]
    ]);
    set2(todos, next);
    set2(newTodo, "");
    clearNewTodoInput();
  };
  let todoListChild = derived(() => {
    let items = get2(visibleTodos);
    if (items.length === 0) {
      return Elements.jsx("li", {
        className: "empty",
        children: Elements.someElement(text2("No todos for this filter"))
      });
    } else {
      return array(items.map((item) => todoItem(todos, item)));
    }
  });
  let todoCountChild = derived(() => {
    let count = get2(activeCount);
    let suffix = count === 1 ? " item left" : " items left";
    return text2(count.toString() + suffix);
  });
  let clearCompletedChild = derived(() => {
    if (get2(hasCompleted)) {
      return Elements.jsx("button", {
        className: "clear-completed",
        onClick: (_event) => set2(todos, get2(todos).filter((todo) => !todo.completed)),
        children: Elements.someElement(text2("Clear completed"))
      });
    } else {
      return $$null;
    }
  });
  return Elements.jsxs("div", {
    className: "app-shell",
    children: array([
      Elements.jsxs("section", {
        className: "card counter",
        children: array([
          Elements.jsx("h2", {
            className: "counter-title",
            children: Elements.someElement(text2("Counter"))
          }),
          Elements.jsx("button", {
            onClick: (_event) => set2(counter, get2(counter) - 1 | 0),
            children: Elements.someElement(text2("-1"))
          }),
          Elements.jsx("span", {
            className: "counter-value",
            children: Elements.someElement(stateInt(counter))
          }),
          Elements.jsx("button", {
            onClick: (_event) => set2(counter, get2(counter) + 1 | 0),
            children: Elements.someElement(text2("+1"))
          }),
          Elements.jsx("button", {
            onClick: (_event) => set2(counter, 0),
            children: Elements.someElement(text2("Reset"))
          })
        ])
      }),
      Elements.jsxs("section", {
        className: "card todomvc",
        children: array([
          Elements.jsxs("header", {
            className: "todomvc-header",
            children: array([
              Elements.jsx("h1", {
                children: Elements.someElement(text2("Todos"))
              }),
              Elements.jsxs("form", {
                className: "todo-form",
                onSubmit: (event) => {
                  event.preventDefault();
                  addTodo();
                },
                children: array([
                  Elements.jsx("input", {
                    className: "new-todo",
                    id: "new-todo-input",
                    type: "text",
                    placeholder: "What needs to be done?",
                    onInput: (event) => set2(newTodo, readInputValue(event))
                  }),
                  Elements.jsx("button", {
                    type: "submit",
                    children: Elements.someElement(text2("Add"))
                  })
                ])
              })
            ])
          }),
          Elements.jsx("main", {
            className: "main",
            hidden: () => !get2(hasTodos),
            children: Elements.someElement(Elements.jsx("ul", {
              className: "todo-list",
              children: Elements.someElement(todoListChild)
            }))
          }),
          Elements.jsxs("footer", {
            className: "footer",
            hidden: () => !get2(hasTodos),
            children: array([
              Elements.jsx("span", {
                className: "todo-count",
                children: Elements.someElement(todoCountChild)
              }),
              Elements.jsxs("ul", {
                className: "filters",
                children: array([
                  filterButton("All", "All", filter),
                  filterButton("Active", "Active", filter),
                  filterButton("Completed", "Completed", filter)
                ])
              }),
              clearCompletedChild
            ])
          })
        ])
      })
    ])
  });
}
function makeApp(container) {
  return add3(container, [
    app()
  ]);
}

// examples/entryJsx.mjs
var c = document.getElementById("app");
if (c) makeApp(c);
