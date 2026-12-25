# Lab 07 - AWS RDS Database Engineering and Security

**Author:** Jerry Williams

**Status:** Local implementation and testing completed.

## Project Overview

Designed a secure Amazon RDS MySQL architecture using
Terraform and validated database recovery concepts using
Python and SQLite.

## Technologies

- AWS RDS
- Terraform
- AWS CLI
- Python
- SQLite
- Git and GitHub

## Architecture

```mermaid
flowchart TD
    App[Application Security Group]

    subgraph VPC["VPC 10.70.0.0/16"]
        subgraph A["Private Subnet A - us-east-1a"]
            Primary[Primary MySQL Database]
        end
        subgraph B["Private Subnet B - us-east-1b"]
            Standby[Standby Database]
        end
    end

    App -->|TCP 3306| Primary
    Primary -->|Replication| Standby
    Primary --> Backup[Automated Backups]
```

The diagram represents the proposed architecture,
not deployed AWS infrastructure.

## Database Configuration

| Setting             | Configuration |
| ------------------- | ------------- |
| Database engine     | MySQL         |
| Instance class      | db.t3.micro   |
| Storage             | 20 GiB gp3    |
| Maximum storage     | 100 GiB       |
| Encryption          | Enabled       |
| Public access       | Disabled      |
| Multi-AZ            | Enabled       |
| Backup retention    | 7 days        |
| Deletion protection | Enabled       |
| Master credentials  | RDS managed   |

## Automated Testing

- Network configuration: PASS.
- Database access: PASS.
- Database configuration: PASS.
- Storage configuration: PASS.
- High availability configuration: PASS.
- Backup configuration: PASS.

**Results:** 6 tests and 20 assertions passed.

## Local Database Recovery

A Python and SQLite simulation created three fictional
medical equipment records, backed up the database,
simulated data loss and recovered all three records.

Database integrity verification passed.

## Reproduce Testing

From the terraform directory:

```bash
terraform init
terraform fmt -check -recursive
terraform validate
terraform test -filter=tests/database.tftest.hcl
```

From the lab directory:

```bash
python3 scripts/database_recovery.py
```

## Evidence

- [Authorization Audit](evidence/authorization-audit.txt)
- [Terraform Validation](evidence/terraform-validation.txt)
- [Terraform Tests](evidence/terraform-test-results.txt)
- [Database Recovery](evidence/database-recovery-results.txt)
- [Troubleshooting](evidence/troubleshooting.md)

## Security and Cost Control

- Private database subnet design.
- Restricted application security group access.
- Encrypted storage configuration.
- No hardcoded database passwords.
- No live AWS infrastructure provisioned.

## Limitations

AWS infrastructure testing used a mocked provider.
Database recovery used SQLite rather than Amazon RDS.
Live connectivity, replication and failover were not tested.

## Project Outcome

Successfully designed and locally validated a secure
RDS architecture and demonstrated database backup,
restoration and integrity verification.

## Visual Evidence

### Terraform Automated Testing

![Six Passing Tests](evidence/terraform-tests-passed.png)

### Database Recovery Verification

![Successful Recovery](evidence/database-recovery-passed.png)
