// Runs before the first paint, so the page opens on the art's background color.
// It is a file because the Content-Security-Policy blocks inline scripts.
// Colors: the 800 shade of each hue in src/palettes.ts.
const colors = [
  "#c62828",
  "#ad1457",
  "#6a1b9a",
  "#4527a0",
  "#283593",
  "#1565c0",
  "#0277bd",
  "#00838f",
  "#00695c",
  "#2e7d32",
  "#558b2f",
  "#9e9d24",
  "#f9a825",
  "#ff8f00",
  "#ef6c00",
  "#d84315",
]
const background = colors[Math.floor(Math.random() * colors.length)]
document.documentElement.style.backgroundColor = background
// AppComponent uses this as the background of the first palette.
document.documentElement.dataset.background = background
