# VPC Module
module "vpc" {
  source = "../../modules/vpc"

  environment          = var.environment
  vpc_cidr             = var.vpc_cidr
  availability_zones   = var.availability_zones
  public_subnet_cidrs  = var.public_subnet_cidrs
  private_subnet_cidrs = var.private_subnet_cidrs
  enable_nat_gateway   = var.enable_nat_gateway
  single_nat_gateway   = var.single_nat_gateway
  enable_dns_hostnames = true
  enable_dns_support   = true

  tags = {
    CostCenter = "Staging"
  }
}

# Security Group for Public EC2
module "security_group_public_ec2" {
  source = "../../modules/security-group"

  environment = var.environment
  vpc_id      = module.vpc.vpc_id
  name_prefix = "public-ec2"
  description = "Security group for public EC2 instances in staging environment"

  enable_ssh   = true
  enable_http  = true
  enable_https = true

  allowed_ssh_cidrs   = var.allowed_ssh_cidrs
  allowed_http_cidrs  = ["0.0.0.0/0"]
  allowed_https_cidrs = ["0.0.0.0/0"]

  tags = {
    Purpose = "Public EC2 Access"
  }
}

# EC2 Instance - Web Server
module "web_server" {
  count  = var.create_ec2_instances ? 1 : 0
  source = "../../modules/ec2"

  environment                 = var.environment
  instance_name               = "web-server"
  instance_type               = var.ec2_instance_type
  subnet_id                   = module.vpc.public_subnet_ids[0]
  vpc_security_group_ids      = [module.security_group_public_ec2.security_group_id]
  key_name                    = var.ec2_key_name
  associate_public_ip_address = true
  root_volume_size            = 30
  enable_monitoring           = true


  user_data = <<-EOF
    #!/bin/bash
    yum update -y
    yum install -y httpd
    systemctl start httpd
    systemctl enable httpd
    
    cat > /var/www/html/index.html <<'HTML'
    <!DOCTYPE html>
    <html>
    <head>
        <title>Staging Web Server</title>
        <style>
            body { font-family: Arial; margin: 40px; background: #fff3cd; }
            .container { background: white; padding: 20px; border-radius: 8px; }
            h1 { color: #856404; }
            .info { background: #fff3cd; padding: 10px; border-radius: 4px; margin: 10px 0; }
        </style>
    </head>
    <body>
        <div class="container">
            <h1>⚠️ Staging Web Server</h1>
            <div class="info">
                <strong>Hostname:</strong> $(hostname)<br>
                <strong>Environment:</strong> Staging<br>
                <strong>IP Address:</strong> $(hostname -I | awk '{print $1}')<br>
                <strong>Date:</strong> $(date)
            </div>
            <p>VPC Best Practice - Staging Environment</p>
        </div>
    </body>
    </html>
HTML
  EOF

  tags = {
    Application = "WebServer"
    Tier        = "Public"
  }
}
