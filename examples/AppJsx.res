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

let todoItem = (todosState: VanRs.state<array<todo>>, item: todo): VanRsJsx.element => {
  let itemClass = item.completed ? "todo-item completed" : "todo-item"

  <li className=itemClass>
    <div className="view">
      <input
        className="toggle"
        type_="checkbox"
        checked={item.completed}
        onClick={_event => {
          let next = VanRs.get(todosState)->Array.map(todo =>
            if todo.id == item.id {
              {...todo, completed: !todo.completed}
            } else {
              todo
            }
          )
          VanRs.set(todosState, next)
        }}
      />
      <span className="label"> {VanRs.text(item.title)} </span>
      <button
        className="destroy"
        onClick={_event => {
          let next = VanRs.get(todosState)->Array.filter(todo => todo.id != item.id)
          VanRs.set(todosState, next)
        }}
      >
        {VanRs.text("Delete")}
      </button>
    </div>
  </li>
}

let filterButton = (
  ~label: string,
  ~mode: filterMode,
  filterState: VanRs.state<filterMode>,
): VanRsJsx.element => {
  <li>
    <button
      dataSelected={() => VanRs.get(filterState) == mode ? "yes" : "no"}
      onClick={_event => VanRs.set(filterState, mode)}
    >
      {VanRs.text(label)}
    </button>
  </li>
}

let app = (): VanRsJsx.element => {
  let nextId = ref(4)

  let counter = VanRs.state(0)

  let todos = VanRs.state([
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
    | Active => allTodos->Array.filter(todo => !todo.completed)
    | Completed => allTodos->Array.filter(todo => todo.completed)
    }
  })

  let hasTodos = VanRs.derive(() => VanRs.get(todos)->Array.length > 0)
  let hasCompleted = VanRs.derive(() => VanRs.get(todos)->Array.some(todo => todo.completed))
  let activeCount = VanRs.derive(() =>
    VanRs.get(todos)->Array.filter(todo => !todo.completed)->Array.length
  )

  let addTodo = (): unit => {
    let title = VanRs.get(newTodo)->trim
    if title != "" {
      let id = nextId.contents
      nextId.contents = nextId.contents + 1
      let next = [...VanRs.get(todos), {id, title, completed: false}]
      VanRs.set(todos, next)
      VanRs.set(newTodo, "")
      clearNewTodoInput()
    }
  }

  let todoListChild = VanRs.derived(() => {
    let items = VanRs.get(visibleTodos)
    if items->Array.length == 0 {
      <li className="empty"> {VanRs.text("No todos for this filter")} </li>
    } else {
      VanRsJsx.array(items->Array.map(item => todoItem(todos, item)))
    }
  })

  let todoCountChild = VanRs.derived(() => {
    let count = VanRs.get(activeCount)
    let suffix = count == 1 ? " item left" : " items left"
    VanRs.text(Int.toString(count) ++ suffix)
  })

  let clearCompletedChild = VanRs.derived(() =>
    if VanRs.get(hasCompleted) {
      <button
        className="clear-completed"
        onClick={_event =>
          VanRs.set(todos, VanRs.get(todos)->Array.filter(todo => !todo.completed))}
      >
        {VanRs.text("Clear completed")}
      </button>
    } else {
      VanRsJsx.null
    }
  )

  <div className="app-shell">
    <section className="card counter">
      <h2 className="counter-title"> {VanRs.text("Counter")} </h2>
      <button onClick={_event => VanRs.set(counter, VanRs.get(counter) - 1)}>
        {VanRs.text("-1")}
      </button>
      <span className="counter-value"> {VanRs.stateInt(counter)} </span>
      <button onClick={_event => VanRs.set(counter, VanRs.get(counter) + 1)}>
        {VanRs.text("+1")}
      </button>
      <button onClick={_event => VanRs.set(counter, 0)}> {VanRs.text("Reset")} </button>
    </section>
    <section className="card todomvc">
      <header className="todomvc-header">
        <h1> {VanRs.text("Todos")} </h1>
        <form
          className="todo-form"
          onSubmit={event => {
            preventDefault(event)
            addTodo()
          }}
        >
          <input
            id="new-todo-input"
            className="new-todo"
            type_="text"
            placeholder="What needs to be done?"
            onInput={event => VanRs.set(newTodo, readInputValue(event))}
          />
          <button type_="submit"> {VanRs.text("Add")} </button>
        </form>
      </header>
      <main className="main" hidden={() => !VanRs.get(hasTodos)}>
        <ul className="todo-list"> {todoListChild} </ul>
      </main>
      <footer className="footer" hidden={() => !VanRs.get(hasTodos)}>
        <span className="todo-count"> {todoCountChild} </span>
        <ul className="filters">
          {filterButton(~label="All", ~mode=All, filter)}
          {filterButton(~label="Active", ~mode=Active, filter)}
          {filterButton(~label="Completed", ~mode=Completed, filter)}
        </ul>
        {clearCompletedChild}
      </footer>
    </section>
  </div>
}

let makeApp = (container: VanRs.element): VanRs.element => {
  VanRs.add(container, [app()])
}
