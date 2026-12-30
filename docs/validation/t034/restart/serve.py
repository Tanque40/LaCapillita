"""Pruebas de arranque y audio de T-034. Solo HTTP local."""
from http.server import SimpleHTTPRequestHandler, ThreadingHTTPServer
from pathlib import Path
import json
import re
import sys

source = Path(__file__).resolve().parent
root = Path(sys.argv[1]).resolve()
out = root.parent / 'logs'
out.mkdir(exist_ok=True)


class Handler(SimpleHTTPRequestHandler):
    def __init__(self, *args, **kwargs):
        super().__init__(*args, directory=str(root), **kwargs)

    def end_headers(self):
        self.send_header('Cache-Control', 'no-store')
        super().end_headers()

    def do_GET(self):
        step = re.fullmatch(r'/play/\?([0-6])', self.path)
        if not step:
            return super().do_GET()
        n = int(step[1])
        html = (root / 'play/index.html').read_text()
        loader = '<script src="index.js"></script>'
        if n in (0, 1, 2, 6):
            html = '<html><head></head><body>T-034' + (loader if n == 2 else '') + '</body></html>'
        if n == 4:
            probe = (source.parent / 'probe.js').read_text()
            html = html.replace(loader, '<script>' + probe + '</script>' + loader)
        script = (source / 'startup.js').read_text()
        data = html.replace('<head>', '<head><script>' + script + '</script>').encode()
        self.send_response(200)
        self.send_header('Content-Type', 'text/html; charset=utf-8')
        self.send_header('Content-Length', str(len(data)))
        self.end_headers()
        self.wfile.write(data)

    def do_POST(self):
        if self.path.startswith('/results/'):
            # El observador anterior informa por su cuenta. Solo interesa la serie.
            self.send_response(204)
            self.end_headers()
            return
        name = re.fullmatch(r'/log/(start-[0-6]|audio-[0-9]+)', self.path)
        size = int(self.headers.get('Content-Length', '0'))
        if not name or self.headers.get('Origin') != 'http://127.0.0.1:18734' or not 0 < size < 1000000:
            self.send_error(400)
            return
        report = json.loads(self.rfile.read(size))
        (out / (name[1]+'.json')).write_text(json.dumps(report, ensure_ascii=False)+'\n')
        self.send_response(204)
        self.end_headers()


ThreadingHTTPServer(('127.0.0.1', 18734), Handler).serve_forever()
