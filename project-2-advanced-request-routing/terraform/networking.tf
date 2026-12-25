locals {
  targets = {
    red = {
      az            = "us-east-1a"
      cidr          = "10.90.1.0/24"
      host_priority = 1
      path_priority = 11
    }
    blue = {
      az            = "us-east-1b"
      cidr          = "10.90.2.0/24"
      host_priority = 2
      path_priority = 12
    }
  }
}

resource "aws_vpc" "main" {
  cidr_block           = "10.90.0.0/16"
  enable_dns_support   = true
  enable_dns_hostnames = true

  tags = {
    Name = "portfolio-arr-vpc"
  }
}

resource "aws_subnet" "public" {
  for_each = local.targets

  vpc_id                  = aws_vpc.main.id
  cidr_block              = each.value.cidr
  availability_zone       = each.value.az
  map_public_ip_on_launch = false

  tags = {
    Name = "portfolio-arr-${each.key}"
  }
}

resource "aws_internet_gateway" "main" {
  vpc_id = aws_vpc.main.id
}

resource "aws_route_table" "public" {
  vpc_id = aws_vpc.main.id

  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.main.id
  }
}

resource "aws_route_table_association" "public" {
  for_each = aws_subnet.public

  subnet_id      = each.value.id
  route_table_id = aws_route_table.public.id
}
