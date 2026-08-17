import { test, expect } from "./fixtures.mjs"

test.beforeEach(async ({ page }) => {
  await page.goto("/index-form.html")
})

test("submit starts disabled and errors appear after touching", async ({ page }) => {
  await expect(page.locator(".form-demo")).toBeVisible()
  await expect(page.locator(".form-submit")).toBeDisabled()
  await expect(page.locator(".name-error")).toBeHidden()
  await expect(page.locator(".terms-error")).toBeHidden()

  await page.locator(".name-input").fill("A")
  await expect(page.locator(".name-error")).toBeVisible()
  await expect(page.locator(".form-submit")).toBeDisabled()

  await page.locator(".name-input").fill("Ada")
  await expect(page.locator(".name-error")).toBeHidden()
  await expect(page.locator(".form-submit")).toBeDisabled() // terms still off
})

test("terms error appears only after interacting with the checkbox", async ({ page }) => {
  await expect(page.locator(".terms-error")).toBeHidden()
  await page.locator(".terms-check").check()
  await expect(page.locator(".terms-error")).toBeHidden()
  await page.locator(".terms-check").uncheck()
  await expect(page.locator(".terms-error")).toBeVisible()
})

test("valid form submits and shows success", async ({ page }) => {
  await page.locator(".name-input").fill("Ada")
  await page.locator(".terms-check").check()
  await expect(page.locator(".form-submit")).toBeEnabled()
  await expect(page.locator(".form-success")).toBeHidden()

  await page.locator(".form-submit").click()
  await expect(page.locator(".form-success")).toBeVisible()
})

test("submitting a valid form then invalidating the name hides nothing retroactively", async ({ page }) => {
  await page.locator(".name-input").fill("Ada")
  await page.locator(".terms-check").check()
  await page.locator(".form-submit").click()
  await expect(page.locator(".form-success")).toBeVisible()

  await page.locator(".name-input").fill("A")
  await expect(page.locator(".form-success")).toBeVisible() // success persists
  await expect(page.locator(".name-error")).toBeVisible()
})
