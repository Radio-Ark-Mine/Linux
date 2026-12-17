#!/usr/bin/env bash
set -Eeuo pipefail
PROJECT="${1:-python-web-demo}"
mkdir -p "$PROJECT"
cd "$PROJECT"
python3 -m venv .venv
cat > app.py <<'PYCODE'
from http.server import BaseHTTPRequestHandler, HTTPServer

class Handler(BaseHTTPRequestHandler):
    def do_GET(self):
        body = b"<!doctype html><html><head><meta charset='utf-8'><title>Python Web</title></head><body><h1>Python web server is running!</h1></body></html>"
        self.send_response(200)
        self.send_header("Content-Type", "text/html; charset=utf-8")
        self.send_header("Content-Length", str(len(body)))
        self.end_headers()
        self.wfile.write(body)

HTTPServer(("0.0.0.0", 8000), Handler).serve_forever()
PYCODE
cat > README.md <<'TXT'
# Python web demo

Activate the virtual environment with `source .venv/bin/activate`, then run `python app.py`.
Forward port 8000 in Codespaces and open its forwarded URL.
TXT
echo "Created ${PROJECT}"
echo "Run: cd '${PROJECT}' && source .venv/bin/activate && python app.py"
