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

output "availability_zones" {
  description = "Availability zones used"
  value       = module.vpc.availability_zones
}

output "web_server_ids" {
  description = "Web Server Instance IDs"
  value       = var.create_ec2_instances ? module.web_server[*].instance_id : []
}

output "web_server_public_ips" {
  description = "Web Server Public IPs"
  value       = var.create_ec2_instances ? module.web_server[*].instance_public_ip : []
}

output "web_server_urls" {
  description = "Web Server URLs"
  value       = var.create_ec2_instances ? [for instance in module.web_server : "http://${instance.instance_public_ip}"] : []
}
