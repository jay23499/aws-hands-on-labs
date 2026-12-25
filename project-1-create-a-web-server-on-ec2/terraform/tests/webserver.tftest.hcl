mock_provider "aws" {
  mock_data "aws_ami" {
    defaults = {
      id = "ami-0123456789abcdef0"
    }
  }

  mock_resource "aws_vpc" {
    defaults = {
      id = "vpc-0123456789abcdef0"
    }
  }

  mock_resource "aws_subnet" {
    defaults = {
      id = "subnet-0123456789abcdef0"
    }
  }

  mock_resource "aws_security_group" {
    defaults = {
      id = "sg-0123456789abcdef0"
    }
  }

  mock_resource "aws_internet_gateway" {
    defaults = {
      id = "igw-0123456789abcdef0"
    }
  }

  mock_resource "aws_route_table" {
    defaults = {
      id = "rtb-0123456789abcdef0"
    }
  }
}

run "network_configuration" {
  command = apply

  assert {
    condition     = aws_vpc.main.cidr_block == "10.80.0.0/16"
    error_message = "Incorrect VPC CIDR."
  }

  assert {
    condition     = aws_subnet.public.map_public_ip_on_launch
    error_message = "Public IP assignment must be enabled."
  }

  assert {
    condition     = aws_subnet.public.vpc_id == aws_vpc.main.id
    error_message = "Subnet must belong to the VPC."
  }

  assert {
    condition = anytrue([
      for route in aws_route_table.public.route :
      route.cidr_block == "0.0.0.0/0" &&
      route.gateway_id == aws_internet_gateway.main.id
    ])
    error_message = "Public internet route is missing."
  }
}

run "security_configuration" {
  command = apply

  assert {
    condition     = length(aws_security_group.web.ingress) == 1
    error_message = "Only one inbound rule is expected."
  }

  assert {
    condition = alltrue([
      for rule in aws_security_group.web.ingress :
      rule.from_port == 80 &&
      rule.to_port == 80 &&
      rule.protocol == "tcp" &&
      contains(rule.cidr_blocks, "0.0.0.0/0")
    ])
    error_message = "HTTP access must be configured correctly."
  }

  assert {
    condition     = aws_security_group.web.vpc_id == aws_vpc.main.id
    error_message = "Security group must belong to the VPC."
  }
}

run "compute_configuration" {
  command = apply

  assert {
    condition     = aws_instance.web.instance_type == "t2.micro"
    error_message = "Incorrect EC2 instance type."
  }

  assert {
    condition     = aws_instance.web.associate_public_ip_address
    error_message = "EC2 must request a public IP address."
  }

  assert {
    condition = (
      aws_instance.web.subnet_id == aws_subnet.public.id &&
      contains(
        aws_instance.web.vpc_security_group_ids,
        aws_security_group.web.id
      )
    )
    error_message = "EC2 network configuration is incorrect."
  }
}

run "storage_and_metadata_security" {
  command = apply

  assert {
    condition     = one(aws_instance.web.root_block_device).encrypted
    error_message = "EBS storage must be encrypted."
  }

  assert {
    condition     = one(aws_instance.web.root_block_device).volume_type == "gp3"
    error_message = "Expected gp3 storage."
  }

  assert {
    condition     = one(aws_instance.web.root_block_device).delete_on_termination
    error_message = "Root volume cleanup must be enabled."
  }

  assert {
    condition     = one(aws_instance.web.metadata_options).http_tokens == "required"
    error_message = "IMDSv2 must be required."
  }
}

run "user_data_configuration" {
  command = apply

  assert {
    condition     = length(aws_instance.web.user_data) > 0
    error_message = "User Data is missing."
  }

  assert {
    condition     = strcontains(local.web_user_data, "dnf install -y httpd")
    error_message = "Apache installation command is missing."
  }

  assert {
    condition = (
      strcontains(local.web_user_data, "systemctl enable --now httpd") &&
      strcontains(local.web_user_data, "/var/www/html/index.html")
    )
    error_message = "Apache startup or webpage configuration is missing."
  }
}
