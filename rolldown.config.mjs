"use strict";
import { defineConfig } from "rolldown";
import { join } from "node:path";

const dirname = import.meta.dirname ?? ".";

export default defineConfig({
  input: join(dirname, "src", "VanRs.res.mjs"),
  output: {
    format: "es",
    file: join(dirname, "dist", "vanrs.mjs"),
    minify: true,
  },
  platform: "browser",
  external: [/^@rescript\/runtime$/],
});
