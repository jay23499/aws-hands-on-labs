# Lab 02 - AWS S3 Storage, Security and Recovery

## Author

Jerry Williams | Cloud Engineering Portfolio

## Project Objective

Demonstrate AWS storage administration, security
auditing, data protection, disaster recovery,
and storage lifecycle management.

## Technologies

- Amazon S3
- AWS CLI and STS
- Docker and Docker Compose
- LocalStack 4.0.3
- SHA-256
- JSON
- VS Code
- Git and GitHub

## Architecture

```mermaid
flowchart TD
    A[MacBook Pro - AWS CLI] --> B[Live AWS S3]
    A --> C[Docker LocalStack]
    B --> D[Read-only Security Audit]
    C --> E[Local S3 Bucket]
    E --> F[Object Versioning]
    E --> G[Data Recovery]
    E --> H[Lifecycle Management]
    D --> I[GitHub Portfolio]
    F --> I
    G --> I
    H --> I
```

## Live AWS Security Audit

- Verified AWS authentication.
- Inspected one existing S3 bucket.
- Confirmed region us-east-2.
- Verified all four public access block settings.
- Confirmed AES256 server-side encryption.
- Identified that versioning was not enabled.
- Recommended versioning for recovery workloads.

## Local S3 Implementation

- Deployed LocalStack using Docker Compose.
- Restricted access to localhost port 4566.
- Created a simulated S3 bucket.
- Uploaded and downloaded test objects.
- Verified SHA-256 file integrity.
- Enabled object versioning.
- Preserved three object versions.
- Simulated an accidental file overwrite.
- Recovered the previous file version.
- Configured 30-day noncurrent version expiration.

## Test Results

| Test | Result |
| --- | --- |
| AWS authentication | PASS |
| Security audit | PASS |
| Encryption inspection | PASS |
| Docker health | PASS |
| Object upload | PASS |
| Object download | PASS |
| SHA-256 verification | PASS |
| Object versioning | PASS |
| Previous version recovery | PASS |
| Lifecycle configuration | PASS |
| Container shutdown | PASS |

## Troubleshooting

### Problem

Docker CLI could not connect to the Docker daemon.

### Resolution

Started Docker Desktop and verified the Docker
server version before deploying LocalStack.

### Outcome

LocalStack started successfully and passed
its health check.

## Security Best Practices

- Follow least-privilege principles.
- Avoid hardcoded production credentials.
- Block unintended public access.
- Encrypt stored data.
- Verify file integrity.
- Enable versioning for recovery workloads.
- Separate live infrastructure from local testing.

## Evidence

- [Security Audit](evidence/security-audit.txt)
- [Container Status](evidence/container-status.txt)
- [Transfer Checksums](evidence/transfer-checksums.txt)
- [Versioning Status](evidence/versioning-status.json)
- [Object Versions](evidence/object-versions.txt)
- [Recovery Checksums](evidence/recovery-checksums.txt)
- [Recovery Result](evidence/recovery-result.txt)
- [Lifecycle Verification](evidence/lifecycle-verification.json)

## Cost and Cleanup

Live AWS operations were read-only.
All storage modifications occurred locally.
No new live AWS infrastructure was provisioned.
The LocalStack container was stopped successfully.

## Limitations

LocalStack simulates AWS S3 functionality.
Actual automatic expiration was not tested.
Persistent container storage was not configured.

## Project Status

Technical implementation and validation completed.
