#!/usr/bin/env fish
# Render the result plots from Typst to SVG for the website.
#
# The figures live in render_figures.typ (same package/data as the thesis)
# and are compiled to one auto-sized SVG per page, then copied under
# descriptive file names used by index.shtml.

set -l tools_dir (realpath (dirname (status --current-filename)))
set -l dir (realpath "$tools_dir/..")
set -l src "$dir/src/assets"
set -l out /tmp/opencode/cgvr-figures

if not command -q typst
    echo "typst wurde nicht gefunden." >&2
    exit 1
end

mkdir -p "$out"

typst compile --root "$dir" --format svg "$tools_dir/render_figures.typ" "$out/page-{p}.svg"
or exit 1

cp "$out/page-1.svg" "$src/plot_cave.svg"
cp "$out/page-2.svg" "$src/plot_island.svg"
cp "$out/page-3.svg" "$src/plot_overhead.svg"

echo "Figuren nach $src geschrieben:"
for name in plot_cave.svg plot_island.svg plot_overhead.svg
    echo "  $name"
end
