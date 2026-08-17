// JSDOM polyfill: Node.prototype.replaceWith is missing in JSDOM, and vanjs-core
// uses textNode.replaceWith(...) for reactive text updates. This runs once at
// module load, before any test triggers a reactive update.
ignore(%raw(`
(function(){
  if (typeof Node !== "undefined" && !Node.prototype.replaceWith) {
    Node.prototype.replaceWith = function (...nodes) {
      const parent = this.parentNode;
      if (!parent) return;
      const next = this.nextSibling;
      for (const node of nodes) {
        parent.insertBefore(node, next);
      }
      parent.removeChild(this);
    };
  }
})()
`))

open Test
open Assertions

let makeApp = AppForm.makeApp

let withContainerAsync =
  createTestAsyncWith(~setup=DomHelpers.makeContainer, ~teardown=DomHelpers.removeContainer)

withContainerAsync("form mounts with submit disabled", (container, done) => {
  ignore(makeApp(container))

  ignore(VanRsDom.setTimeout(() => {
    switch DomHelpers.querySelector(container, ".form-submit") {
    | Some(submitBtn) =>
      switch DomHelpers.getAttribute(submitBtn, "disabled") {
      | Some(_) => () // attribute present = disabled
      | None => failWith("Expected disabled attribute on submit button")
      }
    | None => failWith("Expected .form-submit element")
    }

    switch DomHelpers.querySelector(container, ".form-success") {
    | Some(success) =>
      switch DomHelpers.getAttribute(success, "hidden") {
      | Some(_) => ()
      | None => failWith("Expected hidden attribute on success element")
      }
    | None => failWith("Expected .form-success element")
    }

    done()
  }, 0))
})

withContainerAsync("short name shows the name error", (container, done) => {
  ignore(makeApp(container))

  ignore(VanRsDom.setTimeout(() => {
    DomHelpers.setInputValue(container, ".name-input", "A")
    DomHelpers.dispatchInputEvent(container, ".name-input")

    ignore(VanRsDom.setTimeout(() => {
      switch DomHelpers.querySelector(container, ".name-error") {
      | Some(nameError) =>
        switch DomHelpers.getAttribute(nameError, "hidden") {
        | Some(_) => failWith("Name error should be visible (no hidden attr)")
        | None => () // visible: hidden attr absent
        }
      | None => failWith("Expected .name-error element")
      }

      // Fix the name
      DomHelpers.setInputValue(container, ".name-input", "Ada")
      DomHelpers.dispatchInputEvent(container, ".name-input")

      ignore(VanRsDom.setTimeout(() => {
        switch DomHelpers.querySelector(container, ".name-error") {
        | Some(nameError) =>
          switch DomHelpers.getAttribute(nameError, "hidden") {
          | Some(_) => ()
          | None => failWith("Name error should be hidden after valid name")
          }
        | None => failWith("Expected .name-error element")
        }
        done()
      }, 0))
    }, 0))
  }, 0))
})

withContainerAsync("terms error appears after unchecking", (container, done) => {
  ignore(makeApp(container))

  ignore(VanRsDom.setTimeout(() => {
    switch DomHelpers.querySelector(container, ".terms-check") {
    | Some(termsCheck) =>
      // Check then uncheck
      DomHelpers.click(termsCheck)
      ignore(VanRsDom.setTimeout(() => {
        DomHelpers.click(termsCheck) // uncheck
        ignore(VanRsDom.setTimeout(() => {
          switch DomHelpers.querySelector(container, ".terms-error") {
          | Some(termsError) =>
            switch DomHelpers.getAttribute(termsError, "hidden") {
            | Some(_) => failWith("Terms error should be visible after unchecking")
            | None => () // visible
            }
          | None => failWith("Expected .terms-error element")
          }

          // Check again - error should hide
          DomHelpers.click(termsCheck)
          ignore(VanRsDom.setTimeout(() => {
            switch DomHelpers.querySelector(container, ".terms-error") {
            | Some(termsError) =>
              switch DomHelpers.getAttribute(termsError, "hidden") {
              | Some(_) => ()
              | None => failWith("Terms error should be hidden after checking")
              }
            | None => failWith("Expected .terms-error element")
            }
            done()
          }, 0))
        }, 0))
      }, 0))
    | None => failWith("Expected .terms-check element")
    }
  }, 0))
})

withContainerAsync("full valid flow shows success", (container, done) => {
  ignore(makeApp(container))

  ignore(VanRsDom.setTimeout(() => {
    // Set valid name
    DomHelpers.setInputValue(container, ".name-input", "Ada")
    DomHelpers.dispatchInputEvent(container, ".name-input")

    ignore(VanRsDom.setTimeout(() => {
      // Check terms
      switch DomHelpers.querySelector(container, ".terms-check") {
      | Some(termsCheck) => DomHelpers.click(termsCheck)
      | None => failWith("Expected .terms-check element")
      }

      ignore(VanRsDom.setTimeout(() => {
        // Submit should not be disabled now
        switch DomHelpers.querySelector(container, ".form-submit") {
        | Some(submitBtn) =>
          switch DomHelpers.getAttribute(submitBtn, "disabled") {
          | Some(_) => failWith("Submit should not be disabled with valid form")
          | None => () // enabled
          }
        | None => failWith("Expected .form-submit element")
        }

        // Click submit
        switch DomHelpers.querySelector(container, ".form-submit") {
        | Some(submitBtn) => DomHelpers.click(submitBtn)
        | None => failWith("Expected .form-submit element")
        }

        ignore(VanRsDom.setTimeout(() => {
          switch DomHelpers.querySelector(container, ".form-success") {
          | Some(success) =>
            switch DomHelpers.getAttribute(success, "hidden") {
            | Some(_) => failWith("Success should be visible after submit")
            | None => () // visible
            }
          | None => failWith("Expected .form-success element")
          }
          done()
        }, 0))
      }, 0))
    }, 0))
  }, 0))
})

withContainerAsync("disabled submit blocks success", (container, done) => {
  ignore(makeApp(container))

  ignore(VanRsDom.setTimeout(() => {
    // Click submit directly (should be disabled)
    switch DomHelpers.querySelector(container, ".form-submit") {
    | Some(submitBtn) => DomHelpers.click(submitBtn)
    | None => failWith("Expected .form-submit element")
    }

    ignore(VanRsDom.setTimeout(() => {
      switch DomHelpers.querySelector(container, ".form-success") {
      | Some(success) =>
        switch DomHelpers.getAttribute(success, "hidden") {
        | Some(_) => ()
        | None => failWith("Success should NOT appear when submit is disabled")
        }
      | None => failWith("Expected .form-success element")
      }
      done()
    }, 0))
  }, 0))
})
