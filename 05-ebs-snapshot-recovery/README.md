# Lab 05 - AWS EBS Storage and Disaster Recovery

**Author:** Jerry Williams

**Status:** Local implementation and testing completed.

## Project Overview

Designed encrypted AWS EBS storage and snapshot
recovery infrastructure using Terraform.

Developed a Python-based disaster recovery simulation
with SHA-256 data integrity verification.

## Technologies

- Amazon EBS
- AWS CLI
- Terraform
- Python 3
- SHA-256
- Git and GitHub
- Visual Studio Code

## Proposed Architecture

~~~mermaid
flowchart TD
    A["Primary EBS Volume"] --> B["EBS Snapshot"]
    B --> C["Recovered EBS Volume"]
    D["Original Test File"] --> E["Local Backup"]
    E --> F["Recovered Test File"]
    F --> G["SHA-256 Verification"]
~~~

## Storage Configuration

| Configuration | Value |
|---|---|
| Volume type | gp3 |
| Capacity | 20 GiB |
| Region | us-east-1 |
| Availability zone | us-east-1a |
| Encryption | Enabled |
| IOPS | 3000 |
| Throughput | 125 MiB/s |

## Automated Test Results

| Test | Result |
|---|---|
| Primary storage configuration | PASS |
| Storage encryption | PASS |
| Storage performance | PASS |
| Snapshot configuration | PASS |
| Disaster recovery configuration | PASS |

- Automated tests: 5 passed, 0 failed.
- Assertions: 12 passed.
- Local data recovery: PASS.
- SHA-256 integrity verification: PASS.

## Reproduce Local Testing

From the Lab 05 directory:

~~~bash
cd terraform
terraform init
terraform fmt -check -recursive
terraform validate
terraform test -filter=tests/storage.tftest.hcl
cd ..
python3 scripts/recovery_simulation.py
~~~

The test file uses a mocked AWS provider.

Do not run a standalone Terraform apply.

## Troubleshooting

- Identified an AWS SCP authorization restriction.
- Diagnosed unknown resource identifiers during planning.
- Resolved testing issues using mocked apply operations.
- Repeated automated tests with successful results.

## Evidence

- [Authorization Audit](evidence/authorization-audit.txt)
- [Terraform Validation](evidence/terraform-validation.txt)
- [Automated Tests](evidence/terraform-test-results.txt)
- [Recovery Results](evidence/recovery-results.txt)
- [Troubleshooting Report](evidence/troubleshooting.md)

## Skills Demonstrated

- Infrastructure as Code.
- EBS storage configuration.
- Snapshot and disaster recovery design.
- Cloud security and encryption configuration.
- Python automation.
- Data integrity verification.
- Infrastructure troubleshooting.
- Automated regression testing.

## Cost and Cleanup

No live AWS infrastructure was provisioned.
Temporary simulation files are removed automatically.

## Limitations

AWS infrastructure testing used a mocked provider.
Recovery testing used temporary fictional files.

Live EBS performance, encryption behavior and
actual AWS snapshot restoration were not tested.

## Project Outcome

Successfully designed and locally validated encrypted
EBS storage and snapshot recovery infrastructure.

Demonstrated successful file recovery with matching
SHA-256 checksums after simulated data loss.

## Visual Evidence

### Automated Terraform Testing

![Terraform tests passed](evidence/terraform-tests-passed.webp)

### Disaster Recovery Verification

![Disaster recovery passed](evidence/disaster-recovery-passed.webp)
