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
function button(propsOpt, children) {
  let props = propsOpt !== void 0 ? propsOpt : [];
  return make(props, "button", children);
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
function h1(propsOpt, children) {
  let props = propsOpt !== void 0 ? propsOpt : [];
  return make(props, "h1", children);
}
function h2(propsOpt, children) {
  let props = propsOpt !== void 0 ? propsOpt : [];
  return make(props, "h2", children);
}
function section(propsOpt, children) {
  let props = propsOpt !== void 0 ? propsOpt : [];
  return make(props, "section", children);
}
function header(propsOpt, children) {
  let props = propsOpt !== void 0 ? propsOpt : [];
  return make(props, "header", children);
}
function footer(propsOpt, children) {
  let props = propsOpt !== void 0 ? propsOpt : [];
  return make(props, "footer", children);
}
function main(propsOpt, children) {
  let props = propsOpt !== void 0 ? propsOpt : [];
  return make(props, "main", children);
}
function form(propsOpt, children) {
  let props = propsOpt !== void 0 ? propsOpt : [];
  return make(props, "form", children);
}

// src/VanRs.res.mjs
function text2(value) {
  return {
    TAG: "Text",
    _0: value
  };
}
function stateInt(value) {
  return {
    TAG: "StateInt",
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
function on(eventName, handler2) {
  return {
    TAG: "On",
    _0: eventName,
    _1: handler2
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
var state3 = state2;
var get2 = get;
var set2 = set;
var derive3 = derive2;
var nodeById = byId;
var nullChild = "Null";
var add3 = add2;
var div2 = div;
var span2 = span;
var button2 = button;
var input2 = input;
var ul2 = ul;
var li2 = li;
var h12 = h1;
var h22 = h2;
var section2 = section;
var header2 = header;
var footer2 = footer;
var main2 = main;
var form2 = form;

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

// examples/App.res.mjs
function readInputValue(event) {
  let input3 = event.target;
  if (input3 !== void 0) {
    return valFromOption(input3).value;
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
  return li2([
    attr("class", itemClass)
  ], [
    div2([
      attr("class", "view")
    ], [
      input2([
        attr("class", "toggle"),
        attr("type", "checkbox"),
        boolAttr("checked", item.completed),
        on("click", (_event) => {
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
        })
      ]),
      span2([
        attr("class", "label")
      ], [
        text2(item.title)
      ]),
      button2([
        attr("class", "destroy"),
        on("click", (_event) => {
          let next = get2(todosState).filter((todo) => todo.id !== item.id);
          set2(todosState, next);
        })
      ], [
        text2("Delete")
      ])
    ])
  ]);
}
function filterButton(label2, mode, filterState) {
  return li2(void 0, [
    button2([
      derivedAttr("data-selected", () => {
        if (get2(filterState) === mode) {
          return "yes";
        } else {
          return "no";
        }
      }),
      on("click", (_event) => set2(filterState, mode))
    ], [
      text2(label2)
    ])
  ]);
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
  return div2([
    attr("class", "app-shell")
  ], [
    section2([
      attr("class", "card counter")
    ], [
      h22([
        attr("class", "counter-title")
      ], [
        text2("Counter")
      ]),
      button2([
        on("click", (_event) => set2(counter, get2(counter) - 1 | 0))
      ], [
        text2("-1")
      ]),
      span2([
        attr("class", "counter-value")
      ], [
        stateInt(counter)
      ]),
      button2([
        on("click", (_event) => set2(counter, get2(counter) + 1 | 0))
      ], [
        text2("+1")
      ]),
      button2([
        on("click", (_event) => set2(counter, 0))
      ], [
        text2("Reset")
      ])
    ]),
    section2([
      attr("class", "card todomvc")
    ], [
      header2([
        attr("class", "todomvc-header")
      ], [
        h12(void 0, [
          text2("Todos")
        ]),
        form2([
          attr("class", "todo-form"),
          on("submit", (event) => {
            event.preventDefault();
            addTodo();
          })
        ], [
          input2([
            attr("id", "new-todo-input"),
            attr("class", "new-todo"),
            attr("type", "text"),
            attr("placeholder", "What needs to be done?"),
            on("input", (event) => set2(newTodo, readInputValue(event)))
          ]),
          button2([
            attr("type", "submit")
          ], [
            text2("Add")
          ])
        ])
      ]),
      main2([
        attr("class", "main"),
        derivedBoolAttr("hidden", () => !get2(hasTodos))
      ], [
        ul2([
          attr("class", "todo-list")
        ], [
          derived(() => {
            let items = get2(visibleTodos);
            if (items.length === 0) {
              return li2([
                attr("class", "empty")
              ], [
                text2("No todos for this filter")
              ]);
            } else {
              return fragment2(items.map((item) => todoItem(todos, item)));
            }
          })
        ])
      ]),
      footer2([
        attr("class", "footer"),
        derivedBoolAttr("hidden", () => !get2(hasTodos))
      ], [
        span2([
          attr("class", "todo-count")
        ], [
          derived(() => {
            let count = get2(activeCount);
            let suffix = count === 1 ? " item left" : " items left";
            return text2(count.toString() + suffix);
          })
        ]),
        ul2([
          attr("class", "filters")
        ], [
          filterButton("All", "All", filter),
          filterButton("Active", "Active", filter),
          filterButton("Completed", "Completed", filter)
        ]),
        derived(() => {
          if (get2(hasCompleted)) {
            return button2([
              attr("class", "clear-completed"),
              on("click", (_event) => set2(todos, get2(todos).filter((todo) => !todo.completed)))
            ], [
              text2("Clear completed")
            ]);
          } else {
            return nullChild;
          }
        })
      ])
    ])
  ]);
}
function makeApp(container) {
  return add3(container, [
    app()
  ]);
}

// examples/entry.mjs
var c = document.getElementById("app");
if (c) makeApp(c);
