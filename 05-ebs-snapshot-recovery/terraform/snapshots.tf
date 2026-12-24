resource "aws_ebs_snapshot" "backup" {
  volume_id   = aws_ebs_volume.primary.id
  description = "Portfolio EBS backup snapshot"

  tags = {
    Name        = "portfolio-ebs-snapshot"
    Project     = "aws-hands-on-labs"
    Environment = "lab"
    ManagedBy   = "Terraform"
  }
}

resource "aws_ebs_volume" "restored" {
  availability_zone = "us-east-1a"
  snapshot_id       = aws_ebs_snapshot.backup.id
  size              = 20
  type              = "gp3"
  encrypted         = true
  iops              = 3000
  throughput        = 125

  tags = {
    Name        = "portfolio-recovered-volume"
    Project     = "aws-hands-on-labs"
    Environment = "lab"
    ManagedBy   = "Terraform"
  }
}
