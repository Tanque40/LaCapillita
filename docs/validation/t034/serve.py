"""Sirve los builds locales, conserva los registros fuera de la raíz HTTP."""
from http.server import SimpleHTTPRequestHandler, ThreadingHTTPServer
from pathlib import Path
import json
import re
import sys

root = Path(sys.argv[1]).resolve()
out = root.parent / 'results'
out.mkdir(exist_ok=True)


class Handler(SimpleHTTPRequestHandler):
    def __init__(self, *args, **kwargs):
        super().__init__(*args, directory=str(root), **kwargs)

    def end_headers(self):
        self.send_header('Cache-Control', 'no-store')
        super().end_headers()

    def do_GET(self):
        # Para comprobar los controles mantenemos el PCK y la configuración del
        # ZIP original. El observador de eventos solo se inserta en la respuesta.
        if self.path.split('?')[0] == '/play/':
            html = (root / 'play/index.html').read_bytes()
            data = html.replace(b'<script src="index.js">', b'<script src="/test/probe.js"></script><script src="index.js">')
            self.send_response(200)
            self.send_header('Content-Type', 'text/html')
            self.send_header('Content-Length', str(len(data)))
            self.end_headers()
            self.wfile.write(data)
            return
        super().do_GET()

    def do_POST(self):
        name = re.fullmatch(r'/results/((?:chrome|firefox|safari)-(?:play|test)-(?:es|en)-[0-9]{13})', self.path)
        size = int(self.headers.get('Content-Length', '0'))
        if not name or self.headers.get('Origin') != 'http://127.0.0.1:18734' or not 0 < size <= 2000000:
            self.send_error(400)
            return
        report = json.loads(self.rfile.read(size))
        (out / (name[1]+'.json')).write_text(json.dumps(report,separators=(',',':'))+'\n')
        self.send_response(204)
        self.end_headers()


ThreadingHTTPServer(('127.0.0.1',18734),Handler).serve_forever()
