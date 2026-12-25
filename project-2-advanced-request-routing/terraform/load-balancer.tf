resource "aws_lb" "main" {
  name               = "portfolio-arr-alb"
  internal           = false
  load_balancer_type = "application"
  security_groups    = [aws_security_group.alb.id]
  subnets            = [for subnet in aws_subnet.public : subnet.id]
}

resource "aws_lb_target_group" "website" {
  for_each = local.targets

  name        = "portfolio-arr-${each.key}"
  port        = 80
  protocol    = "HTTP"
  target_type = "instance"
  vpc_id      = aws_vpc.main.id

  health_check {
    enabled             = true
    path                = "/${each.key}/index.html"
    matcher             = "200"
    interval            = 30
    timeout             = 5
    healthy_threshold   = 2
    unhealthy_threshold = 2
  }
}

resource "aws_lb_target_group_attachment" "website" {
  for_each = local.targets

  target_group_arn = aws_lb_target_group.website[each.key].arn
  target_id        = aws_instance.website[each.key].id
  port             = 80
}

resource "aws_lb_listener" "http" {
  load_balancer_arn = aws_lb.main.arn
  port              = 80
  protocol          = "HTTP"

  default_action {
    type = "fixed-response"

    fixed_response {
      content_type = "text/plain"
      message_body = "No matching routing rule"
      status_code  = "404"
    }
  }
}

resource "aws_lb_listener_rule" "path" {
  for_each = local.targets

  listener_arn = aws_lb_listener.http.arn
  priority     = each.value.path_priority

  action {
    type             = "forward"
    target_group_arn = aws_lb_target_group.website[each.key].arn
  }

  condition {
    path_pattern {
      values = ["/${each.key}", "/${each.key}/*"]
    }
  }
}

resource "aws_lb_listener_rule" "host" {
  for_each = local.targets

  listener_arn = aws_lb_listener.http.arn
  priority     = each.value.host_priority

  action {
    type             = "forward"
    target_group_arn = aws_lb_target_group.website[each.key].arn
  }

  condition {
    host_header {
      values = ["${each.key}.${var.domain_name}"]
    }
  }
}
