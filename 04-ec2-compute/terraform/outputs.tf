output "instance_id" {
  description = "EC2 instance identifier"
  value       = aws_instance.app.id
}

output "instance_type" {
  description = "Configured EC2 instance type"
  value       = aws_instance.app.instance_type
}

output "private_ip" {
  description = "EC2 private IP address"
  value       = aws_instance.app.private_ip
}

output "vpc_id" {
  description = "VPC identifier"
  value       = aws_vpc.main.id
}

output "security_group_id" {
  description = "EC2 security group identifier"
  value       = aws_security_group.ec2.id
}
