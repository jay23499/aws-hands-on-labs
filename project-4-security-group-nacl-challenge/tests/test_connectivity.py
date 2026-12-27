import subprocess

A = "172.30.44.10"
B = "172.30.44.20"

results = []

def check(source, destination, protocol, allowed):
    if protocol == "HTTP":
        command = [
            "curl", "-fsS", "--connect-timeout", "3",
            "--max-time", "4", f"http://{destination}"
        ]
    elif protocol == "SSH":
        command = ["nc", "-zv", "-w", "3", destination, "22"]
    else:
        command = ["ping", "-c", "1", "-W", "2", destination]

    result = subprocess.run(
        ["docker", "compose", "exec", "-T", source] + command,
        capture_output=True,
        text=True,
        timeout=20
    )

    output = result.stdout + result.stderr

    if allowed:
        passed = result.returncode == 0

        if protocol == "HTTP":
            marker = "Server A - SGA" if destination == A else "Server B - SGB"
            passed = passed and marker in output
    elif protocol == "HTTP":
        passed = result.returncode == 28
    elif protocol == "SSH":
        passed = result.returncode != 0 and "timed out" in output.lower()
    else:
        passed = result.returncode == 1 and "100% packet loss" in output

    results.append(passed)

    expected = "ALLOW" if allowed else "DENY"
    status = "PASS" if passed else "FAIL"

    print(
        f"[{status}] {source} -> {destination} "
        f"{protocol}: expected {expected}"
    )

    if not passed:
        print(output)


def phase(name, cases):
    print("\n" + "=" * 65)
    print(f"PHASE: {name.upper()}")
    print("=" * 65)

    subprocess.run(
        ["bash", "scripts/apply-policy.sh", name],
        check=True
    )

    for case in cases:
        check(*case)


phase("baseline", [
    ("home", A, "HTTP", True),
    ("home", B, "HTTP", True),
    ("external", A, "HTTP", True),
    ("external", B, "HTTP", True),
    ("server-b", A, "HTTP", True),
    ("home", A, "SSH", True),
    ("home", B, "SSH", True),
    ("external", A, "SSH", False),
    ("server-a", B, "ICMP", True),
    ("server-b", A, "ICMP", False),
])

phase("restrict-home", [
    ("home", A, "HTTP", True),
    ("external", A, "HTTP", False),
    ("server-b", A, "HTTP", False),
    ("external", B, "HTTP", True),
])

phase("deny-home", [
    ("home", A, "HTTP", False),
    ("home", B, "HTTP", True),
    ("home", A, "SSH", False),
    ("home", B, "SSH", True),
])

phase("final", [
    ("server-a", B, "HTTP", True),
    ("home", B, "HTTP", False),
    ("external", B, "HTTP", False),
    ("server-a", B, "ICMP", True),
    ("server-b", A, "ICMP", True),
    ("server-b", A, "HTTP", False),
    ("home", A, "HTTP", False),
])

print("\n" + "=" * 65)
print(f"TOTAL: {sum(results)}/{len(results)} tests passed")
print("=" * 65)

raise SystemExit(0 if all(results) else 1)
