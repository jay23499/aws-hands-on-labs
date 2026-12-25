import sqlite3
import tempfile
from pathlib import Path

print("LAB 07 - DATABASE RECOVERY SIMULATION")
print("=" * 45)

with tempfile.TemporaryDirectory() as temp:
    original = Path(temp) / "equipment.db"
    backup = Path(temp) / "backup.db"
    restored = Path(temp) / "restored.db"

    with sqlite3.connect(original) as db:
        db.execute("""
            CREATE TABLE equipment (
                id INTEGER PRIMARY KEY,
                name TEXT NOT NULL,
                status TEXT NOT NULL
            )
        """)

        records = [
            (1, "Medication Cabinet", "Operational"),
            (2, "Medical Refrigerator", "Maintenance"),
            (3, "Barcode Scanner", "Operational")
        ]

        db.executemany(
            "INSERT INTO equipment VALUES (?, ?, ?)",
            records
        )
        db.commit()

        original_rows = db.execute(
            "SELECT * FROM equipment ORDER BY id"
        ).fetchall()

        assert original_rows == records
        print("PASS: Three equipment records created")

        with sqlite3.connect(backup) as target:
            db.backup(target)

        print("PASS: Database backup created")

        db.execute("DELETE FROM equipment")
        db.commit()

        assert db.execute(
            "SELECT COUNT(*) FROM equipment"
        ).fetchone()[0] == 0

        print("PASS: Data loss simulated")

    with sqlite3.connect(backup) as source:
        with sqlite3.connect(restored) as target:
            source.backup(target)

    print("PASS: Database restored from backup")

    with sqlite3.connect(restored) as db:
        recovered_rows = db.execute(
            "SELECT * FROM equipment ORDER BY id"
        ).fetchall()

        assert recovered_rows == original_rows
        print("PASS: All three records recovered")

        assert db.execute(
            "PRAGMA integrity_check"
        ).fetchone()[0] == "ok"

        print("PASS: Database integrity verified")

    print("SUCCESS: Database recovery completed")
