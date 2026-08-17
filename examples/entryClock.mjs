import { makeApp } from "./AppClock.res.mjs"

var container = document.getElementById("app")
if (container) makeApp(container)
