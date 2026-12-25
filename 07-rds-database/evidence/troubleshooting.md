# Lab 07 Troubleshooting Report

## AWS Authorization Failure

- Error: AccessDenied.
- Root cause: Explicit AWS Organizations SCP deny.
- Resolution: Used local mocked Terraform testing.
- No AWS permissions were modified.

## Terraform Test Failure

- Error: Unknown condition value.
- Root cause: Resource IDs were unavailable during planning.
- Resolution: Changed tests to mocked apply operations.
- Final result: 6 passed, 0 failed.

## Database Recovery

- Created three fictional equipment records.
- Backed up the SQLite database.
- Simulated data loss.
- Restored all three records.
- Verified database integrity.

No live AWS infrastructure was provisioned.
