resource "aws_ebs_volume" "primary" {
  availability_zone = "us-east-1a"
  size              = 20
  type              = "gp3"
  encrypted         = true
  iops              = 3000
  throughput        = 125

  tags = {
    Name        = "portfolio-primary-volume"
    Project     = "aws-hands-on-labs"
    Environment = "lab"
    ManagedBy   = "Terraform"
  }
}
