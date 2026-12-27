resource "aws_instance" "server_a" {
  ami                         = "ami-00000000000000000"
  instance_type               = "t3.micro"
  subnet_id                   = aws_subnet.public_a.id
  vpc_security_group_ids      = [aws_security_group.sga.id]
  associate_public_ip_address = true

  user_data = "#!/bin/bash\ndnf install -y httpd\nsystemctl enable --now httpd"

  metadata_options {
    http_tokens = "required"
  }

  root_block_device {
    encrypted   = true
    volume_type = "gp3"
  }

  tags = {
    Name = "lab4-server-a"
  }
}

resource "aws_instance" "server_b" {
  ami                         = "ami-00000000000000000"
  instance_type               = "t3.micro"
  subnet_id                   = aws_subnet.public_b.id
  vpc_security_group_ids      = [aws_security_group.sgb.id]
  associate_public_ip_address = true

  user_data = "#!/bin/bash\ndnf install -y httpd\nsystemctl enable --now httpd"

  metadata_options {
    http_tokens = "required"
  }

  root_block_device {
    encrypted   = true
    volume_type = "gp3"
  }

  tags = {
    Name = "lab4-server-b"
  }
}
