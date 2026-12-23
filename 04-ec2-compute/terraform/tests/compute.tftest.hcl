mock_provider "aws" {}

variables {
  ami_id = "ami-0123456789abcdef0"
}

run "network_configuration" {
  command = plan

  assert {
    condition     = aws_vpc.main.cidr_block == "10.40.0.0/16"
    error_message = "Incorrect VPC CIDR."
  }

  assert {
    condition     = aws_subnet.private.cidr_block == "10.40.1.0/24"
    error_message = "Incorrect private subnet CIDR."
  }

  assert {
    condition     = !aws_subnet.private.map_public_ip_on_launch
    error_message = "Public IP assignment must be disabled."
  }
}

run "compute_configuration" {
  command = plan

  assert {
    condition     = aws_instance.app.instance_type == "t3.micro"
    error_message = "Incorrect EC2 instance type."
  }

  assert {
    condition     = !aws_instance.app.associate_public_ip_address
    error_message = "EC2 must not receive a public IP."
  }

  assert {
    condition     = aws_instance.app.tags["ManagedBy"] == "Terraform"
    error_message = "Required resource tag is missing."
  }
}

run "storage_configuration" {
  command = plan

  assert {
    condition     = one(aws_instance.app.root_block_device).encrypted
    error_message = "EBS encryption must be enabled."
  }

  assert {
    condition     = one(aws_instance.app.root_block_device).volume_size == 20
    error_message = "EBS volume must be 20 GiB."
  }

  assert {
    condition     = one(aws_instance.app.root_block_device).volume_type == "gp3"
    error_message = "EBS volume must use gp3."
  }

  assert {
    condition     = one(aws_instance.app.root_block_device).delete_on_termination
    error_message = "Root storage must be deleted on termination."
  }
}

run "metadata_security" {
  command = plan

  assert {
    condition     = one(aws_instance.app.metadata_options).http_tokens == "required"
    error_message = "IMDSv2 tokens must be required."
  }

  assert {
    condition     = one(aws_instance.app.metadata_options).http_put_response_hop_limit == 1
    error_message = "Metadata hop limit must be one."
  }
}

run "security_group_configuration" {
  command = plan

  assert {
    condition     = length(coalesce(aws_security_group.ec2.ingress, [])) == 0
    error_message = "Inbound rules must be empty."
  }

  assert {
    condition     = length(coalesce(aws_security_group.ec2.egress, [])) == 0
    error_message = "Outbound rules must be empty."
  }
}
