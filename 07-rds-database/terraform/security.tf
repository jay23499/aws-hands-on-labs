resource "aws_security_group" "application" {
  name        = "portfolio-rds-app-sg"
  description = "Application security group"
  vpc_id      = aws_vpc.main.id
}

resource "aws_security_group" "database" {
  name        = "portfolio-rds-db-sg"
  description = "Private MySQL database security group"
  vpc_id      = aws_vpc.main.id
}

resource "aws_vpc_security_group_ingress_rule" "mysql" {
  security_group_id            = aws_security_group.database.id
  referenced_security_group_id = aws_security_group.application.id

  from_port   = 3306
  to_port     = 3306
  ip_protocol = "tcp"
}

resource "aws_vpc_security_group_egress_rule" "application_mysql" {
  security_group_id            = aws_security_group.application.id
  referenced_security_group_id = aws_security_group.database.id

  from_port   = 3306
  to_port     = 3306
  ip_protocol = "tcp"
}
