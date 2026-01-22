output "vpc_id" {
  description = "VPC ID"
  value       = module.vpc.vpc_id
}

output "vpc_cidr" {
  description = "VPC CIDR block"
  value       = module.vpc.vpc_cidr
}

output "public_subnet_ids" {
  description = "Public subnet IDs"
  value       = module.vpc.public_subnet_ids
}

output "private_subnet_ids" {
  description = "Private subnet IDs"
  value       = module.vpc.private_subnet_ids
}

output "security_group_id" {
  description = "Security Group ID for public EC2"
  value       = module.security_group_public_ec2.security_group_id
}

output "internet_gateway_id" {
  description = "Internet Gateway ID"
  value       = module.vpc.internet_gateway_id
}

output "nat_gateway_ids" {
  description = "NAT Gateway IDs"
  value       = module.vpc.nat_gateway_ids
}

output "web_server_id" {
  description = "Web Server Instance ID"
  value       = var.create_ec2_instances ? module.web_server[0].instance_id : null
}

output "web_server_public_ip" {
  description = "Web Server Public IP"
  value       = var.create_ec2_instances ? module.web_server[0].instance_public_ip : null
}

output "web_server_public_dns" {
  description = "Web Server Public DNS"
  value       = var.create_ec2_instances ? module.web_server[0].instance_public_dns : null
}

output "web_server_url" {
  description = "Web Server URL"
  value       = var.create_ec2_instances ? "http://${module.web_server[0].instance_public_ip}" : null
}
