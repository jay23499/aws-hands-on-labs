# Project 01 - Custom Apache Web Server on EC2

## Author

Jerry Williams | Cloud Engineering Portfolio

## Objective

Design an automated EC2 Apache web server using
Amazon Linux 2023, Terraform and AWS User Data.

## Technologies

- AWS EC2 and VPC
- Amazon Linux 2023
- Apache HTTP Server
- Terraform
- Docker
- Python, Bash, HTML and CSS

## Architecture and Security

- Public subnet and internet gateway
- EC2 t2.micro instance configuration
- HTTP port 80
- Encrypted gp3 root storage
- IMDSv2 required
- SSH disabled
- Automated Apache installation and startup

## Results

- Apache 2.4.72 verified locally.
- HTTP 200 returned.
- Custom webpage content verified.
- User Data syntax validated.
- Five mocked Terraform tests passed.
- Seventeen infrastructure assertions passed.

## Troubleshooting

- Resolved Docker daemon connectivity.
- Built the missing container image.
- Resolved connection refused by starting Apache.
- Corrected invalid Terraform assertions.

## Evidence

- [Apache Validation](evidence/apache-validation.txt)
- [Website Tests](evidence/website-test-results.txt)
- [Terraform Validation](evidence/terraform-validation.txt)
- [Terraform Tests](evidence/terraform-test-results.txt)

## Limitations and Cleanup

No live AWS resources were provisioned.
Terraform tests used a mocked AWS provider.
Apache ran locally in an Amazon Linux 2023 container.
Live EC2 User Data execution was not tested.

## Outcome

Successfully designed and locally verified an automated
Apache web server and customized portfolio webpage.
