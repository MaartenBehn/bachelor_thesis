#!/usr/bin/env python3
"""Tiny static server for local CGVR thesis-page testing.

It serves the contents of a local website directory, maps the absolute paths
/inc/... and /img/... to a cache of the real CGVR resources, and expands the
server-side includes (SSI) used by the shtml template on the fly.
"""

import argparse
import mimetypes
import os
import posixpath
import re
import shutil
import sys
import tempfile
import urllib.request
from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer
from urllib.parse import unquote, urlparse

DEFAULT_REMOTE = "https://cgvr.cs.uni-bremen.de"

SHARED_FILES = [
    "inc/div_head.shtml",
    "inc/div_header.shtml",
    "inc/div_menu.shtml",
    "inc/div_license.shtml",
    "inc/div_footer.html",
    "inc/style.css",
    "inc/mail_decrypt.js",
    "img/cgvr-v5.webp",
    "img/logo_ub.webp",
    "img/logo-tzi.webp",
]

SSI_RE = re.compile(r"<!--#(include|set|echo|config)\b(.*?)-->", re.IGNORECASE | re.DOTALL)
ATTR_RE = re.compile(r"(\w+)\s*=\s*\"([^\"]*)\"", re.DOTALL)

TYPES = {
    ".shtml": "text/html; charset=utf-8",
    ".html": "text/html; charset=utf-8",
    ".css": "text/css; charset=utf-8",
    ".js": "application/javascript; charset=utf-8",
    ".svg": "image/svg+xml",
    ".webp": "image/webp",
    ".png": "image/png",
    ".jpg": "image/jpeg",
    ".jpeg": "image/jpeg",
    ".mp4": "video/mp4",
    ".webm": "video/webm",
    ".pdf": "application/pdf",
}


def resource_path(url_path, ctx):
    """Map a virtual URL path to a file on disk."""
    path = unquote(url_path).split("?", 1)[0].split("#", 1)[0]
    path = posixpath.normpath("/" + path.lstrip("/"))
    if path.startswith("/inc/") or path.startswith("/img/"):
        base = ctx["shared"]
    else:
        base = ctx["root"]
    return os.path.join(base, path.lstrip("/"))


def resolve_include(attrs, current_dir, ctx):
    if "virtual" in attrs:
        return resource_path(attrs["virtual"], ctx)
    if "file" in attrs:
        return os.path.normpath(os.path.join(current_dir, attrs["file"]))
    return None


def expand_ssi(text, current_dir, ctx, depth=0):
    """Expand #include/#set/#echo directives recursively."""
    if depth > 16:
        return text

    def repl(match):
        directive = match.group(1).lower()
        attrs = {k.lower(): v for k, v in ATTR_RE.findall(match.group(2))}

        if directive == "set":
            ctx["vars"][attrs.get("var", "")] = attrs.get("value", "")
            return ""

        if directive == "echo":
            return ctx["vars"].get(attrs.get("var", ""), attrs.get("default", ""))

        if directive == "include":
            inc = resolve_include(attrs, current_dir, ctx)
            if inc and os.path.isfile(inc):
                try:
                    with open(inc, "r", encoding="utf-8", errors="replace") as handle:
                        content = handle.read()
                except OSError:
                    return ""
                # The live server bakes "(none)" into div_head.shtml when the
                # include is requested directly. Fill in the page title instead.
                title = ctx["vars"].get("title")
                if title:
                    content = content.replace("<title>(none)", "<title>" + title)
                return expand_ssi(content, os.path.dirname(inc), ctx, depth + 1)
            return ""

        # Unknown directive (#config, ...) is ignored.
        return ""

    return SSI_RE.sub(repl, text)


def content_type(path):
    ext = os.path.splitext(path)[1].lower()
    return TYPES.get(ext) or mimetypes.guess_type(path)[0] or "application/octet-stream"


def writable_dir(path):
    try:
        os.makedirs(path, exist_ok=True)
        probe = os.path.join(path, ".write-test")
        with open(probe, "w", encoding="utf-8"):
            pass
        os.remove(probe)
        return True
    except OSError:
        return False


def ensure_shared(shared, remote):
    """Download the CGVR layout files into the shared cache if missing."""
    if not writable_dir(shared):
        shared = tempfile.mkdtemp(prefix="cgvr-web-")

    for rel in SHARED_FILES:
        dest = os.path.join(shared, rel)
        if os.path.isfile(dest):
            continue

        os.makedirs(os.path.dirname(dest), exist_ok=True)
        tmp = dest + ".part"
        url = remote.rstrip("/") + "/" + rel
        try:
            with urllib.request.urlopen(url, timeout=20) as response, open(tmp, "wb") as out:
                shutil.copyfileobj(response, out)
            os.replace(tmp, dest)
            print("downloaded %s" % rel)
        except Exception as exc:
            try:
                os.remove(tmp)
            except OSError:
                pass
            print("warning: could not download %s: %s" % (rel, exc), file=sys.stderr)

    return shared


class Handler(BaseHTTPRequestHandler):
    server_version = "CGVRTestServer/1.0"

    @property
    def ctx(self):
        return self.server.ctx

    def do_GET(self):
        self._serve(head=False)

    def do_HEAD(self):
        self._serve(head=True)

    def _resolve(self, raw_path):
        path = unquote(urlparse(raw_path).path)
        if path in ("", "/"):
            path = "/index.shtml"
        fs = resource_path(path, self.ctx)
        if os.path.isdir(fs):
            for index in ("index.shtml", "index.html"):
                candidate = os.path.join(fs, index)
                if os.path.isfile(candidate):
                    fs = candidate
                    break
        return fs

    def _serve(self, head):
        fs = self._resolve(self.path)
        if not os.path.isfile(fs):
            self.send_error(404, "File not found: " + self.path)
            return

        if fs.lower().endswith((".shtml", ".html")):
            try:
                with open(fs, "r", encoding="utf-8", errors="replace") as handle:
                    text = handle.read()
            except OSError:
                self.send_error(500, "Cannot read file")
                return
            ctx = {"root": self.ctx["root"], "shared": self.ctx["shared"], "vars": {}}
            body = expand_ssi(text, os.path.dirname(fs), ctx).encode("utf-8")
            self.send_response(200)
            self.send_header("Content-Type", "text/html; charset=utf-8")
            self.send_header("Content-Length", str(len(body)))
            self.send_header("Cache-Control", "no-store")
            self.end_headers()
            if not head:
                self.wfile.write(body)
            return

        self._send_file(fs, head)

    def _send_file(self, fs, head):
        try:
            handle = open(fs, "rb")
        except OSError:
            self.send_error(500, "Cannot read file")
            return

        size = os.fstat(handle.fileno()).st_size
        start, end = 0, size - 1
        partial = False

        range_header = self.headers.get("Range")
        if range_header:
            match = re.match(r"bytes=(\d*)-(\d*)", range_header)
            if match and (match.group(1) or match.group(2)):
                if match.group(1):
                    start = int(match.group(1))
                if match.group(2):
                    end = int(match.group(2))
                if start > end or start >= size:
                    handle.close()
                    self.send_response(416)
                    self.send_header("Content-Range", "bytes */%d" % size)
                    self.end_headers()
                    return
                partial = True

        length = end - start + 1
        self.send_response(206 if partial else 200)
        self.send_header("Content-Type", content_type(fs))
        self.send_header("Accept-Ranges", "bytes")
        self.send_header("Content-Length", str(length))
        if partial:
            self.send_header("Content-Range", "bytes %d-%d/%d" % (start, end, size))
        self.end_headers()

        if head:
            handle.close()
            return

        handle.seek(start)
        remaining = length
        while remaining > 0:
            chunk = handle.read(min(65536, remaining))
            if not chunk:
                break
            try:
                self.wfile.write(chunk)
            except (BrokenPipeError, ConnectionResetError):
                break
            remaining -= len(chunk)
        handle.close()

    def log_message(self, fmt, *args):
        sys.stderr.write("  %s\n" % (fmt % args))


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--root", required=True, help="directory containing the website")
    parser.add_argument("--shared", default="/tmp/cgvr-web-cache", help="cache with inc/ and img/ resources")
    parser.add_argument("--remote", default=DEFAULT_REMOTE, help="server to download shared resources from")
    parser.add_argument("--no-fetch", action="store_true", help="do not download missing shared resources")
    parser.add_argument("--bind", default="127.0.0.1")
    parser.add_argument("--port", type=int, default=8000)
    args = parser.parse_args()

    shared = os.path.abspath(args.shared)
    if not args.no_fetch:
        shared = ensure_shared(shared, args.remote)

    server = ThreadingHTTPServer((args.bind, args.port), Handler)
    server.ctx = {"root": os.path.abspath(args.root), "shared": shared}
    print("Serving %s" % server.ctx["root"])
    print("Shared resources from %s" % server.ctx["shared"])
    print("Open http://%s:%d/" % (args.bind, args.port))
    print("Press Ctrl+C to stop.\n")
    try:
        server.serve_forever()
    except KeyboardInterrupt:
        print("\nStopped.")
    finally:
        server.server_close()


if __name__ == "__main__":
    main()
