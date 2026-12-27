mock_provider "aws" {}

run "baseline_network" {
  command = plan

  assert {
    condition     = aws_vpc.lab.cidr_block == "10.40.0.0/16"
    error_message = "Incorrect VPC CIDR."
  }

  assert {
    condition     = aws_subnet.public_a.map_public_ip_on_launch && aws_subnet.public_b.map_public_ip_on_launch
    error_message = "Public IP assignment failed."
  }

  assert {
    condition     = aws_subnet.public_a.availability_zone != aws_subnet.public_b.availability_zone
    error_message = "Incorrect AZ configuration."
  }

  assert {
    condition     = aws_instance.server_a.instance_type == "t3.micro" && aws_instance.server_b.instance_type == "t3.micro"
    error_message = "Incorrect instance types."
  }
}

run "baseline_security" {
  command = plan

  assert {
    condition     = aws_vpc_security_group_ingress_rule.http_a.cidr_ipv4 == "0.0.0.0/0"
    error_message = "HTTP A baseline failed."
  }

  assert {
    condition     = length(aws_vpc_security_group_ingress_rule.http_b_public) == 1
    error_message = "HTTP B baseline failed."
  }

  assert {
    condition     = aws_vpc_security_group_ingress_rule.icmp_b_from_a.ip_protocol == "icmp"
    error_message = "ICMP rule failed."
  }

  assert {
    condition     = aws_vpc_security_group_ingress_rule.ssh["a"].cidr_ipv4 == "203.0.113.10/32" && aws_vpc_security_group_ingress_rule.ssh["b"].cidr_ipv4 == "203.0.113.10/32"
    error_message = "SSH restriction failed."
  }
}

run "restrict_http_to_home" {
  command = plan

  variables {
    restrict_sga_http = true
  }

  assert {
    condition     = aws_vpc_security_group_ingress_rule.http_a.cidr_ipv4 == "203.0.113.10/32"
    error_message = "HTTP restriction failed."
  }
}

run "nacl_deny_precedence" {
  command = plan

  variables {
    restrict_sga_http = true
    deny_home         = true
  }

  assert {
    condition     = length(aws_network_acl_rule.deny_home_a) == 1
    error_message = "NACL deny rule missing."
  }

  assert {
    condition     = aws_network_acl_rule.deny_home_a[0].rule_number < aws_network_acl_rule.allow_inbound["a"].rule_number
    error_message = "Incorrect rule order."
  }

  assert {
    condition     = aws_network_acl_rule.deny_home_a[0].rule_action == "deny"
    error_message = "Deny action missing."
  }
}

run "final_hardened_configuration" {
  command = plan

  variables {
    restrict_sga_http  = true
    restrict_sgb_http  = true
    deny_home          = true
    bidirectional_icmp = true
  }

  assert {
    condition     = length(aws_vpc_security_group_ingress_rule.http_b_public) == 0
    error_message = "Public HTTP still enabled."
  }

  assert {
    condition     = length(aws_vpc_security_group_ingress_rule.http_b_from_a) == 1
    error_message = "SGA HTTP rule missing."
  }

  assert {
    condition     = length(aws_vpc_security_group_ingress_rule.icmp_a_from_b) == 1
    error_message = "Reverse ICMP missing."
  }
}
