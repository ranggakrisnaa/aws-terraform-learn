# AWS VPC Best Practice with Terraform

Project ini berisi konfigurasi Terraform untuk membuat VPC dengan best practice untuk EC2 public instances dengan multi-environment (dev, staging, production).

## Struktur Project

```
.
├── modules/
│   ├── vpc/              # VPC module dengan subnet, IGW, NAT Gateway
│   └── security-group/   # Security group module untuk EC2
├── environments/
│   ├── dev/             # Development environment
│   ├── staging/         # Staging environment
│   └── prod/            # Production environment
└── README.md
```

## Best Practices yang Diterapkan

1. **Multi-AZ Deployment**: Subnet didistribusikan di multiple Availability Zones untuk high availability
2. **Public & Private Subnets**: Pemisahan subnet public dan private untuk security
3. **NAT Gateway**: Untuk akses internet dari private subnet (opsional)
4. **Security Groups**: Proper ingress/egress rules dengan least privilege
5. **Tagging**: Comprehensive tagging untuk resource management
6. **Environment Separation**: Isolated configuration per environment
7. **Modular Design**: Reusable modules untuk maintainability

## Cara Penggunaan

### Prerequisites

- Terraform >= 1.0
- AWS CLI configured
- AWS credentials

### Deploy ke Environment

#### Development

```bash
cd environments/dev
terraform init
terraform plan
terraform apply
```

#### Staging

```bash
cd environments/staging
terraform init
terraform plan
terraform apply
```

#### Production

```bash
cd environments/prod
terraform init
terraform plan
terraform apply
```

## VPC Architecture

- **Dev**: 10.0.0.0/16
  - Public Subnets: 10.0.1.0/24, 10.0.2.0/24
  - Private Subnets: 10.0.10.0/24, 10.0.11.0/24

- **Staging**: 10.1.0.0/16
  - Public Subnets: 10.1.1.0/24, 10.1.2.0/24
  - Private Subnets: 10.1.10.0/24, 10.1.11.0/24

- **Production**: 10.2.0.0/16
  - Public Subnets: 10.2.1.0/24, 10.2.2.0/24
  - Private Subnets: 10.2.10.0/24, 10.2.11.0/24

## Security

- Security groups mengikuti principle of least privilege
- Akses SSH dibatasi ke IP tertentu (update di variables)
- HTTPS untuk web traffic
- Outbound traffic controlled

## Clean Up

```bash
cd environments/[env]
terraform destroy
```
