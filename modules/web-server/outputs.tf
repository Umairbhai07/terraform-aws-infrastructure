output "instance_id" {
  description = "EC2 instance ID (use it with `aws ssm start-session --target`)."
  value       = aws_instance.web.id
}

output "public_ip" {
  description = "Public IPv4 address."
  value       = aws_instance.web.public_ip
}

output "url" {
  description = "HTTP URL of the app."
  value       = "http://${aws_instance.web.public_dns}"
}

output "security_group_id" {
  description = "ID of the web security group."
  value       = aws_security_group.web.id
}
