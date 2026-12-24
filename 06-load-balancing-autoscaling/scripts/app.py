import json
import os
from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer


class Handler(BaseHTTPRequestHandler):
    def do_GET(self):
        if self.path == "/health":
            status = 200
            data = {"status": "healthy"}
        elif self.path == "/":
            status = 200
            data = {
                "service": "portfolio-app",
                "instance": os.getenv("APP_INSTANCE", "local-app")
            }
        else:
            status = 404
            data = {"error": "Not found"}

        body = json.dumps(data).encode()

        self.send_response(status)
        self.send_header("Content-Type", "application/json")
        self.send_header("Content-Length", str(len(body)))
        self.end_headers()
        self.wfile.write(body)


if __name__ == "__main__":
    host = os.getenv("APP_HOST", "127.0.0.1")
    port = int(os.getenv("APP_PORT", "8080"))

    with ThreadingHTTPServer((host, port), Handler) as server:
        server.serve_forever()
