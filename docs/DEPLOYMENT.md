# Deployment Guide

## Prerequisites

1. **Install Terraform**

   ```bash
   # Download from https://www.terraform.io/downloads
   terraform version
   ```

2. **Configure AWS CLI**

   ```bash
   aws configure
   # Enter your AWS Access Key ID
   # Enter your AWS Secret Access Key
   # Default region: ap-southeast-1
   # Default output format: json
   ```

3. **Verify AWS Credentials**
   ```bash
   aws sts get-caller-identity
   ```

## Deployment Steps

### Option 1: Using Deploy Script (Recommended)

1. **Prepare tfvars file**

   ```bash
   cd environments/dev  # or staging/prod
   cp terraform.tfvars.example terraform.tfvars
   # Edit terraform.tfvars dengan nilai yang sesuai
   ```

2. **Deploy**
   ```bash
   # From project root
   chmod +x deploy.sh
   ./deploy.sh dev     # or staging/prod
   ```

### Option 2: Manual Deployment

1. **Navigate to environment**

   ```bash
   cd environments/dev  # or staging/prod
   ```

2. **Prepare tfvars**

   ```bash
   cp terraform.tfvars.example terraform.tfvars
   # Edit terraform.tfvars
   ```

3. **Initialize Terraform**

   ```bash
   terraform init
   ```

4. **Validate Configuration**

   ```bash
   terraform validate
   ```

5. **Plan Changes**

   ```bash
   terraform plan
   ```

6. **Apply Changes**

   ```bash
   terraform apply
   ```

7. **View Outputs**
   ```bash
   terraform output
   ```

## Post-Deployment

### View VPC Resources

```bash
# Get VPC ID
terraform output vpc_id

# Get subnet IDs
terraform output public_subnet_ids
terraform output private_subnet_ids

# Get security group ID
terraform output security_group_id
```

### Launch EC2 Instance

Setelah VPC dibuat, Anda bisa launch EC2 instance:

```bash
# Example menggunakan AWS CLI
aws ec2 run-instances \
  --image-id ami-xxxxxxxx \
  --instance-type t3.micro \
  --subnet-id $(terraform output -raw public_subnet_ids | jq -r '.[0]') \
  --security-group-ids $(terraform output -raw security_group_id) \
  --key-name your-key-pair \
  --associate-public-ip-address \
  --tag-specifications 'ResourceType=instance,Tags=[{Key=Name,Value=dev-web-server}]'
```

## Cost Estimation

### Development

- VPC: Free
- Subnets: Free
- Internet Gateway: Free
- NAT Gateway: **$0** (disabled by default)
- **Total: ~$0/month**

### Staging

- VPC: Free
- Subnets: Free
- Internet Gateway: Free
- NAT Gateway (1x): **~$32/month**
- Data Processing: ~$0.045/GB
- **Total: ~$32-50/month**

### Production

- VPC: Free
- Subnets: Free
- Internet Gateway: Free
- NAT Gateway (3x): **~$96/month**
- Data Processing: ~$0.045/GB
- **Total: ~$96-150/month**

## Security Best Practices

### 1. Update SSH Access

Jangan gunakan `0.0.0.0/0` untuk production!

```hcl
# terraform.tfvars
allowed_ssh_cidrs = ["203.0.113.0/32", "198.51.100.0/32"]
```

### 2. Enable Remote State (Production)

Edit `environments/prod/provider.tf`:

```hcl
backend "s3" {
  bucket         = "your-terraform-state-bucket"
  key            = "prod/vpc/terraform.tfstate"
  region         = "ap-southeast-1"
  encrypt        = true
  dynamodb_table = "terraform-state-lock"
}
```

### 3. Enable VPC Flow Logs

Already enabled by default! Check CloudWatch Logs:

```bash
aws logs describe-log-groups --log-group-name-prefix /aws/vpc/
```

## Troubleshooting

### Error: No credentials found

```bash
aws configure
# atau
export AWS_ACCESS_KEY_ID="xxx"
export AWS_SECRET_ACCESS_KEY="xxx"
```

### Error: NAT Gateway creation failed

NAT Gateway membutuhkan waktu beberapa menit untuk ready. Tunggu dan coba lagi.

### Error: Too many VPCs

AWS limit default adalah 5 VPC per region. Hapus VPC yang tidak terpakai atau request limit increase.

## Cleanup

### Destroy Resources

```bash
# Using script
chmod +x destroy.sh
./destroy.sh dev  # or staging/prod

# Manual
cd environments/dev
terraform destroy
```

**Warning:** Ini akan menghapus semua resources secara permanen!

## Next Steps

1. **Add EC2 Module**: Buat module untuk EC2 instances
2. **Add ALB Module**: Tambahkan Application Load Balancer
3. **Add RDS Module**: Setup database di private subnet
4. **Add Monitoring**: CloudWatch dashboards dan alarms
5. **Add Backup**: AWS Backup untuk disaster recovery
