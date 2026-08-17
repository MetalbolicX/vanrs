import { test, expect } from "./fixtures.mjs"

const variants = [
  { path: "/index.html", title: "VanRs Examples", bundle: "index.mjs" },
  { path: "/index-jsx.html", title: "VanRs JSX Example", bundle: "main-jsx.mjs" },
]

for (const variant of variants) {
  test.describe(`TodoMVC ${variant.path}`, () => {
    test(`loads its intended bundle (${variant.bundle})`, async ({ page }) => {
      await page.goto(variant.path)
      await expect(page).toHaveTitle(variant.title)
      const src = await page
        .locator("script[type=\"module\"]")
        .getAttribute("src")
      expect(src).toContain(variant.bundle)
    })

    test("renders the initial app", async ({ page }) => {
      await page.goto(variant.path)
      await expect(page.locator(".app-shell")).toBeVisible()
      await expect(page.locator(".card.counter")).toBeVisible()
      await expect(page.locator(".todo-item")).toHaveCount(3)
      await expect(page.locator(".todo-item").first()).toHaveClass(/completed/)
      await expect(page.locator(".todo-count")).toHaveText("2 items left")
    })

    test("adds a todo via Enter", async ({ page }) => {
      await page.goto(variant.path)
      await page.locator("#new-todo-input").fill("E2E-added todo")
      await page.locator("#new-todo-input").press("Enter")
      await expect(page.locator(".todo-item")).toHaveCount(4)
      await expect(page.locator(".todo-item").last()).toContainText(
        "E2E-added todo"
      )
      await expect(page.locator(".todo-count")).toHaveText("3 items left")
      await expect(page.locator("#new-todo-input")).toHaveValue("")
    })

    test("toggles a todo", async ({ page }) => {
      await page.goto(variant.path)
      await page.locator(".todo-item").nth(1).locator(".toggle").click()
      await expect(page.locator(".todo-item").nth(1)).toHaveClass(/completed/)
      await expect(page.locator(".todo-count")).toHaveText("1 item left")
    })

    test("removes a todo", async ({ page }) => {
      await page.goto(variant.path)
      await page.locator(".todo-item").first().locator(".destroy").click()
      await expect(page.locator(".todo-item")).toHaveCount(2)
      await expect(page.locator(".todo-count")).toHaveText("2 items left")
    })

    test("filters All/Active/Completed", async ({ page }) => {
      await page.goto(variant.path)
      const filters = page.locator(".filters button")
      await filters.filter({ hasText: "Active" }).click()
      await expect(page.locator(".todo-item")).toHaveCount(2)
      await expect(filters.filter({ hasText: "Active" })).toHaveAttribute(
        "data-selected", "yes"
      )
      await filters.filter({ hasText: "Completed" }).click()
      await expect(page.locator(".todo-item")).toHaveCount(1)
      await filters.filter({ hasText: "All" }).click()
      await expect(page.locator(".todo-item")).toHaveCount(3)
    })

    test("clears completed", async ({ page }) => {
      await page.goto(variant.path)
      await page.locator(".clear-completed").click()
      await expect(page.locator(".todo-item")).toHaveCount(2)
      await expect(page.locator(".clear-completed")).toHaveCount(0)
    })

    test("counter demo increments and resets", async ({ page }) => {
      await page.goto(variant.path)
      await expect(page.locator(".counter-value")).toHaveText("0")
      await page.locator(".card.counter").getByRole("button", { name: "+1" }).click()
      await page.locator(".card.counter").getByRole("button", { name: "+1" }).click()
      await expect(page.locator(".counter-value")).toHaveText("2")
      await page.locator(".card.counter").getByRole("button", { name: "Reset" }).click()
      await expect(page.locator(".counter-value")).toHaveText("0")
    })
  })
}
