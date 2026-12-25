variable "domain_name" {
  description = "Domain used for host-based routing"
  type        = string
  default     = "example.test"
}

variable "hosted_zone_id" {
  description = "Existing Route 53 hosted zone ID"
  type        = string
  default     = null
}

resource "aws_route53_record" "alias" {
  for_each = var.hosted_zone_id == null ? toset([]) : toset([
    var.domain_name,
    "red.${var.domain_name}",
    "blue.${var.domain_name}"
  ])

  zone_id = var.hosted_zone_id
  name    = each.value
  type    = "A"

  alias {
    name                   = aws_lb.main.dns_name
    zone_id                = aws_lb.main.zone_id
    evaluate_target_health = true
  }
}
