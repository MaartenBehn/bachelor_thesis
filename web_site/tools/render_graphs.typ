// Renders the two benchmark graphs with their A/B/C/D markers for the website.
//
//   typst compile --format svg render_graphs.typ "out/page-{p}.svg"
//
// The image width is 14.7cm, matching the thesis text width, so the same
// marker offsets used in the thesis can be reused here.

#set page(width: 14.7cm, height: auto, margin: 0cm)
#set text(size: 11pt)

#let place_marker(dx: relative, dy: relative, body) = place(
  alignment.top,
  dy: dy,
  dx: dx,
  circle({ set align(center + horizon); body }, fill: white, stroke: black, inset: 1pt),
)

// ---------------------------------------------- cave graph (A, B, C markers)
#{
  image("../src/assets/cave_graph.png", width: 100%)
  place_marker(dx: 1.7cm, dy: 1.4cm, [A])
  place_marker(dx: 8.3cm, dy: 0.6cm, [B])
  place_marker(dx: 11.8cm, dy: 0.4cm, [C])
}

#pagebreak()

// ------------------------------------------- island graph (A, B, C, D markers)
#{
  image("../src/assets/full_graph.png", width: 100%)
  place_marker(dx: 0.3cm, dy: 2.3cm, [A])
  place_marker(dx: 5.3cm, dy: 0.6cm, [B])
  place_marker(dx: 4.7cm, dy: 2.6cm, [C])
  place_marker(dx: 12cm, dy: 0.6cm, [D])
}
