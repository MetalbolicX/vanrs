type inputElement

@get external target: VanRs.event => option<inputElement> = "target"
@get external value: inputElement => string = "value"
@send external preventDefault: VanRs.event => unit = "preventDefault"
@send external trim: string => string = "trim"
@get external checked: inputElement => bool = "checked"

let readInputValue = (event: VanRs.event): string =>
  switch target(event) {
  | Some(input) => value(input)
  | None => ""
  }

let app = (): VanRs.child => {
  let name = VanRs.state("")
  let nameTouched = VanRs.state(false)
  let terms = VanRs.state(false)
  let termsTouched = VanRs.state(false)
  let submitted = VanRs.state(false)

  let nameValid = (): bool => {
    let n = VanRs.get(name)->trim
    String.length(n) >= 2
  }

  let nameErrorVisible = (): bool => {
    let touched = VanRs.get(nameTouched)
    let invalid = !(nameValid())
    touched && invalid
  }

  let termsErrorVisible = (): bool => {
    let touched = VanRs.get(termsTouched)
    let unchecked = !(VanRs.get(terms))
    touched && unchecked
  }

  let formValid = (): bool => nameValid() && VanRs.get(terms)

  let handleNameInput = (event: VanRs.event): unit => {
    VanRs.set(name, readInputValue(event))
    VanRs.set(nameTouched, true)
  }

  let handleTermsClick = (event: VanRs.event): unit => {
    switch target(event) {
    | Some(el) => {
        VanRs.set(terms, checked(el))
        VanRs.set(termsTouched, true)
      }
    | None => ()
    }
  }

  let handleSubmit = (event: VanRs.event): unit => {
    preventDefault(event)
    if formValid() {
      VanRs.set(submitted, true)
    }
  }

  VanRs.div(
    ~props=[VanRs.attr("class", "form-demo")],
    [
      VanRs.h2([VanRs.text("Sign up")]),
      VanRs.form(
        ~props=[
          VanRs.attr("class", "signup-form"),
          VanRs.on("submit", handleSubmit),
        ],
        [
          VanRs.label(
            ~props=[VanRs.attr("class", "name-label")],
            [
              VanRs.text("Name"),
              VanRs.input(
                ~props=[
                  VanRs.attr("class", "name-input"),
                  VanRs.attr("type", "text"),
                  VanRs.on("input", handleNameInput),
                ],
              ),
            ],
          ),
          VanRs.p(
            ~props=[
              VanRs.attr("class", "name-error"),
              VanRs.derivedBoolAttr("hidden", () => !(nameErrorVisible())),
            ],
            [VanRs.text("Name needs at least 2 characters")],
          ),
          VanRs.label(
            ~props=[VanRs.attr("class", "terms-label")],
            [
              VanRs.text("I agree to the terms"),
              VanRs.input(
                ~props=[
                  VanRs.attr("class", "terms-check"),
                  VanRs.attr("type", "checkbox"),
                  VanRs.on("click", handleTermsClick),
                ],
              ),
            ],
          ),
          VanRs.p(
            ~props=[
              VanRs.attr("class", "terms-error"),
              VanRs.derivedBoolAttr("hidden", () => !(termsErrorVisible())),
            ],
            [VanRs.text("You must accept the terms")],
          ),
          VanRs.button(
            ~props=[
              VanRs.attr("class", "form-submit"),
              VanRs.attr("type", "submit"),
              VanRs.derivedBoolAttr("disabled", () => !(formValid())),
            ],
            [VanRs.text("Create account")],
          ),
        ],
      ),
      VanRs.p(
        ~props=[
          VanRs.attr("class", "form-success"),
          VanRs.derivedBoolAttr("hidden", () => !(VanRs.get(submitted))),
        ],
        [VanRs.text("Account created!")],
      ),
    ],
  )
}

let makeApp = (container: VanRs.element): VanRs.element =>
  VanRs.add(container, [app()])
