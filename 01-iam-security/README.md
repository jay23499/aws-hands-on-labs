# Lab 01 - AWS IAM Security and Access Management

## Author
Jerry Williams - Cloud Engineering Portfolio

## Objective
Understand AWS identity management, role trust
relationships, and least-privilege permissions
using the AWS CLI.

## Technologies
- AWS IAM
- AWS STS
- Amazon S3 permission model
- AWS CLI
- JSON
- VS Code
- Git and GitHub

## Hands-on Tasks
- Verified AWS authentication using STS.
- Inspected IAM users, groups, and roles.
- Examined an EC2 role trust policy.
- Reviewed inline and attached managed policies.
- Created a custom S3 read-only policy.
- Validated JSON syntax using Python.
- Tested permissions using the IAM Policy Simulator.

## Test Results
| Action | Decision |
|---|---|
| s3:GetObject | Allowed |
| s3:PutObject | Implicit Deny |
| s3:DeleteObject | Implicit Deny |

All three permission tests matched expectations.

## Troubleshooting
Problem:
The IAM Policy Simulator returned InvalidInput
when the policy was supplied using file://.

Resolution:
Validated the JSON using Python and supplied
the policy contents using shell command
substitution.

Result:
All three permission simulations succeeded.

## Security Best Practices
- Follow the principle of least privilege.
- Avoid hardcoded AWS credentials.
- Protect account-specific information.
- Use IAM roles for application access.
- Test permissions before deployment.

## Evidence
[Policy simulation results](evidence/policy-simulation.txt)

## Cost and Cleanup
This lab used read-only IAM operations and
policy simulation. No new AWS infrastructure
was provisioned.

## Project Status
Technical validation completed successfully.
