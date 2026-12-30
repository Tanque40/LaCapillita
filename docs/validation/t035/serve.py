"""Servidor HTTP local para el ensayo, sin caché. Escribe fuera de la carpeta pública."""
from http.server import SimpleHTTPRequestHandler, ThreadingHTTPServer
from pathlib import Path
import re
import sys

root = Path(sys.argv[1]).resolve()

class Handler(SimpleHTTPRequestHandler):
    def __init__(self, *args, **kwargs):
        super().__init__(*args, directory=str(root), **kwargs)

    def end_headers(self):
        self.send_header("Cache-Control", "no-store")
        super().end_headers()

    def do_POST(self):
        match = re.fullmatch(r"/(before|after)/(run[123]|error|video)", self.path)
        size = int(self.headers.get("Content-Length", "0"))
        if (not match or self.headers.get('Origin') != 'http://127.0.0.1:18735'
                or not 0 < size <= 40000000):
            self.send_error(400)
            return
        tag, event = match.groups()
        ext = "mp4" if event == "video" else "json"
        (root.parent / f"{tag}-{event}.{ext}").write_bytes(self.rfile.read(size))
        self.send_response(204)
        self.end_headers()

ThreadingHTTPServer(("127.0.0.1", 18735), Handler).serve_forever()
