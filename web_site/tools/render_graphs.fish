#!/usr/bin/env fish
# Render the two benchmark graphs with A/B/C/D markers to SVG.

set -l dir (realpath (dirname (status --current-filename)))
set -l out /tmp/opencode/cgvr-graphs

if not command -q typst
    echo "typst wurde nicht gefunden." >&2
    exit 1
end

mkdir -p "$out"

typst compile --format svg "$dir/render_graphs.typ" "$out/page-{p}.svg"
or exit 1

cp "$out/page-1.svg" "$dir/plot_cave_graph.svg"
cp "$out/page-2.svg" "$dir/plot_island_graph.svg"

echo "Graphen nach $dir geschrieben:"
echo "  plot_cave_graph.svg"
echo "  plot_island_graph.svg"
