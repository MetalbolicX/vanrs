type filterMode =
  | All
  | Active
  | Completed

type todo = {
  id: int,
  title: string,
  completed: bool,
}

type inputElement

@get external target: VanRs.event => option<inputElement> = "target"
@get external value: inputElement => string = "value"
@set external setValue: (inputElement, string) => unit = "value"
@send external preventDefault: VanRs.event => unit = "preventDefault"
@send external trim: string => string = "trim"
external inputOfElement: VanRs.element => inputElement = "%identity"

let readInputValue = (event: VanRs.event): string =>
  switch target(event) {
  | Some(input) => value(input)
  | None => ""
  }

let clearNewTodoInput = (): unit => {
  switch VanRs.nodeById("new-todo-input") {
  | Some(el) => setValue(inputOfElement(el), "")
  | None => ()
  }
}

let todoItem = (todosState: VanRs.state<array<todo>>, item: todo): VanRs.child => {
  let itemClass = item.completed ? "todo-item completed" : "todo-item"

  VanRs.li(
    ~props=[VanRs.attr("class", itemClass)],
    [
      VanRs.div(
        ~props=[VanRs.attr("class", "view")],
        [
          VanRs.input(
            ~props=[
              VanRs.attr("class", "toggle"),
              VanRs.attr("type", "checkbox"),
              VanRs.boolAttr("checked", item.completed),
              VanRs.on("click", _event => {
                let next =
                  VanRs.get(todosState)->Array.map(todo =>
                    if todo.id == item.id {
                      {...todo, completed: !todo.completed}
                    } else {
                      todo
                    }
                  )
                VanRs.set(todosState, next)
              }),
            ],
          ),
          VanRs.span(~props=[VanRs.attr("class", "label")], [VanRs.text(item.title)]),
          VanRs.button(
            ~props=[
              VanRs.attr("class", "destroy"),
              VanRs.on("click", _event => {
                let next = VanRs.get(todosState)->Belt.Array.keep(todo => todo.id != item.id)
                VanRs.set(todosState, next)
              }),
            ],
            [VanRs.text("Delete")],
          ),
        ],
      ),
    ],
  )
}

let filterButton = (~label: string, ~mode: filterMode, filterState: VanRs.state<filterMode>): VanRs.child => {
  VanRs.li([
    VanRs.button(
      ~props=[
        VanRs.derivedAttr("data-selected", () => VanRs.get(filterState) == mode ? "yes" : "no"),
        VanRs.on("click", _event => VanRs.set(filterState, mode)),
      ],
      [VanRs.text(label)],
    ),
  ])
}

let app = (): VanRs.child => {
  let nextId = ref(4)

  let counter = VanRs.state(0)

  let todos =
    VanRs.state([
      {id: 1, title: "Build a tiny reactive UI", completed: true},
      {id: 2, title: "Ship this VanRs example", completed: false},
      {id: 3, title: "Experiment with derived state", completed: false},
    ])

  let newTodo = VanRs.state("")
  let filter = VanRs.state(All)

  let visibleTodos = VanRs.derive(() => {
    let allTodos = VanRs.get(todos)
    switch VanRs.get(filter) {
    | All => allTodos
    | Active => allTodos->Belt.Array.keep(todo => !todo.completed)
    | Completed => allTodos->Belt.Array.keep(todo => todo.completed)
    }
  })

  let hasTodos = VanRs.derive(() => VanRs.get(todos)->Array.length > 0)
  let hasCompleted = VanRs.derive(() => VanRs.get(todos)->Array.some(todo => todo.completed))
  let activeCount = VanRs.derive(() => VanRs.get(todos)->Belt.Array.keep(todo => !todo.completed)->Array.length)

  let addTodo = (): unit => {
    let title = VanRs.get(newTodo)->trim
    if title != "" {
      let id = nextId.contents
      nextId.contents = nextId.contents + 1
      let next = [...VanRs.get(todos), {id: id, title: title, completed: false}]
      VanRs.set(todos, next)
      VanRs.set(newTodo, "")
      clearNewTodoInput()
    }
  }

  VanRs.div(
    ~props=[VanRs.attr("class", "app-shell")],
    [
      VanRs.section(
        ~props=[VanRs.attr("class", "card counter")],
        [
          VanRs.h2(~props=[VanRs.attr("class", "counter-title")], [VanRs.text("Counter")]),
          VanRs.button(
            ~props=[VanRs.on("click", _event => VanRs.set(counter, VanRs.get(counter) - 1))],
            [VanRs.text("-1")],
          ),
          VanRs.span(~props=[VanRs.attr("class", "counter-value")], [VanRs.stateInt(counter)]),
          VanRs.button(
            ~props=[VanRs.on("click", _event => VanRs.set(counter, VanRs.get(counter) + 1))],
            [VanRs.text("+1")],
          ),
          VanRs.button(~props=[VanRs.on("click", _event => VanRs.set(counter, 0))], [VanRs.text("Reset")]),
        ],
      ),
      VanRs.section(
        ~props=[VanRs.attr("class", "card todomvc")],
        [
          VanRs.header(
            ~props=[VanRs.attr("class", "todomvc-header")],
            [
              VanRs.h1([VanRs.text("Todos")]),
              VanRs.form(
                ~props=[
                  VanRs.attr("class", "todo-form"),
                  VanRs.on("submit", event => {
                    preventDefault(event)
                    addTodo()
                  }),
                ],
                [
                  VanRs.input(
                    ~props=[
                      VanRs.attr("id", "new-todo-input"),
                      VanRs.attr("class", "new-todo"),
                      VanRs.attr("type", "text"),
                      VanRs.attr("placeholder", "What needs to be done?"),
                      VanRs.on("input", event => VanRs.set(newTodo, readInputValue(event))),
                    ],
                  ),
                  VanRs.button(~props=[VanRs.attr("type", "submit")], [VanRs.text("Add")]),
                ],
              ),
            ],
          ),
          VanRs.main(
            ~props=[VanRs.attr("class", "main"), VanRs.derivedBoolAttr("hidden", () => !VanRs.get(hasTodos))],
            [
              VanRs.ul(
                ~props=[VanRs.attr("class", "todo-list")],
                [
                  VanRs.derived(() => {
                    let items = VanRs.get(visibleTodos)
                    if items->Array.length == 0 {
                      VanRs.li(~props=[VanRs.attr("class", "empty")], [VanRs.text("No todos for this filter")])
                    } else {
                      items->Array.map(item => todoItem(todos, item))->VanRs.fragment
                    }
                  }),
                ],
              ),
            ],
          ),
          VanRs.footer(
            ~props=[VanRs.attr("class", "footer"), VanRs.derivedBoolAttr("hidden", () => !VanRs.get(hasTodos))],
            [
              VanRs.span(
                ~props=[VanRs.attr("class", "todo-count")],
                [
                  VanRs.derived(() => {
                    let count = VanRs.get(activeCount)
                    let suffix = count == 1 ? " item left" : " items left"
                    VanRs.text(Int.toString(count) ++ suffix)
                  }),
                ],
              ),
              VanRs.ul(
                ~props=[VanRs.attr("class", "filters")],
                [
                  filterButton(~label="All", ~mode=All, filter),
                  filterButton(~label="Active", ~mode=Active, filter),
                  filterButton(~label="Completed", ~mode=Completed, filter),
                ],
              ),
              VanRs.derived(() =>
                if VanRs.get(hasCompleted) {
                  VanRs.button(
                    ~props=[
                      VanRs.attr("class", "clear-completed"),
                      VanRs.on("click", _event =>
                        VanRs.set(todos, VanRs.get(todos)->Belt.Array.keep(todo => !todo.completed))
                      ),
                    ],
                    [VanRs.text("Clear completed")],
                  )
                } else {
                  VanRs.nullChild
                }
              ),
            ],
          ),
        ],
      ),
    ],
  )
}

let mount = (): unit => {
  switch VanRs.nodeById("app") {
  | Some(root) =>
    ignore(VanRs.add(root, [app()]))
  | None =>
    let body = VanRs.body()
    ignore(VanRs.add(body, [app()]))
  }
}

mount()
