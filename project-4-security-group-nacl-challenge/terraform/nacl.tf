resource "aws_network_acl" "public" {
  for_each = {
    a = aws_subnet.public_a.id
    b = aws_subnet.public_b.id
  }

  vpc_id     = aws_vpc.lab.id
  subnet_ids = [each.value]

  tags = {
    Name = "lab4-nacl-${each.key}"
  }
}

resource "aws_network_acl_rule" "allow_inbound" {
  for_each       = aws_network_acl.public
  network_acl_id = each.value.id
  rule_number    = 100
  egress         = false
  protocol       = "-1"
  rule_action    = "allow"
  cidr_block     = "0.0.0.0/0"
}

resource "aws_network_acl_rule" "allow_outbound" {
  for_each       = aws_network_acl.public
  network_acl_id = each.value.id
  rule_number    = 100
  egress         = true
  protocol       = "-1"
  rule_action    = "allow"
  cidr_block     = "0.0.0.0/0"
}

resource "aws_network_acl_rule" "deny_home_a" {
  count          = var.deny_home ? 1 : 0
  network_acl_id = aws_network_acl.public["a"].id
  rule_number    = 50
  egress         = false
  protocol       = "-1"
  rule_action    = "deny"
  cidr_block     = local.home_cidr
}
