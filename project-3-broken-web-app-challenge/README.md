# Project 03 - Broken Web App Challenge

## Overview

Investigated four infrastructure configuration faults
in a 28-resource AWS CloudFormation template.

Built a local troubleshooting environment using
Docker, Apache and Python to reproduce and resolve
the infrastructure failures.

## Technologies

- AWS CloudFormation
- Amazon EC2
- Application Load Balancer
- Auto Scaling Groups
- Security Groups
- Docker Compose
- Python automated testing
- Git and GitHub

## Architecture

Client -> Load Balancer -> Two Apache Web Servers

See [Architecture Diagram](diagrams/architecture.mmd).

## Root Causes

| Problem | Resolution |
| --- | --- |
| Incorrect ALB subnet placement | Restored listener accessibility |
| Missing target group attachment | Registered both targets |
| Incorrect security group port | Restored backend HTTP connectivity |
| Health check filename typo | Corrected health check path |

## Reproduce the Broken Environment

Run `bash scripts/start_lab.sh broken`.

## Start the Recovered Environment

Run `bash scripts/start_lab.sh recovered`.

Open http://127.0.0.1:8089 in your browser.

## Automated Testing

Run `python3 scripts/test_recovery.py`.

- Seven tests passed.
- Zero tests failed.
- Both web servers healthy.
- Round-robin routing verified.
- Recovery reproducibility verified.
- Original template integrity verified.

## Evidence

See the evidence directory for troubleshooting logs,
test results and root cause analysis.

## Environment Limitations

AWS Organizations SCP restrictions prevented live
deployment. All recovery operations were performed
in a local simulation of the proposed AWS architecture.

## Course Reference

Digital Cloud Training, Cloud Mastery Bootcamp:
Broken Web App Challenge.

The original course template was preserved unchanged
and is not redistributed in this repository.

## Author

Jerry Williams - Cloud Engineering Portfolio
