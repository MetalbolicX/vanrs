import { test, expect } from "./fixtures.mjs"

const SVG_NS = "http://www.w3.org/2000/svg"

test.beforeEach(async ({ page }) => {
  await page.goto("/index-svg.html")
})

test("renders svg elements in the SVG namespace", async ({ page }) => {
  const svg = page.locator(".svg-demo svg.demo-svg")
  await expect(svg).toBeVisible()
  for (const sel of ["circle", "rect", "path"]) {
    await expect(svg.locator(sel)).toHaveCount(1)
  }
  const uris = await page.evaluate(() => {
    const els = document.querySelectorAll(
      ".svg-demo svg, .svg-demo svg *"
    )
    return [...els].map(el => el.namespaceURI)
  })
  expect(uris).toHaveLength(4)
  expect(new Set(uris)).toEqual(new Set([SVG_NS]))
})

test("radius updates reactively from both controls", async ({ page }) => {
  const circle = page.locator(".svg-demo circle")
  await expect(circle).toHaveAttribute("r", "20")
  await expect(page.locator(".radius-value")).toHaveText("20")

  await page.locator("button.grow").click()
  await expect(circle).toHaveAttribute("r", "24")
  await expect(page.locator(".radius-value")).toHaveText("24")

  await page.locator("button.shrink").click()
  await page.locator("button.shrink").click()
  await page.locator("button.shrink").click()
  await page.locator("button.shrink").click()
  await page.locator("button.shrink").click()
  await expect(circle).toHaveAttribute("r", "4")
  await expect(page.locator(".radius-value")).toHaveText("4")
})