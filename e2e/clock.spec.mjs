import { test, expect } from "./fixtures.mjs"

test("clock starts at zero and ticks up in real time", async ({ page }) => {
  await page.goto("/index-clock.html")
  const value = page.locator(".clock-value")
  await expect(value).toHaveText("0")

  // Poll until the value is at least 2 — tolerant of slow CI, no exact
  // timing assertion (flaky by nature).
  await expect
    .poll(async () => await value.textContent(), { timeout: 8_000 })
    .toMatch(/^[2-9]$/)
})
