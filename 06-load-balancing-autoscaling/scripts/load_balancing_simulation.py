import json
import threading
from contextlib import contextmanager
from http.client import HTTPConnection, HTTPException
from http.server import ThreadingHTTPServer
from app import Handler


class BackendHandler(Handler):
    def end_headers(self):
        self.send_header("X-Backend", self.server.backend_name)
        super().end_headers()

    def log_message(self, *args):
        pass


@contextmanager
def backend(name):
    with ThreadingHTTPServer(
        ("127.0.0.1", 0), BackendHandler
    ) as server:
        server.backend_name = name

        thread = threading.Thread(
            target=server.serve_forever,
            daemon=True
        )
        thread.start()

        try:
            yield server.server_address
        finally:
            server.shutdown()
            thread.join()


def request(address, path):
    connection = HTTPConnection(*address, timeout=2)

    try:
        connection.request("GET", path)
        response = connection.getresponse()

        return (
            response.status,
            json.loads(response.read()),
            response.getheader("X-Backend")
        )
    finally:
        connection.close()


def healthy(address):
    try:
        status, data, _ = request(address, "/health")
        return status == 200 and data["status"] == "healthy"
    except (OSError, HTTPException):
        return False


def distribute(addresses, count):
    available = [address for address in addresses if healthy(address)]
    assert available, "No healthy servers available"

    results = []

    for index in range(count):
        target = available[index % len(available)]
        status, data, name = request(target, "/")

        assert status == 200
        assert data["service"] == "portfolio-app"

        results.append(name)
        print(f"Request {index + 1}: {name} - HTTP {status}")

    return results


print("LAB 06 - LOAD BALANCING SIMULATION")
print("=" * 45)

with backend("Server-A") as a:
    with backend("Server-B") as b:
        assert healthy(a) and healthy(b)
        print("PASS: Both servers healthy")

        results = distribute([a, b], 4)

        assert results == [
            "Server-A", "Server-B", "Server-A", "Server-B"
        ]

        print("PASS: Round-robin distribution")

    print("\nSimulating Server-B failure")

    assert not healthy(b)
    print("PASS: Failed server detected")

    results = distribute([a, b], 2)
    assert results == ["Server-A", "Server-A"]

    print("PASS: Healthy server failover")

print("\nSUCCESS: Load balancing simulation completed")
