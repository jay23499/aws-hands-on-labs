resource "aws_security_group" "ec2" {
  name        = "portfolio-ec2-sg"
  description = "Isolated EC2 security group"
  vpc_id      = aws_vpc.main.id

  ingress = []
  egress  = []

  tags = {
    Name    = "portfolio-ec2-sg"
    Project = "aws-hands-on-labs"
  }
}
