variable "aws_region" {
  description = "AWS Region"
  type        = string
  default     = "ap-southeast-1"
}

variable "environment" {
  description = "Environment name"
  type        = string
  default     = "dev"
}

variable "vpc_cidr" {
  description = "CIDR block for VPC"
  type        = string
  default     = "10.0.0.0/16"
}

variable "availability_zones" {
  description = "List of availability zones"
  type        = list(string)
  default     = ["ap-southeast-1a", "ap-southeast-1b"]
}

variable "public_subnet_cidrs" {
  description = "CIDR blocks for public subnets (auto-calculated jika kosong)"
  type        = list(string)
  default     = [] # Auto-calculated: 10.0.1.0/24, 10.0.2.0/24
}

variable "private_subnet_cidrs" {
  description = "CIDR blocks for private subnets (auto-calculated jika kosong)"
  type        = list(string)
  default     = [] # Auto-calculated: 10.0.10.0/24, 10.0.11.0/24
}

variable "enable_nat_gateway" {
  description = "Enable NAT Gateway (set false untuk save cost di dev)"
  type        = bool
  default     = false
}

variable "single_nat_gateway" {
  description = "Use single NAT Gateway"
  type        = bool
  default     = true
}

variable "allowed_ssh_cidrs" {
  description = "CIDR blocks allowed to SSH (update dengan IP kantor/rumah)"
  type        = list(string)
  default     = ["0.0.0.0/0"] # SECURITY WARNING: Ganti dengan IP spesifik!
}

variable "ec2_key_name" {
  description = "EC2 key pair name for SSH access"
  type        = string
  default     = "" # Update dengan key pair name Anda
}

variable "ec2_instance_type" {
  description = "EC2 instance type"
  type        = string
  default     = "t3.micro"
}

variable "create_ec2_instances" {
  description = "Create EC2 instances for testing"
  type        = bool
  default     = true
}
