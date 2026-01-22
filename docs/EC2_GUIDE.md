# EC2 Quick Start Guide

## Persiapan

### 1. Buat EC2 Key Pair (untuk SSH access)

```bash
# Buat key pair di AWS Console atau via CLI
aws ec2 create-key-pair \
  --key-name my-dev-key \
  --query 'KeyMaterial' \
  --output text > ~/.ssh/my-dev-key.pem

# Set permission
chmod 400 ~/.ssh/my-dev-key.pem
```

### 2. Update Configuration

Edit `terraform.tfvars`:

```hcl
# Development
ec2_key_name         = "my-dev-key"
ec2_instance_type    = "t3.micro"
create_ec2_instances = true
allowed_ssh_cidrs    = ["YOUR_IP/32"]  # Ganti dengan IP Anda
```

## Deploy EC2 Instance

### Development (1 Instance)

```bash
cd environments/dev

# Edit terraform.tfvars
cp terraform.tfvars.example terraform.tfvars
# Update: ec2_key_name, allowed_ssh_cidrs

# Deploy
terraform init
terraform plan
terraform apply

# Get outputs
terraform output web_server_public_ip
terraform output web_server_url
```

### Staging (1 Instance)

```bash
cd environments/staging
cp terraform.tfvars.example terraform.tfvars
# Update values

terraform init
terraform apply
```

### Production (2 Instances - High Availability)

```bash
cd environments/prod
cp terraform.tfvars.example terraform.tfvars
# Update: WAJIB isi allowed_ssh_cidrs dengan IP spesifik!

terraform init
terraform apply
```

## Akses EC2 Instance

### Via SSH

```bash
# Get public IP
PUBLIC_IP=$(cd environments/dev && terraform output -raw web_server_public_ip)

# SSH ke instance
ssh -i ~/.ssh/my-dev-key.pem ec2-user@$PUBLIC_IP
```

### Via Web Browser

```bash
# Get URL
WEB_URL=$(cd environments/dev && terraform output -raw web_server_url)

# Buka di browser
echo $WEB_URL
# atau
curl $WEB_URL
```

## EC2 Instance Specs

### Development

- **Count:** 1 instance
- **Type:** t3.micro (2 vCPU, 1GB RAM)
- **Storage:** 20GB gp3
- **Monitoring:** Basic
- **Location:** Public subnet AZ-a
- **Auto-installed:** Apache web server

### Staging

- **Count:** 1 instance
- **Type:** t3.small (2 vCPU, 2GB RAM)
- **Storage:** 30GB gp3
- **Monitoring:** Detailed (CloudWatch)
- **Location:** Public subnet AZ-a

### Production

- **Count:** 2 instances (HA)
- **Type:** t3.medium (2 vCPU, 4GB RAM)
- **Storage:** 50GB gp3
- **Monitoring:** Detailed (CloudWatch)
- **Location:** Public subnets AZ-a & AZ-b
- **Security:** IMDSv2 enforced, encrypted volumes

## User Data Script

Setiap instance otomatis install:

- ✅ Latest system updates
- ✅ Apache HTTP Server (httpd)
- ✅ Custom web page dengan info instance
- ✅ Auto-start pada boot

## Testing

### Test Web Server

```bash
# Get IP dari output
terraform output web_server_public_ip

# Test HTTP
curl http://INSTANCE_PUBLIC_IP

# Test dari browser
# Buka: http://INSTANCE_PUBLIC_IP
```

### Test SSH Access

```bash
ssh -i ~/.ssh/your-key.pem ec2-user@INSTANCE_PUBLIC_IP

# Check Apache status
sudo systemctl status httpd

# Check instance metadata
curl http://169.254.169.254/latest/meta-data/instance-id
```

## Cost Estimation

### Development

- 1x t3.micro: ~$7.50/month
- 20GB gp3: ~$1.60/month
- Data transfer: ~$1/month
- **Total: ~$10/month**

### Staging

- 1x t3.small: ~$15/month
- 30GB gp3: ~$2.40/month
- CloudWatch: ~$3/month
- **Total: ~$20/month**

### Production

- 2x t3.medium: ~$60/month
- 100GB gp3 total: ~$8/month
- CloudWatch: ~$10/month
- **Total: ~$78/month**

## Security Features

✅ **IMDSv2 Enforced** - Mencegah SSRF attacks  
✅ **Encrypted Root Volumes** - Data at rest encryption  
✅ **Security Groups** - Controlled ingress/egress  
✅ **SSH Key-based Auth** - No password authentication  
✅ **CloudWatch Monitoring** - Instance metrics & logs

## Troubleshooting

### Cannot SSH to instance

```bash
# Check security group
aws ec2 describe-security-groups --group-ids sg-xxx

# Check IP di allowed_ssh_cidrs
curl ifconfig.me

# Check key permission
ls -l ~/.ssh/your-key.pem  # Should be -r--------
```

### Web server tidak respond

```bash
# SSH ke instance
ssh -i ~/.ssh/your-key.pem ec2-user@IP

# Check Apache status
sudo systemctl status httpd

# Check logs
sudo tail -f /var/log/httpd/error_log

# Restart Apache
sudo systemctl restart httpd
```

### Instance tidak dapat access internet

```bash
# Check route table
aws ec2 describe-route-tables --filters "Name=vpc-id,Values=vpc-xxx"

# Check Internet Gateway
terraform output internet_gateway_id
```

## Cleanup

```bash
cd environments/dev
terraform destroy

# Atau gunakan script
./destroy.sh dev
```

## Next Steps

1. **Add Load Balancer** - Distribute traffic ke multiple instances
2. **Auto Scaling** - Scale instances berdasarkan load
3. **RDS Database** - Add database di private subnet
4. **CloudWatch Alarms** - Setup alerts untuk monitoring
5. **Backup Strategy** - AWS Backup atau AMI snapshots
