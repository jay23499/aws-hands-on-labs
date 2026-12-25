mock_provider "aws" {
  mock_data "aws_ami" {
    defaults = {
      id = "ami-0123456789abcdef0"
    }
  }
}

run "network_configuration" {
  command = plan

  assert {
    condition     = aws_vpc.main.cidr_block == "10.90.0.0/16"
    error_message = "VPC CIDR is incorrect."
  }

  assert {
    condition = toset([
      for subnet in aws_subnet.public : subnet.availability_zone
    ]) == toset(["us-east-1a", "us-east-1b"])

    error_message = "Two availability zones are required."
  }
}

run "security_configuration" {
  command = plan

  assert {
    condition     = one(aws_security_group.alb.ingress).from_port == 80
    error_message = "ALB must accept HTTP traffic."
  }

  assert {
    condition     = aws_s3_bucket_public_access_block.assets.block_public_policy
    error_message = "S3 public policies must be blocked."
  }

  assert {
    condition     = aws_s3_bucket_public_access_block.assets.restrict_public_buckets
    error_message = "S3 bucket must restrict public access."
  }
}

run "website_configuration" {
  command = plan

  assert {
    condition     = length(aws_instance.website) == 2
    error_message = "Two EC2 instances are required."
  }

  assert {
    condition     = aws_s3_object.website["red"].key == "red/index.html"
    error_message = "Red website object is incorrect."
  }

  assert {
    condition     = aws_s3_object.website["blue"].key == "blue/index.html"
    error_message = "Blue website object is incorrect."
  }
}

run "load_balancer_configuration" {
  command = plan

  assert {
    condition     = aws_lb.main.load_balancer_type == "application"
    error_message = "An Application Load Balancer is required."
  }

  assert {
    condition     = aws_lb_listener.http.port == 80
    error_message = "Listener must use HTTP port 80."
  }

  assert {
    condition     = one(aws_lb_target_group.website["red"].health_check).path == "/red/index.html"
    error_message = "Red health check is incorrect."
  }

  assert {
    condition     = one(aws_lb_target_group.website["blue"].health_check).path == "/blue/index.html"
    error_message = "Blue health check is incorrect."
  }
}

run "path_based_routing" {
  command = plan

  assert {
    condition = toset(
      one(one(aws_lb_listener_rule.path["red"].condition).path_pattern).values
    ) == toset(["/red", "/red/*"])

    error_message = "Red path routing is incorrect."
  }

  assert {
    condition = toset(
      one(one(aws_lb_listener_rule.path["blue"].condition).path_pattern).values
    ) == toset(["/blue", "/blue/*"])

    error_message = "Blue path routing is incorrect."
  }
}

run "host_based_routing" {
  command = plan

  assert {
    condition = contains(
      one(one(aws_lb_listener_rule.host["red"].condition).host_header).values,
      "red.example.test"
    )

    error_message = "Red host rule is incorrect."
  }

  assert {
    condition = contains(
      one(one(aws_lb_listener_rule.host["blue"].condition).host_header).values,
      "blue.example.test"
    )

    error_message = "Blue host rule is incorrect."
  }

  assert {
    condition     = aws_lb_listener_rule.host["blue"].priority < aws_lb_listener_rule.path["red"].priority
    error_message = "Host routing must take precedence."
  }
}

run "dns_configuration" {
  command = plan

  variables {
    domain_name    = "example.test"
    hosted_zone_id = "Z0123456789EXAMPLE"
  }

  assert {
    condition = toset(keys(aws_route53_record.alias)) == toset([
      "example.test",
      "red.example.test",
      "blue.example.test"
    ])

    error_message = "Three DNS alias records are required."
  }
}
