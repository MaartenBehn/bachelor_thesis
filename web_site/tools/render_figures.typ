// Renders the result plots for the website.
// Each item is placed on its own auto-sized page and exported as SVG:
//
//   typst compile --format svg render_figures.typ "out/page-{p}.svg"
//
// The generated files are then copied to web_site/ under descriptive names.

#import "@preview/lilaq:0.6.0" as lq

#set page(width: 16cm, height: auto, margin: 0.3cm)
#set text(size: 9pt)

// ---------------------------------------------------------------- cave plots
#figure(
  grid(
    columns: 2,
    gutter: 0.6cm,
    lq.diagram(
      lq.hviolin(
        (17.66, 17.65, 12.94, 16.18, 17.02, 11.67, 10.80, 19.64, 19.07, 13.62, 10.61, 17.53),
        (8.74, 8.07, 7.58, 14.08, 16.04, 12.76, 11.97, 16.01, 13.56, 10.66, 15.89, 11.94),
        (11.86, 12.73, 7.33, 12.99, 5.36, 7.17, 6.65, 11.23, 7.12, 6.65, 11.23, 7.23, 7.97, 6.42),
        y: (3, 2, 1),
        extrema: false,
        boxplot: none,
        trim: false,
      ),
      title: [Höhlen-Beispiel (Kreuzungen: $50$)],
      xlabel: [Neuberechnungszeit (ms)],
      ylabel: [Geänderte Knoten],
      yaxis: (ticks: range(1, 5).zip(([C], [B], [A])), subticks: none),
      width: 100%,
    ),
    lq.diagram(
      lq.hviolin(
        (684, 701, 718, 662, 695, 672, 705, 672, 672, 692, 708, 725, 684, 702, 694, 719, 684, 702, 694, 719, 729),
        (702, 719, 707, 656, 637, 640, 701, 629, 775, 702, 639, 703, 635, 639, 695, 687, 669, 690, 670),
        (647, 630, 652, 653, 664, 663, 635, 640, 645, 641, 629, 614, 611, 643, 651, 631),
        y: (3, 2, 1),
        extrema: false,
        boxplot: none,
        trim: false,
      ),
      title: [Höhlen-Beispiel (Kreuzungen: $500$)],
      xlabel: [Neuberechnungszeit (ms)],
      ylabel: [Geänderte Knoten],
      yaxis: (ticks: range(1, 5).zip(([C], [B], [A])), subticks: none),
      width: 100%,
    ),
  ),
)

#pagebreak()

// -------------------------------------------------------------- island plots
#figure(
  grid(
    columns: 2,
    gutter: 0.6cm,
    lq.diagram(
      lq.hviolin(
        (15, 18, 16, 14, 18, 23, 20, 21, 17, 21),
        (11, 17, 16, 18, 22, 18, 14, 18, 17),
        (5, 4.5, 6.1, 5.4, 4, 5, 5.8, 4.6, 6),
        (4, 5, 4.9, 7.7, 4.6, 4.4, 9, 4.5, 5.3, 5.5),
        y: (4, 3, 2, 1),
        extrema: false,
        boxplot: none,
        trim: false,
      ),
      title: [Insel-Beispiel ($2000^2$m)],
      xlabel: [Neuberechnungszeit (ms)],
      ylabel: [Geänderte Knoten],
      yaxis: (ticks: range(1, 5).zip(([D], [C], [B], [A])), subticks: none),
      width: 100%,
    ),
    lq.diagram(
      lq.hviolin(
        (547, 541, 580, 543, 470, 569, 496, 523),
        (535, 527, 518, 544, 553, 512, 562, 470),
        (239, 243, 235, 228, 229, 232, 223, 221, 227, 234),
        (223, 227, 228, 224, 224, 224, 229, 237, 221),
        y: (4, 3, 2, 1),
        extrema: false,
        boxplot: none,
        trim: false,
      ),
      title: [Insel-Beispiel ($20000^2$m)],
      xlabel: [Neuberechnungszeit (ms)],
      ylabel: [Geänderte Knoten],
      yaxis: (ticks: range(1, 5).zip(([D], [C], [B], [A])), subticks: none),
      width: 100%,
    ),
  ),
)

#pagebreak()

// ------------------------------------------------------------- overhead plots
#figure(
  grid(
    columns: 2,
    gutter: 0.6cm,
    lq.diagram(
      lq.hviolin(
        (684, 701, 718, 662, 697, 672, 705, 675, 672, 692, 708, 645, 684, 702, 694, 719, 684, 702, 694, 719, 729),
        (694, 719, 684, 702, 694, 719, 729, 672, 692, 608, 645, 684, 682, 694, 719, 684, 702, 694, 719, 679),
        (180, 150, 174, 166, 132, 178, 184, 153, 162, 180, 200, 170, 177, 182, 160, 158),
        y: (3, 2, 1),
        extrema: false,
        boxplot: none,
        trim: false,
      ),
      title: [Höhlen-Beispiel (Kreuzungen: $500$)],
      xlabel: [Berechnungszeit (ms)],
      yaxis: (
        ticks: range(1, 4).zip(([direkt implementiert], [ohne Generator], [mein System])),
        subticks: none,
      ),
      width: 100%,
    ),
    lq.diagram(
      lq.hviolin(
        (434, 546, 401, 489, 627, 598, 587, 577, 533, 490, 550, 460, 547, 541, 580, 543, 470, 569, 496, 523),
        (533, 490, 550, 460, 547, 541, 580, 490, 532, 567, 568, 450, 423, 589, 532, 598, 587, 577, 533, 542),
        (100, 112, 160, 98, 77, 102, 110, 90, 130),
        y: (3, 2, 1),
        extrema: false,
        boxplot: none,
        trim: false,
      ),
      title: [Insel-Beispiel ($20000^2$m)],
      xlabel: [Berechnungszeit (ms)],
      yaxis: (
        ticks: range(1, 4).zip(([direkt implementiert], [ohne Generator], [mein System])),
        subticks: none,
      ),
      width: 100%,
    ),
  ),
)
