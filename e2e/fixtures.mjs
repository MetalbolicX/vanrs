import { test as base, expect } from "@playwright/test"

// Every spec imports { test, expect } from "./fixtures.mjs" — never from
// "@playwright/test" directly. The overridden `page` fixture fails the test
// if the browser reported any page error or console.error while it ran.
// This is the assertion that proves "the compiled JS works on the frontend".
export const test = base.extend({
  page: async ({ page }, use) => {
    const errors = []
    page.on("pageerror", error => errors.push(`pageerror: ${error.message}`))
    page.on("console", msg => {
      if (msg.type() !== "error") return
      const text = msg.text()
      // Ignore favicon 404 — every page emits one and the harness shouldn't fail on it.
      if (text.includes("favicon")) return
      errors.push(`console.error: ${text}`)
    })
    await use(page)
    expect(errors, `Browser errors detected:\n${errors.join("\n")}`).toEqual([])
  },
})

export { expect }
