mock_provider "aws" {

  mock_resource "aws_launch_template" {
    defaults = {
      id = "lt-0123456789abcdef0"
    }
  }

  mock_resource "aws_lb" {
    defaults = {
      arn = "arn:aws:elasticloadbalancing:us-east-1:123456789012:loadbalancer/app/portfolio-alb/1234567890abcdef"
    }
  }

  mock_resource "aws_lb_target_group" {
    defaults = {
      arn = "arn:aws:elasticloadbalancing:us-east-1:123456789012:targetgroup/portfolio-app-tg/1234567890abcdef"
    }
  }
}

run "network_configuration" {
  command = apply

  assert {
    condition     = aws_vpc.main.cidr_block == "10.60.0.0/16"
    error_message = "Incorrect VPC CIDR."
  }

  assert {
    condition     = length(aws_subnet.public) == 2 && length(aws_subnet.private) == 2
    error_message = "Four subnets are required."
  }

  assert {
    condition = length(toset([
      for subnet in aws_subnet.private : subnet.availability_zone
    ])) == 2
    error_message = "Private subnets must span two Availability Zones."
  }

  assert {
    condition = alltrue([
      for subnet in aws_subnet.private : !subnet.map_public_ip_on_launch
    ])
    error_message = "Private subnets must not assign public IPs."
  }

  assert {
    condition     = length(coalesce(aws_route_table.private.route, [])) == 0
    error_message = "Private routing must not contain an explicit external route."
  }
}

run "security_configuration" {
  command = apply

  assert {
    condition = (
      aws_vpc_security_group_ingress_rule.alb_http.from_port == 80 &&
      aws_vpc_security_group_ingress_rule.alb_http.to_port == 80 &&
      aws_vpc_security_group_ingress_rule.alb_http.cidr_ipv4 == "0.0.0.0/0"
    )
    error_message = "ALB HTTP ingress is incorrect."
  }

  assert {
    condition = (
      aws_vpc_security_group_egress_rule.alb_to_app.referenced_security_group_id == aws_security_group.app.id &&
      aws_vpc_security_group_egress_rule.alb_to_app.from_port == 8080 &&
      aws_vpc_security_group_egress_rule.alb_to_app.to_port == 8080
    )
    error_message = "ALB outbound traffic must target the application group."
  }

  assert {
    condition = (
      aws_vpc_security_group_ingress_rule.app_from_alb.referenced_security_group_id == aws_security_group.alb.id &&
      aws_vpc_security_group_ingress_rule.app_from_alb.from_port == 8080 &&
      aws_vpc_security_group_ingress_rule.app_from_alb.to_port == 8080
    )
    error_message = "Application traffic must originate from the ALB security group."
  }
}

run "load_balancer_configuration" {
  command = apply

  assert {
    condition     = aws_lb.main.load_balancer_type == "application" && !aws_lb.main.internal
    error_message = "Expected an internet-facing Application Load Balancer."
  }

  assert {
    condition = toset(aws_lb.main.subnets) == toset([
      for subnet in aws_subnet.public : subnet.id
    ])
    error_message = "Load balancer must use public subnets."
  }

  assert {
    condition = (
      aws_lb_listener.http.port == 80 &&
      one(aws_lb_listener.http.default_action).target_group_arn == aws_lb_target_group.app.arn
    )
    error_message = "HTTP listener must forward to the application target group."
  }
}

run "health_check_configuration" {
  command = apply

  assert {
    condition = (
      one(aws_lb_target_group.app.health_check).path == "/health" &&
      one(aws_lb_target_group.app.health_check).matcher == "200"
    )
    error_message = "Health check must expect HTTP 200."
  }

  assert {
    condition     = aws_autoscaling_group.app.health_check_type == "ELB"
    error_message = "Auto Scaling must use load balancer health checks."
  }
}

run "launch_template_configuration" {
  command = apply

  assert {
    condition     = aws_launch_template.app.instance_type == "t3.micro"
    error_message = "Incorrect instance type."
  }

  assert {
    condition     = one(aws_launch_template.app.metadata_options).http_tokens == "required"
    error_message = "IMDSv2 must be required."
  }

  assert {
    condition     = tostring(one(aws_launch_template.app.network_interfaces).associate_public_ip_address) == "false"
    error_message = "Instances must not receive public IP addresses."
  }
}

run "autoscaling_configuration" {
  command = apply

  assert {
    condition = (
      aws_autoscaling_group.app.min_size == 2 &&
      aws_autoscaling_group.app.desired_capacity == 2 &&
      aws_autoscaling_group.app.max_size == 4
    )
    error_message = "Incorrect scaling capacity."
  }

  assert {
    condition = toset(aws_autoscaling_group.app.vpc_zone_identifier) == toset([
      for subnet in aws_subnet.private : subnet.id
    ])
    error_message = "Instances must launch in private subnets."
  }

  assert {
    condition = contains(
      aws_autoscaling_group.app.target_group_arns,
      aws_lb_target_group.app.arn
    )
    error_message = "Auto Scaling must register instances with the target group."
  }

  assert {
    condition = (
      aws_autoscaling_policy.cpu.policy_type == "TargetTrackingScaling" &&
      one(aws_autoscaling_policy.cpu.target_tracking_configuration).target_value == 50
    )
    error_message = "CPU target tracking must use a 50 percent target."
  }
}
