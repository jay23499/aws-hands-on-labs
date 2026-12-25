data "aws_ami" "linux" {
  most_recent = true
  owners      = ["amazon"]

  filter {
    name   = "name"
    values = ["al2023-ami-2023.*-x86_64"]
  }

  filter {
    name   = "virtualization-type"
    values = ["hvm"]
  }
}

resource "aws_instance" "website" {
  for_each = local.targets

  ami                         = data.aws_ami.linux.id
  instance_type               = "t2.micro"
  subnet_id                   = aws_subnet.public[each.key].id
  vpc_security_group_ids      = [aws_security_group.web.id]
  iam_instance_profile        = aws_iam_instance_profile.web.name
  associate_public_ip_address = true
  user_data_replace_on_change = true

  user_data = templatefile(
    "${path.module}/../scripts/user-data.sh.tftpl",
    {
      bucket = aws_s3_bucket.assets.bucket
      color  = each.key
    }
  )

  metadata_options {
    http_tokens = "required"
  }

  root_block_device {
    encrypted   = true
    volume_type = "gp3"
  }

  tags = {
    Name      = "portfolio-arr-${each.key}"
    Project   = "Advanced-Request-Routing"
    ManagedBy = "Terraform"
  }

  depends_on = [
    aws_s3_object.website,
    aws_iam_role_policy.assets,
    aws_route_table_association.public
  ]
}
