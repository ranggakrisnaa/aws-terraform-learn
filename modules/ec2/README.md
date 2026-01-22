# EC2 Module

Module untuk membuat EC2 instance dengan best practices.

## Features

- Auto-select latest Amazon Linux 2023 AMI
- IMDSv2 enforced untuk security
- Encrypted root volume
- Customizable instance type dan storage
- User data support
- Optional detailed monitoring

## Usage

```hcl
module "web_server" {
  source = "../../modules/ec2"

  environment                 = "dev"
  instance_name               = "web-server"
  instance_type               = "t3.micro"
  subnet_id                   = module.vpc.public_subnet_ids[0]
  vpc_security_group_ids      = [module.security_group.security_group_id]
  key_name                    = "my-keypair"
  associate_public_ip_address = true
  root_volume_size            = 20

  user_data = <<-EOF
    #!/bin/bash
    yum update -y
    yum install -y httpd
    systemctl start httpd
    systemctl enable httpd
    echo "<h1>Hello from $(hostname)</h1>" > /var/www/html/index.html
  EOF

  tags = {
    Application = "WebServer"
  }
}
```

## Inputs

| Name                        | Description                          | Type         | Default  |
| --------------------------- | ------------------------------------ | ------------ | -------- |
| environment                 | Environment name                     | string       | -        |
| instance_name               | Name of instance                     | string       | -        |
| instance_type               | EC2 instance type                    | string       | t3.micro |
| ami_id                      | Custom AMI ID (auto-detect if empty) | string       | ""       |
| subnet_id                   | Subnet ID                            | string       | -        |
| vpc_security_group_ids      | Security group IDs                   | list(string) | -        |
| key_name                    | SSH key pair name                    | string       | ""       |
| associate_public_ip_address | Assign public IP                     | bool         | true     |
| root_volume_size            | Root volume size (GB)                | number       | 20       |

## Outputs

| Name                | Description     |
| ------------------- | --------------- |
| instance_id         | Instance ID     |
| instance_public_ip  | Public IP       |
| instance_private_ip | Private IP      |
| instance_public_dns | Public DNS name |
