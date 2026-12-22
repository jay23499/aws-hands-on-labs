# Troubleshooting Report

## Issue 1: AWS Authorization Failure

- AWS authentication succeeded.
- EC2 networking operations were denied.
- Root cause: Explicit deny in an AWS SCP.
- Resolution: Continued with local mocked testing.
- No AWS permissions were modified.

## Issue 2: Terraform Security Test Failure

- Initial results: 3 passed, 1 failed.
- Error: Invalid function argument.
- Root cause: Optional attributes returned null.
- Resolution: Implemented null-safe assertions using coalesce.
- Existing infrastructure security rules were preserved.

## Final Results

- Terraform validation: PASS.
- Automated tests: 4 passed, 0 failed.
- Assertions: 16 passed.
- No live AWS infrastructure was deployed.

## Skills Demonstrated

- Infrastructure as Code.
- AWS authorization troubleshooting.
- Root cause analysis.
- Defensive programming.
- Automated infrastructure testing.
- Regression testing.
