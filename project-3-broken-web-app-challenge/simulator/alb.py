import json
from pathlib import Path
from http.client import HTTPConnection
from http.server import BaseHTTPRequestHandler, HTTPServer
from itertools import count

counter = count()

def request(host, path):
    conn = HTTPConnection(host, 80, timeout=2)

    try:
        conn.request("GET", path)
        response = conn.getresponse()
        return response.status, response.read()
    finally:
        conn.close()

class ALB(BaseHTTPRequestHandler):

    def do_GET(self):
        config = json.loads(
            Path("/runtime/target-group.json").read_text()
        )

        results = []
        healthy = []

        for target in config["targets"]:
            try:
                status, _ = request(target, config["health_path"])

                results.append({
                    "target": target,
                    "health_status": status
                })

                if status == 200:
                    healthy.append(target)

            except Exception as error:
                results.append({
                    "target": target,
                    "error": str(error)
                })

        if self.path == "/__status":
            status = 200
            content_type = "application/json"

            body = json.dumps({
                "health_path": config["health_path"],
                "registered_targets": config["targets"],
                "healthy_targets": healthy,
                "results": results
            }, indent=2).encode()

        elif not healthy:
            status = 503
            content_type = "text/plain"
            body = b"No healthy targets available\n"

        else:
            target = healthy[next(counter) % len(healthy)]
            status, body = request(target, self.path)
            content_type = "text/html"

        self.send_response(status)
        self.send_header("Content-Type", content_type)
        self.end_headers()
        self.wfile.write(body)

HTTPServer(("0.0.0.0", 8080), ALB).serve_forever()
