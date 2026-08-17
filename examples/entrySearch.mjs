import { makeApp } from "./AppSearch.res.mjs"

const container = document.getElementById("app")
if (container) {
  makeApp(container)
}
