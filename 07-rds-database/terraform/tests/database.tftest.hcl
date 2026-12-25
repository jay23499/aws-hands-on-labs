mock_provider "aws" {
  override_during = plan
}

override_resource {
  target = aws_vpc.main
  values = {
    id = "vpc-0123456789abcdef0"
  }
}

override_resource {
  target = aws_subnet.private_a
  values = {
    id = "subnet-0123456789abcdef1"
  }
}

override_resource {
  target = aws_subnet.private_b
  values = {
    id = "subnet-0123456789abcdef2"
  }
}

override_resource {
  target = aws_security_group.application
  values = {
    id = "sg-0123456789abcdef1"
  }
}

override_resource {
  target = aws_security_group.database
  values = {
    id = "sg-0123456789abcdef2"
  }
}

run "network_configuration" {
  command = apply

  assert {
    condition     = aws_vpc.main.cidr_block == "10.70.0.0/16"
    error_message = "Incorrect VPC CIDR."
  }

  assert {
    condition     = aws_subnet.private_a.availability_zone != aws_subnet.private_b.availability_zone
    error_message = "Subnets must use separate Availability Zones."
  }

  assert {
    condition     = !aws_subnet.private_a.map_public_ip_on_launch && !aws_subnet.private_b.map_public_ip_on_launch
    error_message = "Database subnets must not assign public IPs."
  }

  assert {
    condition = aws_db_subnet_group.database.subnet_ids == toset([
      aws_subnet.private_a.id,
      aws_subnet.private_b.id
    ])
    error_message = "Incorrect database subnet group."
  }
}

run "database_access" {
  command = apply

  assert {
    condition     = aws_db_instance.main.publicly_accessible == false
    error_message = "Database must not be publicly accessible."
  }

  assert {
    condition     = aws_vpc_security_group_ingress_rule.mysql.from_port == 3306 && aws_vpc_security_group_ingress_rule.mysql.to_port == 3306
    error_message = "Only MySQL port 3306 is permitted."
  }

  assert {
    condition     = aws_vpc_security_group_ingress_rule.mysql.referenced_security_group_id == aws_security_group.application.id
    error_message = "Database access must originate from the application security group."
  }

  assert {
    condition     = contains(aws_db_instance.main.vpc_security_group_ids, aws_security_group.database.id)
    error_message = "Incorrect database security group."
  }
}

run "database_configuration" {
  command = apply

  assert {
    condition     = aws_db_instance.main.engine == "mysql"
    error_message = "Database engine must be MySQL."
  }

  assert {
    condition     = aws_db_instance.main.instance_class == "db.t3.micro"
    error_message = "Incorrect database instance class."
  }

  assert {
    condition     = aws_db_instance.main.manage_master_user_password
    error_message = "Managed master credentials must be enabled."
  }
}

run "storage_configuration" {
  command = apply

  assert {
    condition     = aws_db_instance.main.storage_encrypted
    error_message = "Database encryption must be enabled."
  }

  assert {
    condition     = aws_db_instance.main.storage_type == "gp3"
    error_message = "Database storage must use gp3."
  }

  assert {
    condition     = aws_db_instance.main.allocated_storage == 20
    error_message = "Incorrect allocated storage."
  }

  assert {
    condition     = aws_db_instance.main.max_allocated_storage == 100
    error_message = "Incorrect maximum storage capacity."
  }
}

run "high_availability" {
  command = apply

  assert {
    condition     = aws_db_instance.main.multi_az
    error_message = "Multi-AZ must be enabled."
  }

  assert {
    condition     = aws_db_instance.main.auto_minor_version_upgrade
    error_message = "Automatic minor version upgrades must be enabled."
  }
}

run "backup_and_recovery" {
  command = apply

  assert {
    condition     = aws_db_instance.main.backup_retention_period == 7
    error_message = "Backup retention must be seven days."
  }

  assert {
    condition     = aws_db_instance.main.deletion_protection
    error_message = "Deletion protection must be enabled."
  }

  assert {
    condition     = !aws_db_instance.main.skip_final_snapshot
    error_message = "Final snapshot must be enabled."
  }
}
