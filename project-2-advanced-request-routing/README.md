# Project 02 - Advanced Request Routing

**Author:** Jerry Williams

## Overview

Designed an AWS Application Load Balancer architecture
with path-based and host-based routing using Terraform.

Demonstrated routing locally using Docker, Apache and NGINX.

## Technologies

- AWS EC2 and Application Load Balancer
- Amazon VPC, S3, IAM and Route 53
- Terraform and mocked provider tests
- Docker Compose, Apache and NGINX
- Python automated testing

## Architecture

- Two proposed EC2 instances across availability zones
- Two target groups with independent health checks
- Path-based and host-based listener rules
- Private S3 storage for website assets
- IAM role for restricted S3 read access
- Separate load balancer and web server security groups
- Optional Route 53 alias records

## Verification Results

| Test suite | Passed | Failed |
| --- | --- | --- |
| Local routing | 7 | 0 |
| Terraform mocked tests | 7 | 0 |
| Total | 14 | 0 |

Terraform configuration validation also passed.

## Troubleshooting

Host-based routing initially returned HTTP 404
because the NGINX configuration contained only path rules.

Inspected the active configuration, added virtual host
rules, validated NGINX syntax and reloaded the service.

All seven local routing tests subsequently passed.

## Run the Local Demonstration

    docker compose -p arr-lab up -d
    python3 scripts/test_routing.py

Example endpoints:

- http://127.0.0.1:8088/red
- http://127.0.0.1:8088/blue

Host-header verification:

    curl -H "Host: red.example.test" http://127.0.0.1:8088/
    curl -H "Host: blue.example.test" http://127.0.0.1:8088/

## Validate Terraform

    cd terraform
    terraform init
    terraform fmt -check -recursive
    terraform validate
    terraform test

## Deployment Scope

AWS resources were designed and tested using mocked
providers because of account authorization restrictions.
No live AWS deployment or public DNS registration was
performed. The HTTP configuration is for training.

## Local Cleanup

    docker compose -p arr-lab down

## Evidence

- evidence/docker-status.txt
- evidence/routing-test-results.txt
- evidence/terraform-validation.txt
- evidence/terraform-test-results.txt
