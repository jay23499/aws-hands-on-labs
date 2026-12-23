# Lab 04 - AWS EC2 Compute and Security

**Author:** Jerry Williams

**Status:** Local implementation and testing completed.

## Project Overview

Designed and validated an isolated AWS EC2 compute
environment using Terraform Infrastructure as Code.

## Technologies

- Amazon EC2
- Amazon VPC
- Amazon EBS
- AWS IAM and STS
- AWS CLI
- Terraform
- GitHub
- Visual Studio Code

## Architecture

```mermaid
flowchart TD
    subgraph VPC["VPC 10.40.0.0/16"]
        subgraph Private["Private Subnet 10.40.1.0/24"]
            SG["Isolated Security Group"]
            EC2["EC2 t3.micro"]
            EBS["Encrypted 20 GiB gp3 EBS"]
            SG --- EC2
            EC2 --- EBS
        end
        RT["Private Route Table"]
        RT --- Private
    end
```

## Infrastructure Configuration

| Component | Configuration |
|---|---|
| Region | us-east-1 |
| VPC | 10.40.0.0/16 |
| Private subnet | 10.40.1.0/24 |
| EC2 instance type | t3.micro |
| Public IP | Disabled |
| Root volume | 20 GiB gp3 |
| EBS encryption | Enabled |
| IMDSv2 | Required |
| Inbound rules | None |
| Outbound rules | None |

## Security Controls

- Private subnet placement.
- No public IP assignment.
- Encrypted EBS root storage.
- IMDSv2 token requirement.
- Isolated security group.
- No internet or NAT gateway.
- Terraform resource tagging.

## Reproduce Local Testing

From the Lab 04 directory:

```bash
cd terraform
terraform init
terraform fmt -recursive
terraform validate
terraform test -filter=tests/compute.tftest.hcl
```

## Automated Test Results

| Test | Result |
|---|---|
| Network configuration | PASS |
| Compute configuration | PASS |
| Storage configuration | PASS |
| Metadata security | PASS |
| Security group configuration | PASS |

- Tests passed: 5 of 5.
- Assertions passed: 14.
- Failed tests: 0.
- Test pass rate: 100%.

## Troubleshooting

AWS authentication succeeded, but EC2 DescribeInstances
was denied by an AWS Organizations Service Control Policy.

Continued with Terraform mocked provider testing without
changing organizational permissions.

## Evidence

- [Authorization Audit](evidence/authorization-audit.txt)
- [Terraform Validation](evidence/terraform-validation.txt)
- [Automated Tests](evidence/terraform-test-results.txt)
- [Troubleshooting Report](evidence/troubleshooting.md)

## Skills Demonstrated

- Infrastructure as Code.
- EC2 compute architecture.
- Private network design.
- EBS encryption configuration.
- Cloud security configuration.
- Automated infrastructure testing.
- AWS authorization troubleshooting.

## Cost and Cleanup

No live AWS infrastructure was provisioned.
No new EC2 or EBS resources require cleanup.

## Limitations

Testing used a mocked AWS provider and a fictional AMI ID.
Live EC2 deployment, connectivity and runtime behavior
were not tested.

## Project Outcome

Successfully designed and locally validated a secure
EC2 infrastructure configuration with five passing
automated tests and 14 successful assertions.
