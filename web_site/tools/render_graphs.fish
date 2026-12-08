#!/usr/bin/env fish
# Render the two benchmark graphs with A/B/C/D markers to SVG.

set -l tools_dir (realpath (dirname (status --current-filename)))
set -l dir (realpath "$tools_dir/..")
set -l src "$dir/src/assets"
set -l out /tmp/opencode/cgvr-graphs

if not command -q typst
    echo "typst wurde nicht gefunden." >&2
    exit 1
end

mkdir -p "$out"

typst compile --root "$dir" --format svg "$tools_dir/render_graphs.typ" "$out/page-{p}.svg"
or exit 1

cp "$out/page-1.svg" "$src/plot_cave_graph.svg"
cp "$out/page-2.svg" "$src/plot_island_graph.svg"

echo "Graphen nach $src geschrieben:"
echo "  plot_cave_graph.svg"
echo "  plot_island_graph.svg"
