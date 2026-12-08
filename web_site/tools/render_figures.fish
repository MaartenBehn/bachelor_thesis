#!/usr/bin/env fish
# Render the result plots from Typst to SVG for the website.
#
# The figures live in render_figures.typ (same package/data as the thesis)
# and are compiled to one auto-sized SVG per page, then copied under
# descriptive file names used by index.shtml.

set -l dir (realpath (dirname (status --current-filename)))
set -l out /tmp/opencode/cgvr-figures

if not command -q typst
    echo "typst wurde nicht gefunden." >&2
    exit 1
end

mkdir -p "$out"

typst compile --format svg "$dir/render_figures.typ" "$out/page-{p}.svg"
or exit 1

cp "$out/page-1.svg" "$dir/plot_cave.svg"
cp "$out/page-2.svg" "$dir/plot_island.svg"
cp "$out/page-3.svg" "$dir/plot_overhead.svg"

echo "Figuren nach $dir geschrieben:"
for name in plot_cave.svg plot_island.svg plot_overhead.svg
    echo "  $name"
end
