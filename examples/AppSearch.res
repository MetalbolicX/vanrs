type inputElement

@get external target: VanRs.event => option<inputElement> = "target"
@get external value: inputElement => string = "value"
@send external toLowerCase: string => string = "toLowerCase"
@send external includes: (string, string) => bool = "includes"

let readInputValue = (event: VanRs.event): string =>
  switch target(event) {
  | Some(input) => value(input)
  | None => ""
  }

let languages = [
  "ReScript",
  "JavaScript",
  "TypeScript",
  "ReasonML",
  "OCaml",
  "Rust",
  "Scheme",
  "Swift",
]

let app = (): VanRs.child => {
  let query = VanRs.state("")

  let matches = VanRs.derive(() => {
    let q = VanRs.get(query)
    if q == "" {
      languages
    } else {
      languages->Array.filter(lang => lang->toLowerCase->includes(q->toLowerCase))
    }
  })

  let countText = VanRs.derive(() => {
    let n = VanRs.get(matches)->Array.length
    Int.toString(n) ++ " of 8 shown"
  })

  let isEmpty = VanRs.derive(() => VanRs.get(matches)->Array.length == 0)

  VanRs.div(
    ~props=[VanRs.attr("class", "search-demo")],
    [
      VanRs.h2([VanRs.text("Search languages")]),
      VanRs.input(
        ~props=[
          VanRs.attr("class", "search-input"),
          VanRs.attr("type", "text"),
          VanRs.attr("placeholder", "Type to filter…"),
          VanRs.on("input", event => VanRs.set(query, readInputValue(event))),
        ],
      ),
      VanRs.span(
        ~props=[VanRs.attr("class", "result-count")],
        [VanRs.derived(() => VanRs.text(VanRs.get(countText)))],
      ),
      VanRs.ul(
        ~props=[VanRs.attr("class", "search-list")],
        [
          VanRs.derived(() =>
            VanRs.get(matches)
            ->Array.map(lang =>
              VanRs.li(
                ~props=[VanRs.attr("class", "search-item")],
                [VanRs.text(lang)],
              )
            )
            ->VanRs.fragment
          ),
        ],
      ),
      VanRs.p(
        ~props=[VanRs.attr("class", "empty-state"), VanRs.derivedBoolAttr("hidden", () => !VanRs.get(isEmpty))],
        [VanRs.text("No matches")],
      ),
    ],
  )
}

let makeApp = (container: VanRs.element): VanRs.element =>
  VanRs.add(container, [app()])
