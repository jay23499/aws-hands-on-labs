# Lab 05 Troubleshooting Report

## Issue 1: AWS Authorization Failure

- Operation: ec2:DescribeVolumes.
- Error: UnauthorizedOperation.
- Root cause: Explicit deny in an AWS SCP.
- Resolution: Used a mocked AWS Terraform provider.
- AWS permissions were not modified.

## Issue 2: Terraform Test Failure

- Initial results: 3 passed, 1 failed, 1 skipped.
- Error: Unknown condition value.
- Root cause: Resource identifiers were unavailable during planning.
- Resolution: Used mocked apply for snapshot and recovery tests.
- Regression testing: 5 passed, 0 failed.

## Disaster Recovery Results

- Original test data created.
- Backup created and verified.
- Data loss successfully simulated.
- Original data successfully recovered.
- SHA-256 checksums matched.

## Final Results

- Terraform validation: PASS.
- Automated tests: 5 passed, 0 failed.
- Assertions: 12 passed.
- Local file recovery: PASS.
- Data integrity verification: PASS.
- No live AWS infrastructure was provisioned.

## Skills Demonstrated

- Root cause analysis.
- Infrastructure troubleshooting.
- Backup and disaster recovery.
- Automated infrastructure testing.
- Data integrity verification.
- Python scripting.
