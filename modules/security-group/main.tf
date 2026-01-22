resource "aws_security_group" "main" {
  name_prefix = "${var.environment}-${var.name_prefix}-"
  description = var.description
  vpc_id      = var.vpc_id

  tags = merge(
    {
      Name        = "${var.environment}-${var.name_prefix}-sg"
      Environment = var.environment
    },
    var.tags
  )

  lifecycle {
    create_before_destroy = true
  }
}

# SSH Access
resource "aws_vpc_security_group_ingress_rule" "ssh" {
  # Count usage for conditional resource creation
  count             = var.enable_ssh && length(var.allowed_ssh_cidrs) > 0 ? length(var.allowed_ssh_cidrs) : 0
  security_group_id = aws_security_group.main.id
  description       = "SSH access from ${var.allowed_ssh_cidrs[count.index]}"

  cidr_ipv4   = var.allowed_ssh_cidrs[count.index]
  from_port   = 22
  to_port     = 22
  ip_protocol = "tcp"

  tags = {
    Name = "SSH from ${var.allowed_ssh_cidrs[count.index]}"
  }
}

# HTTP Access
resource "aws_vpc_security_group_ingress_rule" "http" {
  # Count usage for conditional resource creation
  count             = var.enable_http ? length(var.allowed_http_cidrs) : 0
  security_group_id = aws_security_group.main.id
  description       = "HTTP access from ${var.allowed_http_cidrs[count.index]}"

  cidr_ipv4   = var.allowed_http_cidrs[count.index]
  from_port   = 80
  to_port     = 80
  ip_protocol = "tcp"

  tags = {
    Name = "HTTP from ${var.allowed_http_cidrs[count.index]}"
  }
}

# HTTPS Access
resource "aws_vpc_security_group_ingress_rule" "https" {
  # Count usage for conditional resource creation
  count             = var.enable_https ? length(var.allowed_https_cidrs) : 0
  security_group_id = aws_security_group.main.id
  description       = "HTTPS access from ${var.allowed_https_cidrs[count.index]}"

  cidr_ipv4   = var.allowed_https_cidrs[count.index]
  from_port   = 443
  to_port     = 443
  ip_protocol = "tcp"

  tags = {
    Name = "HTTPS from ${var.allowed_https_cidrs[count.index]}"
  }
}

# Custom Ingress Rules
resource "aws_vpc_security_group_ingress_rule" "custom" {
  count             = length(var.custom_ingress_rules)
  security_group_id = aws_security_group.main.id
  description       = var.custom_ingress_rules[count.index].description

  cidr_ipv4   = var.custom_ingress_rules[count.index].cidr_blocks[0]
  from_port   = var.custom_ingress_rules[count.index].from_port
  to_port     = var.custom_ingress_rules[count.index].to_port
  ip_protocol = var.custom_ingress_rules[count.index].protocol

  tags = {
    Name = var.custom_ingress_rules[count.index].description
  }
}

# Egress - Allow all outbound traffic
resource "aws_vpc_security_group_egress_rule" "all" {
  security_group_id = aws_security_group.main.id
  description       = "Allow all outbound traffic"

  cidr_ipv4   = "0.0.0.0/0"
  ip_protocol = "-1"

  tags = {
    Name = "Allow all outbound"
  }
}
