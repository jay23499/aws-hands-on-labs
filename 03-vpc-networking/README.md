# Lab 03 - AWS VPC Networking

**Author:** Jerry Williams

**Status:** Local implementation and testing completed.

## Project Overview

Designed a two-tier AWS network using Terraform
Infrastructure as Code, implementing network segmentation,
routing, and security controls.

## Technologies

- AWS VPC
- AWS CLI
- AWS IAM and Organizations
- Terraform 1.17.3
- HashiCorp AWS Provider 6.75.0
- Python 3
- Git and GitHub
- Visual Studio Code

## Architecture

```mermaid
flowchart TD
    Internet[Internet Users]
    IGW[Internet Gateway]

    subgraph VPC["VPC 10.30.0.0/16"]
        subgraph Public["Public Subnet 10.30.1.0/24"]
            RT[Public Route Table]
            Web[Web Tier - Ports 80 and 443]
        end

        subgraph Private["Private Subnet 10.30.2.0/24"]
            PRT[Private Route Table]
            App[Application Tier - Port 8080]
        end
    end

    Internet --> IGW
    IGW --> RT
    RT --> Web
    Web -->|TCP 8080| App
    PRT --- App
```

The diagram represents the proposed architecture.
No application servers were deployed.

## Network Configuration

| Component | Configuration |
| --- | --- |
| Region | us-east-1 |
| VPC | 10.30.0.0/16 |
| Public subnet | 10.30.1.0/24 |
| Private subnet | 10.30.2.0/24 |
| Public availability zone | us-east-1a |
| Private availability zone | us-east-1b |
| Public default route | Internet gateway |
| Private default route | None |
| DNS support | Enabled |
| NAT gateway | Not provisioned |

## Security Configuration

- Public web ingress allows TCP ports 80 and 443.
- Application ingress allows TCP port 8080 from the web SG.
- Public SSH access is not configured.
- Private subnet public IP assignment is disabled.
- Application outbound traffic is restricted to the VPC.
- Web outbound traffic is unrestricted for this lab.

## Implementation

1. Verified AWS authentication using STS.
2. Investigated AWS networking authorization restrictions.
3. Initialized the Terraform AWS provider.
4. Configured the VPC and subnets.
5. Configured internet gateway and routing.
6. Implemented security groups.
7. Defined Terraform outputs.
8. Developed automated infrastructure tests.
9. Resolved testing errors.
10. Captured validation and testing evidence.

## Reproduce Local Testing

Run the following commands from the terraform directory.

```bash
terraform init
terraform fmt -check -recursive
terraform validate
terraform test -filter=tests/network.tftest.hcl
```

The test file uses a mocked AWS provider.
Do not execute a standalone Terraform apply.

## Automated Test Results

| Test | Result |
| --- | --- |
| VPC configuration | PASS |
| Subnet configuration | PASS |
| Routing configuration | PASS |
| Security configuration | PASS |

- Total test cases: 4
- Passed: 4
- Failed: 0
- Successful assertions: 16

## Troubleshooting

### AWS Authorization Failure

AWS authentication succeeded, but EC2 networking
operations were denied by an AWS Organizations SCP.

Local mocked testing was selected instead of modifying
permissions or deploying live infrastructure.

### Terraform Security Testing Failure

Initial testing returned three passing tests and one failure.

Optional security group attributes returned null values,
causing invalid function argument errors.

Null-safe assertions were implemented using coalesce.
Regression testing confirmed all four tests passed.

## Evidence

- [Authorization Audit](evidence/authorization-audit.txt)
- [Terraform Validation](evidence/terraform-validation.txt)
- [Automated Test Results](evidence/terraform-test-results.txt)
- [Troubleshooting Report](evidence/troubleshooting.md)

## Skills Demonstrated

- Cloud network architecture
- Infrastructure as Code
- Network segmentation
- Security group configuration
- CIDR addressing
- AWS authorization troubleshooting
- Automated infrastructure testing
- Root cause analysis
- Regression testing
- Technical documentation
- Version control

## Cost and Cleanup

No live AWS infrastructure was provisioned.

All infrastructure testing used a mocked AWS provider.

No live resources from this lab require cleanup.

## Limitations

- Live AWS connectivity was not tested.
- AWS SCP restrictions remain unresolved.
- No EC2 instances or application workloads were deployed.
- This design is a learning environment, not a production
  high-availability architecture.

## Project Outcome

Successfully designed and locally validated a two-tier
AWS networking architecture with four passing automated
tests and 16 successful assertions.

## Visual Evidence

### VPC Architecture

![Proposed VPC Architecture](evidence/vpc-architecture.png)

### Automated Terraform Testing

![Four Terraform Tests Passed](evidence/terraform-tests-passed.png)

### VS Code Quality Verification

![Zero Workspace Problems](evidence/vscode-zero-problems.png)

### GitHub Publication

![Successful GitHub Publication](evidence/github-push-success.png)
