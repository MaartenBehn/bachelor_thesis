#!/usr/bin/env fish
# Serve the local thesis website with the real CGVR layout for testing.
#
# The template uses Apache server-side includes and absolute /inc and /img
# paths. This script caches those shared resources from cgvr.cs.uni-bremen.de
# and starts a small Python server that expands the includes locally.
#
# Usage:
#   ./serve.fish                  # http://127.0.0.1:8000/
#   ./serve.fish -p 9000          # custom port
#   ./serve.fish -b 0.0.0.0       # listen on all interfaces
#   ./serve.fish --refresh        # re-download shared CGVR resources

argparse -n (path basename (status filename)) 'p/port=' 'b/bind=' 'r/refresh' -- $argv
or exit 1

set -l script_dir (realpath (dirname (status --current-filename)))
set -l cache_dir /tmp/cgvr-web-cache
set -l base_url https://cgvr.cs.uni-bremen.de

set -l port 8000
set -q _flag_port; and set port $_flag_port
set -l bind 127.0.0.1
set -q _flag_bind; and set bind $_flag_bind

if not string match -qr '^[0-9]+$' -- $port
    echo "Ungültiger Port: $port" >&2
    exit 1
end

if not command -q python3
    echo "python3 wurde nicht gefunden." >&2
    exit 1
end

if not test -f "$script_dir/src/index.shtml"
    echo "index.shtml nicht in $script_dir/src gefunden." >&2
    exit 1
end

set -l resources \
    inc/div_head.shtml \
    inc/div_header.shtml \
    inc/div_menu.shtml \
    inc/div_license.shtml \
    inc/div_footer.html \
    inc/style.css \
    inc/mail_decrypt.js \
    img/cgvr-v5.webp \
    img/logo_ub.webp \
    img/logo-tzi.webp

for res in $resources
    set -l dest "$cache_dir/$res"
    if set -q _flag_refresh; or not test -f "$dest"
        mkdir -p (dirname "$dest")
        printf '  lade %s ... ' "$res"
        if curl -fsSL --retry 2 --connect-timeout 10 -o "$dest.part" "$base_url/$res"
            mv "$dest.part" "$dest"
            echo "ok"
        else
            rm -f "$dest.part"
            echo "fehlgeschlagen"
        end
    end
end

# The layout files are required for a meaningful preview.
for req in inc/div_head.shtml inc/div_header.shtml inc/div_menu.shtml inc/div_footer.html inc/style.css
    if not test -f "$cache_dir/$req"
        echo "Warnung: $req fehlt. Ohne Internet ist die Vorschau unvollständig." >&2
    end
end

echo ""
exec python3 "$script_dir/tools/ssi_server.py" --root "$script_dir/src" --shared "$cache_dir" --bind "$bind" --port "$port"
