#!/usr/bin/env node
"use strict";

import { execSync, spawnSync } from "node:child_process";
import { readFileSync, writeFileSync, rmSync, mkdirSync } from "node:fs";
import { join, dirname } from "node:path";
import { fileURLToPath } from "node:url";
import { tmpdir } from "node:os";

const repoRoot = new URL("../", import.meta.url).pathname;
const __filename = fileURLToPath(import.meta.url);
const __dirname = dirname(__filename);

let passed = 0;
let failed = 0;

function check(label, cond) {
  if (cond) {
    console.log(`  PASS: ${label}`);
    passed++;
  } else {
    console.log(`  FAIL: ${label}`);
    failed++;
  }
  return cond;
}

function run(cmd, args, opts = {}) {
  const r = spawnSync(cmd, args, { cwd: repoRoot, stdio: "inherit", ...opts });
  if (r.status !== 0) {
    console.error(`  FAIL: ${cmd} ${args.join(" ")} exited ${r.status}`);
    failed++;
    return false;
  }
  return true;
}

// ── Step 0: ensure library is built (canonical pipeline) ─────────────────────
console.log("\n[0] Building library (pnpm build)...");
if (!run("pnpm", ["build"])) process.exit(1);

// ── Step 1: pack ─────────────────────────────────────────────────────────────
console.log("\n[1] Running pnpm pack...");
let tgzAbs;
try {
  // clean-generated.mjs now writes to stderr so stdout is clean JSON.
  const raw = execSync("pnpm pack --json", {
    cwd: repoRoot,
    encoding: "utf-8",
  });
  const packResult = JSON.parse(raw.trim());
  tgzAbs = join(repoRoot, packResult.filename);
  console.log(`  Tarball: ${tgzAbs}`);
} catch (e) {
  console.error(`  FAIL: pnpm pack failed: ${e.message}`);
  process.exit(1);
}

// ── Step 2: verify tarball contents ─────────────────────────────────────────
console.log("\n[2] Verifying tarball contents...");
const tarList = execSync(`tar -tzf "${tgzAbs}"`, { encoding: "utf-8" })
  .trim()
  .split("\n")
  .filter(Boolean);

// npm/pnpm tarballs include a top-level "package/" prefix
const hasDistMjs = tarList.includes("package/dist/vanrs.mjs");
const hasPkgJson = tarList.includes("package/package.json");
const hasResFiles = tarList.some(f => f.startsWith("package/src/") && f.endsWith(".res"));
const hasResiFiles = tarList.some(f => f.startsWith("package/src/") && f.endsWith(".resi"));
const hasEntryResMjs = tarList.includes("package/src/VanRs.res.mjs");

check("dist/vanrs.mjs present", hasDistMjs);
check("package.json present", hasPkgJson);
check("at least one src/*.res present", hasResFiles);
check("at least one src/*.resi present", hasResiFiles);
check("src/VanRs.res.mjs present (compiled import target)", hasEntryResMjs);

if (failed > 0) {
  console.error(`\nTarball checks failed (${failed}), aborting.`);
  process.exit(1);
}

// ── Step 3: create temp dir ──────────────────────────────────────────────────
const smokeDir = join(
  tmpdir(),
  `vanrs-smoke-${Date.now()}-${Math.random().toString(36).slice(2)}`
);
mkdirSync(smokeDir, { recursive: true });
console.log(`\n[3] Temp dir: ${smokeDir}`);

let smokeFailed = false;

try {
  // ── Consumer A: ReScript consumer ─────────────────────────────────────────
  console.log("\n[4] Setting up Consumer A (ReScript)...");
  const consADir = join(smokeDir, "consumer-a");
  mkdirSync(join(consADir, "src"), { recursive: true });

  writeFileSync(
    join(consADir, "package.json"),
    JSON.stringify(
      {
        name: "smoke-consumer",
        version: "0.0.0",
        private: true,
        type: "module",
        devDependencies: {
          rescript: "^12.3.0",
          "@rescript/runtime": "^12.3.0",
          "vanjs-core": "^1.6.1",
        },
        dependencies: {
          vanrs: `file:${tgzAbs}`,
        },
      },
      null,
      2
    )
  );

  writeFileSync(
    join(consADir, "rescript.json"),
    JSON.stringify(
      {
        name: "smoke-consumer",
        sources: [{ dir: "src" }],
        "package-specs": { module: "esmodule", inSource: true },
        suffix: ".res.mjs",
        jsx: { version: 4 },
        dependencies: ["vanrs"],
      },
      null,
      2
    )
  );

  writeFileSync(
    join(consADir, "src/Main.res"),
    `// @ts-check
open VanRs;

let s = VanRs.state(1);
let d = VanRs.derive(() => VanRs.get(s) * 2);

let derivedVal = VanRs.get(d);
if (derivedVal != 2) {
  failwith("ReScript derive failed: expected 2, got " ++ Belt.Int.toString(derivedVal));
};

let safe = VanRs.safeUrl("javascript:alert(1)");
if (safe == "javascript:alert(1)") {
  failwith("ReScript safeUrl failed: javascript: URL was not blocked");
};

Js.log("PASS: ReScript consumer");
`
  );

  console.log("\n[4a] Installing Consumer A...");
  const instA = spawnSync("pnpm", ["install", "--ignore-scripts=false"], {
    cwd: consADir,
    stdio: "inherit",
  });
  if (instA.status !== 0) {
    console.error("  FAIL: Consumer A pnpm install failed");
    failed++;
    smokeFailed = true;
  }

  if (!smokeFailed) {
    console.log("\n[4b] Building Consumer A...");
    const buildA = spawnSync("npx", ["rescript", "build"], {
      cwd: consADir,
      stdio: "inherit",
    });
    if (buildA.status !== 0) {
      console.error("  FAIL: Consumer A rescript build failed");
      failed++;
      smokeFailed = true;
    }
  }

  if (!smokeFailed) {
    console.log("\n[4c] Running Consumer A...");
    const runA = spawnSync("node", ["src/Main.res.mjs"], {
      cwd: consADir,
      stdio: "inherit",
    });
    if (runA.status !== 0) {
      console.error("  FAIL: Consumer A run failed");
      failed++;
      smokeFailed = true;
    }
  }

  // ── Consumer B: plain ESM JavaScript consumer ─────────────────────────────
  console.log("\n[5] Setting up Consumer B (ESM)...");
  const consBDir = join(smokeDir, "consumer-b");
  mkdirSync(join(consBDir, "src"), { recursive: true });

  writeFileSync(
    join(consBDir, "package.json"),
    JSON.stringify(
      {
        name: "smoke-consumer-esm",
        version: "0.0.0",
        private: true,
        type: "module",
        dependencies: {
          vanrs: `file:${tgzAbs}`,
          "vanjs-core": "^1.6.1",
        },
      },
      null,
      2
    )
  );

  writeFileSync(
    join(consBDir, "src/main.mjs"),
    `import { state, derive, get, safeUrl } from "vanrs";

const s = state(1);
const d = derive(() => get(s) * 2);

const derivedVal = get(d);
if (derivedVal !== 2) {
  throw new Error(\`ESM derive failed: expected 2, got \${derivedVal}\`);
}

const safe = safeUrl("javascript:alert(1)");
if (safe === "javascript:alert(1)") {
  throw new Error("ESM safeUrl failed: javascript: URL was not blocked");
}

console.log("PASS: ESM consumer");
`
  );

  console.log("\n[5a] Installing Consumer B...");
  const instB = spawnSync("pnpm", ["install"], {
    cwd: consBDir,
    stdio: "inherit",
  });
  if (instB.status !== 0) {
    console.error("  FAIL: Consumer B pnpm install failed");
    failed++;
    smokeFailed = true;
  }

  if (!smokeFailed) {
    console.log("\n[5b] Running Consumer B...");
    const runB = spawnSync("node", ["src/main.mjs"], {
      cwd: consBDir,
      stdio: "inherit",
    });
    if (runB.status !== 0) {
      console.error("  FAIL: Consumer B run failed");
      failed++;
      smokeFailed = true;
    }
  }

  // ── Consumer C: ReScript frontend (JSX v4 + JSDOM) ─────────────────────────
  console.log("\n[6] Setting up Consumer C (ReScript frontend with JSX v4)...");
  const consCDir = join(smokeDir, "consumer-c");
  mkdirSync(join(consCDir, "src"), { recursive: true });

  writeFileSync(
    join(consCDir, "package.json"),
    JSON.stringify(
      {
        name: "smoke-consumer-c",
        version: "0.0.0",
        private: true,
        type: "module",
        devDependencies: {
          rescript: "^12.3.0",
          "@rescript/runtime": "^12.3.0",
          "vanjs-core": "^1.6.1",
          jsdom: "^24.0.0",
        },
        dependencies: {
          vanrs: `file:${tgzAbs}`,
        },
      },
      null,
      2
    )
  );

  writeFileSync(
    join(consCDir, "rescript.json"),
    JSON.stringify(
      {
        name: "smoke-consumer-c",
        sources: [{ dir: "src" }],
        "package-specs": { module: "esmodule", inSource: true },
        suffix: ".res.mjs",
        jsx: { version: 4, module: "VanRsJsx" },
        dependencies: ["vanrs"],
      },
      null,
      2
    )
  );

  // App.res — a functional component using direct VanRs element construction
  writeFileSync(
    join(consCDir, "src/App.res"),
    `// @ts-check
open VanRs;

// A simple card component built from VanRs element constructors
let makeCard = (~name: string, ~count: VanRs.state<int>): VanRs.child => {
  VanRs.section(
    ~props=[VanRs.attr("class", "card")],
    [
      VanRs.h1([VanRs.text("Hello, " ++ name ++ "!")]),
      VanRs.p([VanRs.stateInt(count)]),
      VanRs.button(
        ~props=[
          VanRs.attr("class", "inc-btn"),
          VanRs.on("click", _event => VanRs.set(count, VanRs.get(count) + 1)),
        ],
        [VanRs.text("Increment")],
      ),
    ],
  )
}
`
  );

  // Main.res — mounts the component to JSDOM body
  writeFileSync(
    join(consCDir, "src/Main.res"),
    `// @ts-check
open VanRs;
open App;

let counter = VanRs.state(0);

// Build a tree with raw VanRs elements + the component
let tree = VanRs.div(
  ~props=[VanRs.attr("class", "app-root")],
  [
    VanRs.h1([VanRs.text("VanRs Frontend Test")]),
    App.makeCard(~name="World", ~count=counter),
  ],
);

// This runs at import time — JSDOM will have already set document.body
let _ = VanRs.add(VanRs.body(), [tree]);

// Trigger one state update to prove reactivity works
VanRs.set(counter, 42);
`
  );

  // run.mjs — JSDOM bootstrap that sets browser globals before importing Main
  writeFileSync(
    join(consCDir, "run.mjs"),
    `import { JSDOM } from "jsdom";

// Set up a JSDOM environment with the globals ReScript / vanrs expects
const dom = new JSDOM("<!DOCTYPE html><html><body></body></html>", {
  url: "http://localhost/",
});

const { window } = dom;
global.window = window;
global.document = window.document;
global.Node = window.Node;
global.Element = window.Element;
global.HTMLElement = window.HTMLElement;
global.CustomEvent = window.CustomEvent;
global.Event = window.Event;
global.getComputedStyle = window.getComputedStyle;
global.MutationObserver = window.MutationObserver;
// Node 24+ has navigator on globalThis with only a getter — use defineProperty
Object.defineProperty(globalThis, "navigator", {
  value: window.navigator,
  writable: true,
  configurable: true,
});

// Now import the compiled ReScript — it will use document.body immediately
await import("./src/Main.res.mjs");

// Assertions — verify the DOM was rendered correctly
const h1 = document.querySelector(".card h1");
const p = document.querySelector(".card p");
const btn = document.querySelector(".inc-btn");

if (!h1) throw new Error("FAIL: .card h1 not found");
if (!p) throw new Error("FAIL: .card p not found");
if (!btn) throw new Error("FAIL: .inc-btn not found");

const h1Text = h1.textContent;
const pText = p.textContent;

if (!h1Text.includes("Hello, World!")) {
  throw new Error(\`FAIL: h1 text mismatch — got: "\${h1Text}"\`);
}

// After the import, counter was set to 42
if (!pText.includes("42")) {
  throw new Error(\`FAIL: p text should contain count 42 after set — got: "\${pText}"\`);
}

console.log("PASS: ReScript frontend consumer");
`
  );

  console.log("\n[6a] Installing Consumer C...");
  const instC = spawnSync("pnpm", ["install", "--ignore-scripts=false"], {
    cwd: consCDir,
    stdio: "inherit",
  });
  if (instC.status !== 0) {
    console.error("  FAIL: Consumer C pnpm install failed");
    failed++;
    smokeFailed = true;
  }

  if (!smokeFailed) {
    console.log("\n[6b] Building Consumer C...");
    const buildC = spawnSync("npx", ["rescript", "build"], {
      cwd: consCDir,
      stdio: "inherit",
    });
    if (buildC.status !== 0) {
      console.error("  FAIL: Consumer C rescript build failed");
      failed++;
      smokeFailed = true;
    }
  }

  if (!smokeFailed) {
    console.log("\n[6c] Running Consumer C...");
    const runC = spawnSync("node", ["run.mjs"], {
      cwd: consCDir,
      stdio: "inherit",
    });
    if (runC.status !== 0) {
      console.error("  FAIL: Consumer C run failed");
      failed++;
      smokeFailed = true;
    }
  }
} finally {
  // ── Cleanup ───────────────────────────────────────────────────────────────
  console.log(`\n[7] Cleaning up...`);
  rmSync(smokeDir, { recursive: true, force: true });
  rmSync(tgzAbs, { force: true });
}

if (failed > 0) {
  console.error(`\nSMOKE FAILED (${failed} check(s) failed).`);
  process.exit(1);
}

console.log("\nSMOKE OK");
process.exit(0);
