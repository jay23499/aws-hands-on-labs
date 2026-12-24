resource "aws_launch_template" "app" {
  name_prefix   = "portfolio-app-"
  image_id      = "ami-00000000000000000"
  instance_type = "t3.micro"

  network_interfaces {
    associate_public_ip_address = false
    security_groups = [
      aws_security_group.app.id
    ]
  }

  metadata_options {
    http_endpoint               = "enabled"
    http_tokens                 = "required"
    http_put_response_hop_limit = 1
  }

  tag_specifications {
    resource_type = "instance"

    tags = {
      Name    = "portfolio-app-server"
      Project = "aws-hands-on-labs"
    }
  }
}
