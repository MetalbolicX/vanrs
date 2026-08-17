import { test, expect } from "./fixtures.mjs"

test.beforeEach(async ({ page }) => {
  await page.goto("/index-search.html")
})

test("shows the full list initially", async ({ page }) => {
  await expect(page.locator(".search-demo")).toBeVisible()
  await expect(page.locator(".search-item")).toHaveCount(8)
  await expect(page.locator(".result-count")).toHaveText("8 of 8 shown")
  await expect(page.locator(".empty-state")).toBeHidden()
})

test("narrows as you type and matches case-insensitively", async ({ page }) => {
  const input = page.locator(".search-input")
  await input.fill("s")
  await expect(page.locator(".search-item")).toHaveCount(7)
  await expect(page.locator(".result-count")).toHaveText("7 of 8 shown")

  await input.fill("Res")
  await expect(page.locator(".search-item")).toHaveCount(1)
  await expect(page.locator(".search-item").first()).toHaveText("ReScript")

  await input.fill("res")
  await expect(page.locator(".search-item")).toHaveCount(1)
})

test("empty state appears and clears on typing", async ({ page }) => {
  const input = page.locator(".search-input")
  await input.fill("zzz")
  await expect(page.locator(".search-item")).toHaveCount(0)
  await expect(page.locator(".empty-state")).toBeVisible()
  await expect(page.locator(".result-count")).toHaveText("0 of 8 shown")

  // Restore via clear() (fires input event) instead of fill("") which does not.
  await input.clear()
  await expect(page.locator(".search-item")).toHaveCount(8)
  await expect(page.locator(".empty-state")).toBeHidden()
})
