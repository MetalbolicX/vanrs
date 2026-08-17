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
  for (let c of children.flat(Infinity)) {
    let protoOfC = protoOf(c ?? 0);
    let child = protoOfC === stateProto ? bind(() => c.val) : protoOfC === funcProto ? bind(c) : c;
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
function get(input3) {
  return input3.val;
}
function set(input3, nextValue) {
  input3.val = nextValue;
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
  let node = valFromOption(opt);
  if (node.nodeType === 11) {
    let list = node.childNodes;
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
      node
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
        let node = childToNode(child);
        if (node !== void 0) {
          fragment3.appendChild(valFromOption(node));
          return;
        }
      });
      return some(fragment3);
  }
}
function addChild(parent, nextChild) {
  let node = childToNode(nextChild);
  if (node !== void 0) {
    parent.appendChild(valFromOption(node));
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
        let eventName = property._0;
        let previousHandler = {
          contents: void 0
        };
        let watcher$4 = watch(void 0, () => {
          let nextHandler = get(stateValue$4);
          let handler2 = previousHandler.contents;
          if (handler2 !== void 0) {
            dom.removeEventListener(eventName, handler2);
          }
          dom.addEventListener(eventName, nextHandler);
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
function div(propsOpt, children) {
  let props = propsOpt !== void 0 ? propsOpt : [];
  return make(props, "div", children);
}
function span(propsOpt, children) {
  let props = propsOpt !== void 0 ? propsOpt : [];
  return make(props, "span", children);
}
function p(propsOpt, children) {
  let props = propsOpt !== void 0 ? propsOpt : [];
  return make(props, "p", children);
}
function input(propsOpt) {
  let props = propsOpt !== void 0 ? propsOpt : [];
  return make(props, "input", []);
}
function ul(propsOpt, children) {
  let props = propsOpt !== void 0 ? propsOpt : [];
  return make(props, "ul", children);
}
function li(propsOpt, children) {
  let props = propsOpt !== void 0 ? propsOpt : [];
  return make(props, "li", children);
}
function h2(propsOpt, children) {
  let props = propsOpt !== void 0 ? propsOpt : [];
  return make(props, "h2", children);
}

// src/VanRs.res.mjs
function text2(value) {
  return {
    TAG: "Text",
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
function on(eventName, handler2) {
  return {
    TAG: "On",
    _0: eventName,
    _1: handler2
  };
}
function derivedBoolAttr(name, deriveValue) {
  return {
    TAG: "DerivedBoolAttr",
    _0: name,
    _1: deriveValue
  };
}
var state3 = state2;
var get2 = get;
var set2 = set;
var derive3 = derive2;
var add3 = add2;
var div2 = div;
var span2 = span;
var p2 = p;
var input2 = input;
var ul2 = ul;
var li2 = li;
var h22 = h2;

// examples/AppSearch.res.mjs
function readInputValue(event) {
  let input3 = event.target;
  if (input3 !== void 0) {
    return valFromOption(input3).value;
  } else {
    return "";
  }
}
var languages = [
  "ReScript",
  "JavaScript",
  "TypeScript",
  "ReasonML",
  "OCaml",
  "Rust",
  "Scheme",
  "Swift"
];
function app() {
  let query = state3("");
  let matches = derive3(() => {
    let q = get2(query);
    if (q === "") {
      return languages;
    } else {
      return languages.filter((lang) => lang.toLowerCase().includes(q.toLowerCase()));
    }
  });
  let countText = derive3(() => {
    let n = get2(matches).length;
    return n.toString() + " of 8 shown";
  });
  let isEmpty = derive3(() => get2(matches).length === 0);
  return div2([
    attr("class", "search-demo")
  ], [
    h22(void 0, [
      text2("Search languages")
    ]),
    input2([
      attr("class", "search-input"),
      attr("type", "text"),
      attr("placeholder", "Type to filter\u2026"),
      on("input", (event) => set2(query, readInputValue(event)))
    ]),
    span2([
      attr("class", "result-count")
    ], [
      derived(() => text2(get2(countText)))
    ]),
    ul2([
      attr("class", "search-list")
    ], [
      derived(() => fragment2(get2(matches).map((lang) => li2([
        attr("class", "search-item")
      ], [
        text2(lang)
      ]))))
    ]),
    p2([
      attr("class", "empty-state"),
      derivedBoolAttr("hidden", () => !get2(isEmpty))
    ], [
      text2("No matches")
    ])
  ]);
}
function makeApp(container2) {
  return add3(container2, [
    app()
  ]);
}

// examples/entrySearch.mjs
var container = document.getElementById("app");
if (container) {
  makeApp(container);
}
