"""Tiny status-monitoring web service for the air-gapped RHEL lab.

Stdlib only (no pip deps) so it can run in a minimal container.
"""
import json
import socket
import time
from http.server import BaseHTTPRequestHandler, HTTPServer

START_TIME = time.time()


class Handler(BaseHTTPRequestHandler):
    def do_GET(self):
        if self.path == "/health":
            body = {"status": "ok"}
        elif self.path == "/":
            body = {
                "service": "status-monitor",
                "hostname": socket.gethostname(),
                "uptime_seconds": round(time.time() - START_TIME, 2),
                "time": time.strftime("%Y-%m-%dT%H:%M:%SZ", time.gmtime()),
            }
        else:
            self.send_response(404)
            self.end_headers()
            return
        data = json.dumps(body).encode()
        self.send_response(200)
        self.send_header("Content-Type", "application/json")
        self.send_header("Content-Length", str(len(data)))
        self.end_headers()
        self.wfile.write(data)

    def log_message(self, *args):
        # keep container logs quiet
        pass


if __name__ == "__main__":
    HTTPServer(("0.0.0.0", 8080), Handler).serve_forever()
