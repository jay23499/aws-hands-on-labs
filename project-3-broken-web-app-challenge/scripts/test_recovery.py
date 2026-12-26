import json
import re
import unittest
from urllib.request import urlopen

BASE = "http://127.0.0.1:8089"

class RecoveryTests(unittest.TestCase):

    def request(self, path):
        with urlopen(BASE + path, timeout=10) as response:
            return response.status, response.read().decode()

    def diagnostics(self):
        return json.loads(self.request("/__status")[1])

    def test_status_endpoint(self):
        self.assertEqual(self.request("/__status")[0], 200)

    def test_registered_targets(self):
        self.assertEqual(
            set(self.diagnostics()["registered_targets"]),
            {"web-a", "web-b"}
        )

    def test_health_check_path(self):
        self.assertEqual(
            self.diagnostics()["health_path"],
            "/healthcheck.html"
        )

    def test_healthy_targets(self):
        self.assertEqual(
            set(self.diagnostics()["healthy_targets"]),
            {"web-a", "web-b"}
        )

    def test_health_check_responses(self):
        results = self.diagnostics()["results"]

        self.assertEqual(len(results), 2)
        self.assertTrue(
            all(target.get("health_status") == 200
                for target in results)
        )

    def test_application_recovery(self):
        status, body = self.request("/")
        self.assertEqual(status, 200)
        self.assertIn("APPLICATION ONLINE", body)

    def test_round_robin(self):
        servers = []

        for _ in range(4):
            status, body = self.request("/")
            self.assertEqual(status, 200)

            match = re.search(
                r"Responding server: (web-[ab])", body
            )
            self.assertIsNotNone(match)
            servers.append(match.group(1))

        self.assertEqual(set(servers), {"web-a", "web-b"})
        self.assertNotEqual(servers[0], servers[1])
        self.assertEqual(servers[0], servers[2])
        self.assertEqual(servers[1], servers[3])

        print("\nVerified routing:", " -> ".join(servers))

if __name__ == "__main__":
    unittest.main(verbosity=2)
