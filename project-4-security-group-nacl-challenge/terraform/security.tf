variable "restrict_sga_http" {
  type    = bool
  default = false
}

variable "restrict_sgb_http" {
  type    = bool
  default = false
}

variable "deny_home" {
  type    = bool
  default = false
}

variable "bidirectional_icmp" {
  type    = bool
  default = false
}

locals {
  home_cidr = "203.0.113.10/32"
}

resource "aws_security_group" "sga" {
  name        = "lab4-SGA"
  description = "Security group for instance A"
  vpc_id      = aws_vpc.lab.id
}

resource "aws_security_group" "sgb" {
  name        = "lab4-SGB"
  description = "Security group for instance B"
  vpc_id      = aws_vpc.lab.id
}

resource "aws_vpc_security_group_ingress_rule" "http_a" {
  security_group_id = aws_security_group.sga.id
  cidr_ipv4         = var.restrict_sga_http ? local.home_cidr : "0.0.0.0/0"
  ip_protocol       = "tcp"
  from_port         = 80
  to_port           = 80
}

resource "aws_vpc_security_group_ingress_rule" "http_b_public" {
  count             = var.restrict_sgb_http ? 0 : 1
  security_group_id = aws_security_group.sgb.id
  cidr_ipv4         = "0.0.0.0/0"
  ip_protocol       = "tcp"
  from_port         = 80
  to_port           = 80
}

resource "aws_vpc_security_group_ingress_rule" "http_b_from_a" {
  count                        = var.restrict_sgb_http ? 1 : 0
  security_group_id            = aws_security_group.sgb.id
  referenced_security_group_id = aws_security_group.sga.id
  ip_protocol                  = "tcp"
  from_port                    = 80
  to_port                      = 80
}

resource "aws_vpc_security_group_ingress_rule" "ssh" {
  for_each = {
    a = aws_security_group.sga.id
    b = aws_security_group.sgb.id
  }

  security_group_id = each.value
  cidr_ipv4         = local.home_cidr
  ip_protocol       = "tcp"
  from_port         = 22
  to_port           = 22
}

resource "aws_vpc_security_group_ingress_rule" "icmp_b_from_a" {
  security_group_id            = aws_security_group.sgb.id
  referenced_security_group_id = aws_security_group.sga.id
  ip_protocol                  = "icmp"
  from_port                    = -1
  to_port                      = -1
}

resource "aws_vpc_security_group_ingress_rule" "icmp_a_from_b" {
  count                        = var.bidirectional_icmp ? 1 : 0
  security_group_id            = aws_security_group.sga.id
  referenced_security_group_id = aws_security_group.sgb.id
  ip_protocol                  = "icmp"
  from_port                    = -1
  to_port                      = -1
}

resource "aws_vpc_security_group_egress_rule" "outbound" {
  for_each = {
    a = aws_security_group.sga.id
    b = aws_security_group.sgb.id
  }

  security_group_id = each.value
  cidr_ipv4         = "0.0.0.0/0"
  ip_protocol       = "-1"
}
