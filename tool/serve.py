"""Local preview server for build/web that behaves like the Cloudflare
Worker (see wrangler.jsonc): any address without a file (like /writing)
gets index.html."""
import http.server, os, sys

ROOT = os.path.join(os.path.dirname(__file__), '..', 'build', 'web')

class Handler(http.server.SimpleHTTPRequestHandler):
    def __init__(self, *a, **k):
        super().__init__(*a, directory=ROOT, **k)

    def send_head(self):
        path = self.translate_path(self.path)
        if not os.path.exists(path):
            self.path = '/index.html'
        return super().send_head()

http.server.ThreadingHTTPServer(('', int(sys.argv[1])), Handler).serve_forever()
