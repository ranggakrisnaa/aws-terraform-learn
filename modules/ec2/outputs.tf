output "instance_id" {
  description = "ID of the EC2 instance"
  value       = aws_instance.main.id
}

output "instance_public_ip" {
  description = "Public IP address of the instance"
  value       = aws_instance.main.public_ip
}

output "instance_private_ip" {
  description = "Private IP address of the instance"
  value       = aws_instance.main.private_ip
}

output "instance_public_dns" {
  description = "Public DNS name of the instance"
  value       = aws_instance.main.public_dns
}

output "instance_state" {
  description = "State of the instance"
  value       = aws_instance.main.instance_state
}

output "instance_arn" {
  description = "ARN of the instance"
  value       = aws_instance.main.arn
}
