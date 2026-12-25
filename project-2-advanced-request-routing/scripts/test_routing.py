from urllib.request import Request, urlopen
from urllib.error import HTTPError

BASE = "http://127.0.0.1:8088"

tests = [
    ("Red path", "/red", None, 200, "RED TARGET"),
    ("Blue path", "/blue", None, 200, "BLUE TARGET"),
    ("Red health check", "/red/index.html", None, 200, "RED TARGET"),
    ("Blue health check", "/blue/index.html", None, 200, "BLUE TARGET"),
    ("Red host routing", "/", "red.example.test", 200, "RED TARGET"),
    ("Blue host routing", "/", "blue.example.test", 200, "BLUE TARGET"),
    ("Unknown path", "/unknown", None, 404, None),
]

passed = 0

print("PROJECT 02 - ADVANCED REQUEST ROUTING")
print("=" * 50)

for name, path, host, expected, marker in tests:
    headers = {"Host": host} if host else {}

    try:
        req = Request(BASE + path, headers=headers)

        try:
            with urlopen(req, timeout=5) as response:
                status = response.status
                body = response.read().decode()
        except HTTPError as error:
            status = error.code
            body = error.read().decode()

        assert status == expected
        assert marker is None or marker in body

        print(f"PASS: {name} - HTTP {status}")
        passed += 1

    except Exception as error:
        print(f"FAIL: {name} - {error}")

print("=" * 50)
print(f"Results: {passed}/{len(tests)} passed")

raise SystemExit(0 if passed == len(tests) else 1)
