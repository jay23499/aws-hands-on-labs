import hashlib
import shutil
import tempfile
from pathlib import Path


def checksum(path):
    return hashlib.sha256(path.read_bytes()).hexdigest()


with tempfile.TemporaryDirectory() as directory:
    workspace = Path(directory)

    primary = workspace / "primary.txt"
    backup = workspace / "snapshot.txt"
    recovered = workspace / "recovered.txt"

    print("LAB 05 - DISASTER RECOVERY SIMULATION")
    print("=" * 45)

    primary.write_text(
        "Equipment: EQ-001\n"
        "Status: NORMAL\n"
        "Temperature: 35\n"
    )

    original_hash = checksum(primary)
    print("PASS: Original data created")

    shutil.copy2(primary, backup)

    if checksum(backup) != original_hash:
        raise RuntimeError("Backup verification failed")

    print("PASS: Backup created and verified")

    primary.unlink()

    if primary.exists():
        raise RuntimeError("Data loss simulation failed")

    print("PASS: Data loss simulated")

    shutil.copy2(backup, recovered)
    recovered_hash = checksum(recovered)

    print("PASS: Data restored from backup")
    print()
    print("Original SHA-256: ", original_hash)
    print("Recovered SHA-256:", recovered_hash)
    print()

    if original_hash != recovered_hash:
        raise RuntimeError("Recovered data integrity check failed")

    print("PASS: Data integrity verified")
    print("SUCCESS: Disaster recovery completed")
