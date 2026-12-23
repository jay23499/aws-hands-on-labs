# Lab 04 Troubleshooting Report

## AWS Authorization Failure

- Authentication succeeded using AWS STS.
- EC2 DescribeInstances returned UnauthorizedOperation.
- Root cause: Explicit deny in an AWS Organizations SCP.
- Alternative: Local Terraform provider mocking.
- No AWS permissions were modified.

## Infrastructure Validation

- Terraform configuration validation: Passed.
- Automated test scenarios: 5 passed, 0 failed.
- Configuration assertions: 14 passed.
- No live infrastructure was provisioned.

## Skills Demonstrated

- AWS authorization troubleshooting.
- Infrastructure as Code.
- Secure EC2 configuration.
- EBS encryption configuration.
- IMDSv2 security configuration.
- Automated infrastructure testing.
