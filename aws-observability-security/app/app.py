from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer
from collections import Counter
import threading

hits, lock = Counter(), threading.Lock()

class Handler(BaseHTTPRequestHandler):
    def do_GET(self):
        if self.path == "/metrics":
            with lock:
                body = "# TYPE app_requests_total counter\n" + "".join(
                    f'app_requests_total{{status="{s}"}} {n}\n' for s, n in hits.items())
            return self.reply(200, body)
        status = {"/": 200, "/error": 500}.get(self.path, 404)
        with lock:
            hits[status] += 1
        self.reply(status, f"status {status}\n")

    def reply(self, status, body):
        self.send_response(status)
        self.send_header("Content-Type", "text/plain; version=0.0.4")
        self.end_headers()
        self.wfile.write(body.encode())

ThreadingHTTPServer(("0.0.0.0", 8000), Handler).serve_forever()
