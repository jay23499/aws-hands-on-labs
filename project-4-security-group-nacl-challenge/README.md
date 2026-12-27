# Project 04 - Security Group and NACL Challenge

## Author
Jerry Williams - AWS Cloud Engineering

## Objective
Design a secure AWS VPC architecture and validate network
connectivity using security groups, network ACLs, HTTP,
SSH and ICMP.

## Architecture
- VPC: 10.40.0.0/16
- Two public subnets across separate Availability Zones
- Internet Gateway and public route table
- Two EC2 instance configurations
- Security groups SGA and SGB
- Configurable network ACL deny rules
- IMDSv2 and encrypted gp3 root volumes
- No NAT Gateway

## Tools
Terraform, AWS CLI, Docker, Apache, Python and iptables.

## Deployment limitation
AWS EC2 DescribeVpcs was denied by an Organizations SCP.
No live AWS infrastructure was deployed.

Terraform uses a mocked provider and placeholder AMI.
Docker containers emulate network filtering at their boundaries.
The local simulation is not an actual AWS VPC or subnet NACL.
SSH testing verifies TCP port reachability, not EC2 Instance
Connect authentication.

## Security improvements
- Restricted SSH to a simulated trusted client
- Restricted HTTP access to Server A
- Demonstrated NACL deny precedence
- Restricted Server B HTTP to Server A
- Enabled bidirectional ICMP
- Bound published HTTP ports to localhost

## Test results

| Validation | Result |
|---|---|
| Terraform tests | 5/5 passed |
| Terraform assertions | 15 |
| Local connectivity tests | 25/25 passed |
| Total automated tests | 30/30 passed |

## Reproduce

Run Terraform tests from the terraform directory:

    terraform init -backend=false
    terraform validate
    terraform test

Run the local simulation from the project directory:

    docker compose up -d --build
    python3 tests/test_connectivity.py

Do not run terraform apply.

## Cleanup

    docker compose down

## Evidence
See the evidence directory for validation results,
connectivity tests and the sanitized authorization audit.

## Lessons learned
Security groups are stateful and allow traffic based on
configured permissions. Network ACLs are stateless and
evaluate numbered rules in ascending order. A matching
NACL deny can prevent traffic even when a security group
would otherwise allow it.
