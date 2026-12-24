# Lab 06 - AWS Load Balancing and Auto Scaling

**Author:** Jerry Williams

**Status:** Local implementation and testing completed.

## Project Overview

Designed a multi-AZ AWS application architecture using
Terraform, Application Load Balancing, EC2 Auto Scaling,
network segmentation and automated health checks.

## Technologies

- AWS CLI
- Terraform
- Application Load Balancer
- EC2 Auto Scaling
- Amazon VPC
- Python
- Git and GitHub

## Proposed Architecture

```mermaid
flowchart TD
    U[Internet Users] --> IGW[Internet Gateway]

    subgraph VPC["VPC 10.60.0.0/16"]
        subgraph Public["Two Public Subnets"]
            ALB[Application Load Balancer]
        end

        subgraph Private["Two Private Subnets"]
            subgraph ASG["Auto Scaling Group"]
                A[EC2 - AZ A]
                B[EC2 - AZ B]
            end
        end

        ALB --> A
        ALB --> B
    end

    IGW --> ALB
```

## Infrastructure Configuration

| Component | Configuration |
|---|---|
| VPC | 10.60.0.0/16 |
| Availability Zones | us-east-1a and us-east-1b |
| Public subnets | 2 |
| Private subnets | 2 |
| Load balancer | Application |
| Application port | 8080 |
| Health check | /health |
| Instance type | t3.micro |
| Minimum capacity | 2 |
| Desired capacity | 2 |
| Maximum capacity | 4 |
| CPU scaling target | 50% |

## Security Controls

- Private application instances.
- No public IP addresses on application instances.
- Application traffic restricted to the ALB security group.
- IMDSv2 required.
- No hardcoded production credentials.

## Automated Testing

Terraform validation passed.

| Test | Result |
|---|---|
| Network configuration | PASS |
| Security configuration | PASS |
| Load balancer configuration | PASS |
| Health check configuration | PASS |
| Launch template configuration | PASS |
| Auto Scaling configuration | PASS |

Total: 6 tests and 20 assertions passed.

## Local Application Simulation

A Python simulation used two local HTTP servers to verify:

- Application health checks.
- Round-robin request distribution.
- Failed server detection.
- Traffic routing to the remaining healthy server.
- Six successful application requests.

## Troubleshooting

- AWS Organizations SCP restrictions prevented live inspection.
- Terraform generated invalid mocked ARN values.
- Terraform generated an invalid launch template identifier.
- Explicit fictional identifiers resolved the mock failures.
- Corrected the working directory before rerunning tests.

All six infrastructure tests passed following troubleshooting.

## Reproduce Testing

Run from the lab directory.

```bash
cd terraform
terraform init
terraform fmt -check -recursive
terraform validate
terraform test -filter=tests/scaling.tftest.hcl
cd ..
python3 scripts/load_balancing_simulation.py
```

## Evidence

- [Authorization audit](evidence/authorization-audit.txt)
- [Terraform validation](evidence/terraform-validation.txt)
- [Terraform tests](evidence/terraform-test-results.txt)
- [Load balancing results](evidence/load-balancing-results.txt)

## Skills Demonstrated

- Infrastructure as Code.
- Multi-AZ architecture.
- Network security.
- Load balancing and Auto Scaling configuration.
- Python automation.
- Infrastructure testing.
- Troubleshooting and failover simulation.

## Cost and Cleanup

No live AWS resources were deployed.
Local Python servers were shut down after testing.

## Limitations

Terraform testing used a mocked AWS provider and fictional AMI.
Python simulated client-side traffic distribution and failover.

Actual AWS load balancing, scaling and instance deployment
were not tested. The design is educational and requires
additional application bootstrap and production security
configuration before live deployment.

## Project Outcome

Successfully completed local infrastructure validation
and demonstrated health-based traffic failover.
