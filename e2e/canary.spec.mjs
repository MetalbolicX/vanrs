import { test, expect } from "./fixtures.mjs"

test("canary: harness serves the JSX example", async ({ page }) => {
  await page.goto("/index-jsx.html")
  await expect(page).toHaveTitle("VanRs JSX Example")
  await expect(page.locator(".app-shell")).toBeVisible()
})
