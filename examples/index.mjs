// node_modules/.pnpm/@rescript+runtime@12.2.0/node_modules/@rescript/runtime/lib/es6/Primitive_option.js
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
function body() {
  return document.body;
}

// node_modules/.pnpm/@rescript+runtime@12.2.0/node_modules/@rescript/runtime/lib/es6/Belt_Array.js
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

// node_modules/.pnpm/@rescript+runtime@12.2.0/node_modules/@rescript/runtime/lib/es6/Primitive_object.js
function updateDummy(prim0, prim1) {
  Object.assign(prim0, prim1);
}

// src/VanRsState.res.mjs
var nextId = {
  contents: 0
};
var currentDeps = {
  contents: void 0
};
var changedCores = {
  contents: []
};
var isFlushScheduled = {
  contents: false
};
var statesToGc = {
  contents: void 0
};
function makeId() {
  nextId.contents = nextId.contents + 1 | 0;
  return nextId.contents;
}
function hasCore(items, target) {
  return items.some((item) => item.id === target.id);
}
function hasBinding(items, target) {
  return items.some((item) => item.bindingId === target.bindingId);
}
function hasListener(items, target) {
  return items.some((item) => item.listenerId === target.listenerId);
}
function addUniqueCore(items, target) {
  if (hasCore(items, target)) {
    return items;
  } else {
    return concatMany([
      items,
      [
        target
      ]
    ]);
  }
}
function depsWithoutSetters(input3) {
  return input3.getters.filter((getter) => !input3.setters.some((setter) => setter.id === getter.id));
}
function withCapturedDeps(f) {
  let deps = {
    getters: [],
    setters: []
  };
  let previousDeps = currentDeps.contents;
  currentDeps.contents = deps;
  let result = f();
  currentDeps.contents = previousDeps;
  return {
    result,
    deps
  };
}
function removeListenerFromCore(targetCore, listenerId) {
  targetCore.listeners = targetCore.listeners.filter((listener) => listener.listenerId !== listenerId);
}
function addBindingToCore(targetCore, targetBinding) {
  if (!hasBinding(targetCore.bindings, targetBinding)) {
    targetCore.bindings = concatMany([
      targetCore.bindings,
      [
        targetBinding
      ]
    ]);
    return;
  }
}
function addListenerToCore(targetCore, targetListener) {
  if (!hasListener(targetCore.listeners, targetListener)) {
    targetCore.listeners = concatMany([
      targetCore.listeners,
      [
        targetListener
      ]
    ]);
    return;
  }
}
function keepConnectedBindings(items) {
  return items.filter((item) => {
    let dom = item.bindingDom;
    if (dom !== void 0) {
      return valFromOption(dom).isConnected;
    } else {
      return true;
    }
  });
}
function keepConnectedListeners(items) {
  return items.filter((item) => {
    let dom = item.listenerDom;
    if (dom !== void 0) {
      return valFromOption(dom).isConnected;
    } else {
      return true;
    }
  });
}
function runGc() {
  let cores = statesToGc.contents;
  if (cores !== void 0) {
    cores.forEach((targetCore) => {
      targetCore.bindings = keepConnectedBindings(targetCore.bindings);
      targetCore.listeners = keepConnectedListeners(targetCore.listeners);
    });
    statesToGc.contents = void 0;
    return;
  }
}
function addStateToGc(targetCore) {
  let cores = statesToGc.contents;
  if (cores !== void 0) {
    if (!hasCore(cores, targetCore)) {
      statesToGc.contents = concatMany([
        cores,
        [
          targetCore
        ]
      ]);
      return;
    } else {
      return;
    }
  } else {
    statesToGc.contents = [
      targetCore
    ];
    setTimeout(runGc, 1e3);
    return;
  }
}
function collectListeners(cores) {
  let output = {
    contents: []
  };
  cores.forEach((targetCore) => {
    targetCore.listeners = keepConnectedListeners(targetCore.listeners);
    targetCore.listeners.forEach((item) => {
      if (!hasListener(output.contents, item)) {
        output.contents = concatMany([
          output.contents,
          [
            item
          ]
        ]);
        return;
      }
    });
  });
  return output.contents;
}
function collectBindings(cores) {
  let output = {
    contents: []
  };
  cores.forEach((targetCore) => {
    targetCore.bindings = keepConnectedBindings(targetCore.bindings);
    targetCore.bindings.forEach((item) => {
      if (!hasBinding(output.contents, item)) {
        output.contents = concatMany([
          output.contents,
          [
            item
          ]
        ]);
        return;
      }
    });
  });
  return output.contents;
}
function onlyChanged(cores) {
  return cores.filter((targetCore) => targetCore.hasChanged());
}
function flush() {
  let changedAccumulated = {
    contents: []
  };
  let runDerived = (_iteration) => {
    while (true) {
      let iteration = _iteration;
      let changedNow = onlyChanged(changedCores.contents);
      changedCores.contents = [];
      changedNow.forEach((targetCore) => {
        changedAccumulated.contents = addUniqueCore(changedAccumulated.contents, targetCore);
      });
      if (!(iteration < 100 && changedNow.length !== 0)) {
        return;
      }
      let listeners = collectListeners(changedNow);
      listeners.forEach((listener) => listener.listenerRun());
      _iteration = iteration + 1 | 0;
      continue;
    }
    ;
  };
  runDerived(0);
  let bindings = collectBindings(changedAccumulated.contents);
  bindings.forEach((binding) => binding.bindingRun());
  changedAccumulated.contents.forEach((targetCore) => targetCore.syncOld());
  isFlushScheduled.contents = false;
  if (changedCores.contents.length !== 0) {
    return scheduleFlush();
  }
}
function scheduleFlush() {
  if (!isFlushScheduled.contents) {
    isFlushScheduled.contents = true;
    queueMicrotask(flush);
    return;
  }
}
function state(initial) {
  let id = makeId();
  let stateValue = {};
  let coreValue = {};
  updateDummy(stateValue, {
    core: coreValue,
    rawVal: initial,
    oldVal: initial
  });
  updateDummy(coreValue, {
    id,
    bindings: [],
    listeners: [],
    hasChanged: () => stateValue.rawVal !== stateValue.oldVal,
    syncOld: () => {
      stateValue.oldVal = stateValue.rawVal;
    }
  });
  return stateValue;
}
function get(input3) {
  let deps = currentDeps.contents;
  if (deps !== void 0) {
    deps.getters = addUniqueCore(deps.getters, input3.core);
  }
  return input3.rawVal;
}
function set(input3, nextValue) {
  let deps = currentDeps.contents;
  if (deps !== void 0) {
    deps.setters = addUniqueCore(deps.setters, input3.core);
  }
  if (input3.rawVal === nextValue) {
    return;
  }
  input3.rawVal = nextValue;
  let targetCore = input3.core;
  if (targetCore.bindings.length !== 0 || targetCore.listeners.length !== 0) {
    changedCores.contents = addUniqueCore(changedCores.contents, targetCore);
    return scheduleFlush();
  } else {
    input3.oldVal = nextValue;
    return;
  }
}
function derive(f) {
  let firstRun = withCapturedDeps(f);
  let derivedState = state(firstRun.result);
  let listenerId = makeId();
  let derivedListener = {};
  updateDummy(derivedListener, {
    listenerId,
    listenerRun: () => {
      derivedListener.listenerDeps.forEach((dep) => removeListenerFromCore(dep, derivedListener.listenerId));
      let captured = withCapturedDeps(f);
      set(derivedState, captured.result);
      let nextDeps = depsWithoutSetters(captured.deps);
      derivedListener.listenerDeps = nextDeps;
      nextDeps.forEach((dep) => {
        addStateToGc(dep);
        addListenerToCore(dep, derivedListener);
      });
    },
    listenerDeps: [],
    listenerDom: void 0
  });
  let initialDeps = depsWithoutSetters(firstRun.deps);
  derivedListener.listenerDeps = initialDeps;
  initialDeps.forEach((dep) => {
    addStateToGc(dep);
    addListenerToCore(dep, derivedListener);
  });
  return derivedState;
}
function watch(dom, f) {
  let firstRun = withCapturedDeps(() => f());
  let listenerId = makeId();
  let sideEffectListener = {};
  updateDummy(sideEffectListener, {
    listenerId,
    listenerRun: () => {
      sideEffectListener.listenerDeps.forEach((dep) => removeListenerFromCore(dep, sideEffectListener.listenerId));
      let captured = withCapturedDeps(() => f());
      let nextDeps = depsWithoutSetters(captured.deps);
      sideEffectListener.listenerDeps = nextDeps;
      nextDeps.forEach((dep) => {
        addStateToGc(dep);
        addListenerToCore(dep, sideEffectListener);
      });
    },
    listenerDeps: [],
    listenerDom: dom
  });
  let initialDeps = depsWithoutSetters(firstRun.deps);
  sideEffectListener.listenerDeps = initialDeps;
  initialDeps.forEach((dep) => {
    addStateToGc(dep);
    addListenerToCore(dep, sideEffectListener);
  });
}
function bindNode(render) {
  let firstRun = withCapturedDeps(() => render(void 0));
  let node = firstRun.result;
  let firstDom = node !== void 0 ? valFromOption(node) : text("");
  let bindingId = makeId();
  let domBinding = {};
  updateDummy(domBinding, {
    bindingId,
    bindingRun: () => {
      domBinding.bindingDeps.forEach((dep) => {
        let bindingId2 = domBinding.bindingId;
        dep.bindings = dep.bindings.filter((binding) => binding.bindingId !== bindingId2);
      });
      let captured = withCapturedDeps(() => render(domBinding.bindingDom));
      let match = domBinding.bindingDom;
      let match$1 = captured.result;
      if (match !== void 0) {
        let previousDom = valFromOption(match);
        if (match$1 !== void 0) {
          let nextDom = valFromOption(match$1);
          if (previousDom !== nextDom) {
            previousDom.replaceWith(nextDom);
          }
          domBinding.bindingDom = some(nextDom);
        } else {
          previousDom.remove();
          domBinding.bindingDom = void 0;
        }
      }
      let match$2 = domBinding.bindingDom;
      let nextDeps = match$2 !== void 0 ? depsWithoutSetters(captured.deps) : [];
      domBinding.bindingDeps = nextDeps;
      nextDeps.forEach((dep) => {
        addStateToGc(dep);
        addBindingToCore(dep, domBinding);
      });
    },
    bindingDeps: [],
    bindingDom: some(firstDom)
  });
  let initialDeps = depsWithoutSetters(firstRun.deps);
  domBinding.bindingDeps = initialDeps;
  initialDeps.forEach((dep) => {
    addStateToGc(dep);
    addBindingToCore(dep, domBinding);
  });
  return firstDom;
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
      watch(some(domNode), () => {
        domNode.nodeValue = get(stateValue);
      });
      return some(domNode);
    case "StateInt":
      let stateValue$1 = value._0;
      let domNode$1 = text(get(stateValue$1).toString());
      watch(some(domNode$1), () => {
        domNode$1.nodeValue = get(stateValue$1).toString();
      });
      return some(domNode$1);
    case "StateFloat":
      let stateValue$2 = value._0;
      let domNode$2 = text(get(stateValue$2).toString());
      watch(some(domNode$2), () => {
        domNode$2.nodeValue = get(stateValue$2).toString();
      });
      return some(domNode$2);
    case "StateBool":
      let stateValue$3 = value._0;
      let value$1 = get(stateValue$3);
      let domNode$3 = text(value$1 ? "true" : "false");
      watch(some(domNode$3), () => {
        let value2 = get(stateValue$3);
        domNode$3.nodeValue = value2 ? "true" : "false";
      });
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
        return watch(some(dom), () => setStringAttribute(dom, name, get(stateValue)));
      case "StateBoolAttr":
        let stateValue$1 = property._1;
        let name$1 = property._0;
        return watch(some(dom), () => setBoolAttribute(dom, name$1, get(stateValue$1)));
      case "StateIntAttr":
        let stateValue$2 = property._1;
        let name$2 = property._0;
        return watch(some(dom), () => setStringAttribute(dom, name$2, get(stateValue$2).toString()));
      case "StateFloatAttr":
        let stateValue$3 = property._1;
        let name$3 = property._0;
        return watch(some(dom), () => setStringAttribute(dom, name$3, get(stateValue$3).toString()));
      case "StateOn":
        let stateValue$4 = property._1;
        let eventName = property._0;
        let previousHandler = {
          contents: void 0
        };
        return watch(some(dom), () => {
          let nextHandler = get(stateValue$4);
          let handler = previousHandler.contents;
          if (handler !== void 0) {
            dom.removeEventListener(eventName, handler);
          }
          dom.addEventListener(eventName, nextHandler);
          previousHandler.contents = nextHandler;
        });
      case "DerivedAttr":
        let deriveValue = property._1;
        let name$4 = property._0;
        return watch(some(dom), () => setStringAttribute(dom, name$4, deriveValue()));
      case "DerivedBoolAttr":
        let deriveValue$1 = property._1;
        let name$5 = property._0;
        return watch(some(dom), () => setBoolAttribute(dom, name$5, deriveValue$1()));
      case "DerivedIntAttr":
        let deriveValue$2 = property._1;
        let name$6 = property._0;
        return watch(some(dom), () => setStringAttribute(dom, name$6, deriveValue$2().toString()));
      case "DerivedFloatAttr":
        let deriveValue$3 = property._1;
        let name$7 = property._0;
        return watch(some(dom), () => setStringAttribute(dom, name$7, deriveValue$3().toString()));
      case "DerivedOn":
        let deriveValue$4 = property._1;
        let eventName$1 = property._0;
        let previousHandler$1 = {
          contents: void 0
        };
        return watch(some(dom), () => {
          let nextHandler = deriveValue$4();
          let handler = previousHandler$1.contents;
          if (handler !== void 0) {
            dom.removeEventListener(eventName$1, handler);
          }
          dom.addEventListener(eventName$1, nextHandler);
          previousHandler$1.contents = nextHandler;
        });
    }
  });
  children.forEach((child) => addChild(dom, child));
  return {
    TAG: "Element",
    _0: dom
  };
}
function add(parent, children) {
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
function on(eventName, handler) {
  return {
    TAG: "On",
    _0: eventName,
    _1: handler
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
var state2 = state;
var get2 = get;
var set2 = set;
var derive2 = derive;
var nodeById = byId;
var body2 = body;
var nullChild = "Null";
var add2 = add;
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
  return li2([attr("class", itemClass)], [div2([attr("class", "view")], [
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
    span2([attr("class", "label")], [text2(item.title)]),
    button2([
      attr("class", "destroy"),
      on("click", (_event) => {
        let next = get2(todosState).filter((todo) => todo.id !== item.id);
        set2(todosState, next);
      })
    ], [text2("Delete")])
  ])]);
}
function filterButton(label2, mode, filterState) {
  return li2(void 0, [button2([
    derivedAttr("data-selected", () => {
      if (get2(filterState) === mode) {
        return "yes";
      } else {
        return "no";
      }
    }),
    on("click", (_event) => set2(filterState, mode))
  ], [text2(label2)])]);
}
function app() {
  let nextId2 = {
    contents: 4
  };
  let counter = state2(0);
  let todos = state2([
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
  let newTodo = state2("");
  let filter = state2("All");
  let visibleTodos = derive2(() => {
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
  let hasTodos = derive2(() => get2(todos).length !== 0);
  let hasCompleted = derive2(() => get2(todos).some((todo) => todo.completed));
  let activeCount = derive2(() => get2(todos).filter((todo) => !todo.completed).length);
  let addTodo = () => {
    let title = get2(newTodo).trim();
    if (title === "") {
      return;
    }
    let id = nextId2.contents;
    nextId2.contents = nextId2.contents + 1 | 0;
    let next = concatMany([
      get2(todos),
      [{
        id,
        title,
        completed: false
      }]
    ]);
    set2(todos, next);
    set2(newTodo, "");
    clearNewTodoInput();
  };
  return div2([attr("class", "app-shell")], [
    section2([attr("class", "card counter")], [
      h22([attr("class", "counter-title")], [text2("Counter")]),
      button2([on("click", (_event) => set2(counter, get2(counter) - 1 | 0))], [text2("-1")]),
      span2([attr("class", "counter-value")], [stateInt(counter)]),
      button2([on("click", (_event) => set2(counter, get2(counter) + 1 | 0))], [text2("+1")]),
      button2([on("click", (_event) => set2(counter, 0))], [text2("Reset")])
    ]),
    section2([attr("class", "card todomvc")], [
      header2([attr("class", "todomvc-header")], [
        h12(void 0, [text2("Todos")]),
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
          button2([attr("type", "submit")], [text2("Add")])
        ])
      ]),
      main2([
        attr("class", "main"),
        derivedBoolAttr("hidden", () => !get2(hasTodos))
      ], [ul2([attr("class", "todo-list")], [derived(() => {
        let items = get2(visibleTodos);
        if (items.length === 0) {
          return li2([attr("class", "empty")], [text2("No todos for this filter")]);
        } else {
          return fragment2(items.map((item) => todoItem(todos, item)));
        }
      })])]),
      footer2([
        attr("class", "footer"),
        derivedBoolAttr("hidden", () => !get2(hasTodos))
      ], [
        span2([attr("class", "todo-count")], [derived(() => {
          let count = get2(activeCount);
          let suffix = count === 1 ? " item left" : " items left";
          return text2(count.toString() + suffix);
        })]),
        ul2([attr("class", "filters")], [
          filterButton("All", "All", filter),
          filterButton("Active", "Active", filter),
          filterButton("Completed", "Completed", filter)
        ]),
        derived(() => {
          if (get2(hasCompleted)) {
            return button2([
              attr("class", "clear-completed"),
              on("click", (_event) => set2(todos, get2(todos).filter((todo) => !todo.completed)))
            ], [text2("Clear completed")]);
          } else {
            return nullChild;
          }
        })
      ])
    ])
  ]);
}
function mount() {
  let root = nodeById("app");
  if (root !== void 0) {
    add2(valFromOption(root), [app()]);
    return;
  }
  let body3 = body2();
  add2(body3, [app()]);
}
mount();
export {
  app,
  clearNewTodoInput,
  filterButton,
  mount,
  readInputValue,
  todoItem
};
