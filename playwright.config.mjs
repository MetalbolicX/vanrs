import { defineConfig, devices } from "@playwright/test"

export default defineConfig({
  testDir: "./e2e",
  timeout: 30_000,
  fullyParallel: true,
  retries: process.env.CI ? 1 : 0,
  use: {
    baseURL: "http://localhost:8321",
    trace: "on-first-retry",
  },
  webServer: {
    // -c-1 disables caching so rebuilt bundles are always served fresh
    command: "npx http-server ./examples -p 8321 -c-1",
    url: "http://localhost:8321",
    reuseExistingServer: !process.env.CI,
    timeout: 15_000,
  },
  projects: [{ name: "chromium", use: { ...devices["Desktop Chrome"] } }],
})
