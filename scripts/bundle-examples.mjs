// Bundles every examples/entry*.mjs with deno, writing the output next to it.
// Legacy names keep their historical outputs; new entries follow
// entry<Name>.mjs -> bundle-<name>.mjs (kebab-case).
import { readdirSync } from "node:fs"
import { spawnSync } from "node:child_process"
import { join } from "node:path"

const examplesDir = join(process.cwd(), "examples")
const legacyOutputs = {
  "entry.mjs": "index.mjs",
  "entryJsx.mjs": "main-jsx.mjs",
}

const kebab = s => s.replace(/([a-z0-9])([A-Z])/g, "$1-$2").toLowerCase()

const entries = readdirSync(examplesDir)
  .filter(name => /^entry(\.mjs|[A-Z].*\.mjs)$/.test(name))
  .sort()

if (entries.length === 0) {
  console.error("No examples/entry*.mjs found — nothing to bundle")
  process.exit(1)
}

let failed = false
for (const entry of entries) {
  const stem = entry.replace(/^entry/, "").replace(/\.mjs$/, "")
  const output = legacyOutputs[entry] ?? `bundle-${kebab(stem)}.mjs`
  console.log(`[bundle] ${entry} -> examples/${output}`)
  const result = spawnSync(
    "deno",
    ["bundle", "-o", join("examples", output), join("examples", entry)],
    { stdio: "inherit" }
  )
  if (result.status !== 0) {
    console.error(`[bundle] FAIL: ${entry} (is deno >= 2 installed?)`)
    failed = true
  }
}
process.exit(failed ? 1 : 0)
