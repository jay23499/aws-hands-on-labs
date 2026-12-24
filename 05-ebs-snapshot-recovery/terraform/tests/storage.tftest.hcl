mock_provider "aws" {}

run "primary_storage_configuration" {
  command = plan

  assert {
    condition     = aws_ebs_volume.primary.size == 20
    error_message = "Primary volume must be 20 GiB."
  }

  assert {
    condition     = aws_ebs_volume.primary.type == "gp3"
    error_message = "Primary volume must use gp3."
  }

  assert {
    condition     = aws_ebs_volume.primary.availability_zone == "us-east-1a"
    error_message = "Incorrect availability zone."
  }
}

run "storage_encryption" {
  command = plan

  assert {
    condition     = aws_ebs_volume.primary.encrypted
    error_message = "Primary volume must be encrypted."
  }

  assert {
    condition     = aws_ebs_volume.restored.encrypted
    error_message = "Recovered volume must be encrypted."
  }
}

run "storage_performance" {
  command = plan

  assert {
    condition     = aws_ebs_volume.primary.iops == 3000
    error_message = "Primary volume must have 3000 IOPS."
  }

  assert {
    condition     = aws_ebs_volume.primary.throughput == 125
    error_message = "Throughput must be 125 MiB/s."
  }
}

run "snapshot_configuration" {
  command = apply

  assert {
    condition     = aws_ebs_snapshot.backup.volume_id == aws_ebs_volume.primary.id
    error_message = "Snapshot must reference the primary volume."
  }

  assert {
    condition     = aws_ebs_snapshot.backup.tags["Project"] == "aws-hands-on-labs"
    error_message = "Snapshot project tag is incorrect."
  }
}

run "disaster_recovery_configuration" {
  command = apply

  assert {
    condition     = aws_ebs_volume.restored.snapshot_id == aws_ebs_snapshot.backup.id
    error_message = "Recovered volume must reference the backup snapshot."
  }

  assert {
    condition     = aws_ebs_volume.restored.size == aws_ebs_volume.primary.size
    error_message = "Recovered volume size must match the primary volume."
  }

  assert {
    condition     = aws_ebs_volume.restored.type == "gp3"
    error_message = "Recovered volume must use gp3."
  }
}
