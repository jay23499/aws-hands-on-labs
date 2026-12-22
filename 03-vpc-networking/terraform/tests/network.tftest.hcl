mock_provider "aws" {}

run "vpc_configuration" {
  command = plan

  assert {
    condition     = aws_vpc.main.cidr_block == "10.30.0.0/16"
    error_message = "Incorrect VPC CIDR block."
  }

  assert {
    condition     = aws_vpc.main.enable_dns_support
    error_message = "DNS support must be enabled."
  }

  assert {
    condition     = aws_vpc.main.enable_dns_hostnames
    error_message = "DNS hostnames must be enabled."
  }
}

run "subnet_configuration" {
  command = plan

  assert {
    condition     = aws_subnet.public.cidr_block == "10.30.1.0/24"
    error_message = "Incorrect public subnet CIDR."
  }

  assert {
    condition     = aws_subnet.private.cidr_block == "10.30.2.0/24"
    error_message = "Incorrect private subnet CIDR."
  }

  assert {
    condition     = aws_subnet.public.map_public_ip_on_launch
    error_message = "Public IP assignment must be enabled."
  }

  assert {
    condition     = !aws_subnet.private.map_public_ip_on_launch
    error_message = "Private subnet must not assign public IPs."
  }
}

run "routing_configuration" {
  command = apply

  assert {
    condition     = aws_internet_gateway.main.vpc_id == aws_vpc.main.id
    error_message = "Internet gateway must belong to the VPC."
  }

  assert {
    condition = anytrue([
      for route in aws_route_table.public.route :
      route.cidr_block == "0.0.0.0/0" &&
      route.gateway_id == aws_internet_gateway.main.id
    ])
    error_message = "Public internet route is missing."
  }

  assert {
    condition = alltrue([
      for route in aws_route_table.private.route :
      route.cidr_block != "0.0.0.0/0"
    ])
    error_message = "Private subnet must not have a default IPv4 route."
  }

  assert {
    condition = (
      aws_route_table_association.public.subnet_id == aws_subnet.public.id &&
      aws_route_table_association.public.route_table_id == aws_route_table.public.id
    )
    error_message = "Public route table association is incorrect."
  }

  assert {
    condition = (
      aws_route_table_association.private.subnet_id == aws_subnet.private.id &&
      aws_route_table_association.private.route_table_id == aws_route_table.private.id
    )
    error_message = "Private route table association is incorrect."
  }
}

run "security_configuration" {
  command = apply

  assert {
    condition = (
      length(aws_security_group.web.ingress) == 2 &&
      alltrue([
        for rule in aws_security_group.web.ingress :
        rule.protocol == "tcp" &&
        rule.from_port == rule.to_port &&
        contains([80, 443], rule.from_port) &&
        contains(rule.cidr_blocks, "0.0.0.0/0")
      ]) &&
      toset([
        for rule in aws_security_group.web.ingress :
        rule.from_port
      ]) == toset([80, 443])
    )
    error_message = "Web ingress must allow HTTP and HTTPS only."
  }

  assert {
    condition = (
      length(aws_security_group.app.ingress) == 1 &&
      alltrue([
        for rule in aws_security_group.app.ingress :
        rule.from_port == 8080 &&
        rule.to_port == 8080 &&
        rule.protocol == "tcp" &&
        toset(rule.security_groups) == toset([aws_security_group.web.id]) &&
        length(coalesce(rule.cidr_blocks, [])) == 0 &&
        length(coalesce(rule.ipv6_cidr_blocks, [])) == 0
      ])
    )
    error_message = "Application ingress must come from the web security group only."
  }

  assert {
    condition = alltrue([
      for rule in aws_security_group.web.ingress :
      rule.from_port != 22
    ])
    error_message = "Public SSH access is prohibited."
  }

  assert {
    condition = (
      length(aws_security_group.app.egress) == 1 &&
      alltrue([
        for rule in aws_security_group.app.egress :
        toset(rule.cidr_blocks) == toset(["10.30.0.0/16"]) &&
        length(coalesce(rule.ipv6_cidr_blocks, [])) == 0
      ])
    )
    error_message = "Application outbound traffic must be restricted to the VPC."
  }
}
