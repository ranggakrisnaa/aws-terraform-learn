# AWS VPC Architecture - Dokumentasi Presentasi

## 📊 Cara Menggunakan Diagram

### 1. Buka Diagram Excalidraw

1. Buka https://excalidraw.com
2. Klik **Open** atau **Ctrl+O**
3. Pilih file `VPC-Architecture-Diagram.excalidraw`
4. Edit sesuai kebutuhan

### 2. Export ke Format Lain

- **PNG/SVG**: File → Export Image
- **PDF**: Export as PNG → Convert to PDF
- **Embed**: Copy link untuk share online

## 🎯 Penjelasan Arsitektur

### Overview

Infrastructure ini adalah **VPC best practice** untuk development environment dengan fokus pada:

- **High Availability** (Multi-AZ)
- **Security** (Public/Private subnet separation)
- **Cost Optimization** (No NAT Gateway di dev)
- **SSL/TLS** (Free HTTPS dengan Let's Encrypt)

---

## 📋 Komponen Utama

### 1. **VPC (Virtual Private Cloud)**

- **CIDR**: 10.0.0.0/16
- **Region**: ap-southeast-1 (Singapore)
- **DNS**: Enabled (hostname & support)
- **Tenancy**: Default

```
65,536 IP addresses available
Isolated network environment
```

### 2. **Availability Zones (AZ)**

#### **AZ-A: ap-southeast-1a**

- Public Subnet: 10.0.1.0/24 (256 IPs)
- Private Subnet: 10.0.10.0/24 (256 IPs)
- Host EC2 instance

#### **AZ-B: ap-southeast-1b**

- Public Subnet: 10.0.2.0/24 (256 IPs)
- Private Subnet: 10.0.11.0/24 (256 IPs)
- Ready for scaling

**Benefit**: Jika 1 AZ down, services masih bisa pindah ke AZ lain

---

### 3. **Subnets**

#### **Public Subnets** (Orange)

- **Purpose**: Resources yang butuh internet access
- **Features**:
  - Auto-assign public IP
  - Route ke Internet Gateway
  - Untuk web servers, load balancers
- **Use Case**: EC2 web server kami

#### **Private Subnets** (Purple)

- **Purpose**: Resources yang tidak perlu public internet
- **Features**:
  - No public IP
  - No direct internet access
  - More secure
- **Use Case**: Databases, internal services

---

### 4. **Internet Gateway (IGW)**

- **Function**: Pintu gerbang ke internet
- **Features**:
  - Fully managed by AWS
  - Horizontally scaled
  - Redundant & highly available
- **Connection**: Attached to VPC

```
Public Subnet → IGW → Internet
```

---

### 5. **EC2 Instance (Web Server)**

#### **Specifications**

```yaml
Name: dev-web-server
Type: t3.micro
vCPU: 2
RAM: 1 GB
Storage: 30 GB (gp3, encrypted)
OS: Amazon Linux 2023
```

#### **Software Stack**

- **Web Server**: Nginx (lightweight, high performance)
- **SSL/TLS**: Let's Encrypt (auto-renewal)
- **Features**:
  - IMDSv2 enforced (security)
  - Encrypted EBS volume
  - CloudWatch monitoring

#### **Access**

- **HTTP**: Auto-redirect to HTTPS
- **HTTPS**: SSL certificate aktif
- **SSH**: Via key pair authentication

---

### 6. **Security Groups**

Seperti **firewall untuk EC2**:

#### **Inbound Rules (Traffic Masuk)**

```
Port 22  (SSH)   → 0.0.0.0/0  ⚠️ Ganti dengan IP spesifik!
Port 80  (HTTP)  → 0.0.0.0/0  ✅ Public web access
Port 443 (HTTPS) → 0.0.0.0/0  ✅ Secure web access
```

#### **Outbound Rules (Traffic Keluar)**

```
All Traffic → 0.0.0.0/0  ✅ Allow all outbound
```

**Security Best Practice**:

- Restrict SSH to specific IPs
- Use security group chaining
- Regular audit

---

### 7. **Route Tables**

#### **Public Route Table**

```
Destination       Target
10.0.0.0/16   →  local (VPC)
0.0.0.0/0     →  Internet Gateway
```

#### **Private Route Table**

```
Destination       Target
10.0.0.0/16   →  local (VPC)
# No internet route (isolated)
```

---

### 8. **VPC Flow Logs**

**Monitoring network traffic**:

- **Destination**: CloudWatch Logs
- **Traffic Type**: ALL (accept & reject)
- **Retention**: 7 days
- **Purpose**:
  - Security analysis
  - Troubleshooting
  - Compliance

**Sample Log**:

```
2 152858030381 eni-xxx 10.0.1.10 54.251.193.78 443 ACCEPT OK
```

---

### 9. **DNS & SSL**

#### **DuckDNS (Free Domain)**

- **Service**: Free dynamic DNS
- **Format**: `yourapp.duckdns.org`
- **Update**: Automatic via API
- **Cost**: $0/month

#### **Let's Encrypt SSL**

- **Provider**: Free SSL certificates
- **Validity**: 90 days (auto-renew)
- **Type**: Domain Validated (DV)
- **Encryption**: TLS 1.2/1.3
- **Cost**: $0/month

**Result**: `https://yourapp.duckdns.org` 🔒

---

## 💰 Cost Breakdown

### Development Environment

```
VPC:              $0/month  (Free)
Subnets:          $0/month  (Free)
Internet Gateway: $0/month  (Free)
Route Tables:     $0/month  (Free)
Security Groups:  $0/month  (Free)
EC2 t3.micro:     ~$7.50/month
EBS 30GB gp3:     ~$2.40/month
VPC Flow Logs:    ~$0.50/month
Domain (DuckDNS): $0/month  (Free)
SSL (Let's Enc.): $0/month  (Free)
---------------------------------
TOTAL:            ~$10.40/month
```

**Annual Cost**: ~$125/year

---

## 🔐 Security Features

### 1. **Network Level**

- ✅ VPC isolation
- ✅ Security Groups (stateful firewall)
- ✅ Public/Private subnet separation
- ✅ VPC Flow Logs monitoring

### 2. **Instance Level**

- ✅ IMDSv2 enforced (prevent SSRF)
- ✅ Encrypted EBS volumes
- ✅ SSH key-based authentication
- ✅ Regular system updates

### 3. **Application Level**

- ✅ SSL/TLS encryption (HTTPS)
- ✅ Nginx security headers
- ✅ Auto-redirect HTTP → HTTPS

### 4. **Monitoring**

- ✅ VPC Flow Logs
- ✅ CloudWatch Logs
- ✅ System metrics

---

## 🚀 Traffic Flow

### User Request (HTTPS)

```
1. User Browser
   ↓
2. DNS Query (DuckDNS)
   yourapp.duckdns.org → 13.229.203.116
   ↓
3. Internet
   ↓
4. Internet Gateway (IGW)
   ↓
5. Public Subnet Route Table
   ↓
6. Security Group (Port 443 check)
   ↓
7. EC2 Instance (Nginx)
   ↓
8. SSL Termination (Let's Encrypt)
   ↓
9. Serve HTML Content
   ↓
10. Response back to User
```

---

## 📈 Scalability Path

### Fase 1: Current (Single Instance)

```
1 EC2 in 1 AZ
~10 concurrent users
```

### Fase 2: High Availability

```
2 EC2 across 2 AZs
Application Load Balancer
~100 concurrent users
```

### Fase 3: Auto Scaling

```
Auto Scaling Group (2-10 instances)
RDS Multi-AZ database
ElastiCache for caching
~1000+ concurrent users
```

---

## 🛠️ Maintenance

### SSL Certificate

```bash
# Auto-renewal via cron
0 3 * * * certbot renew --quiet

# Manual renewal
sudo certbot renew --force-renewal
```

### System Updates

```bash
# Monthly security patches
sudo yum update -y
sudo systemctl restart nginx
```

### Monitoring

```bash
# Check VPC Flow Logs
aws logs tail /aws/vpc/dev-flow-logs --follow

# Check instance metrics
aws cloudwatch get-metric-statistics ...
```

---

## 📚 Terraform Components

### Modules Used

1. **VPC Module**: Network infrastructure
2. **Security Group Module**: Firewall rules
3. **EC2 Module**: Compute resources

### Environments

- `dev/`: Development (current)
- `staging/`: Staging (ready to deploy)
- `prod/`: Production (2 instances HA)

---

## 🎓 Best Practices Implemented

### ✅ Architecture

- Multi-AZ deployment
- Public/Private subnet separation
- Proper CIDR planning

### ✅ Security

- Security groups with least privilege
- IMDSv2 enforcement
- Encrypted storage
- VPC Flow Logs

### ✅ Cost Optimization

- No NAT Gateway in dev
- Right-sized instances (t3.micro)
- Free DNS & SSL

### ✅ Operations

- Infrastructure as Code (Terraform)
- Modular design
- Environment separation
- Automated SSL renewal

---

## 🔄 Disaster Recovery

### Backup Strategy

```
EC2: AMI snapshots (weekly)
EBS: Snapshots (daily)
Code: Git repository
Config: Terraform state
```

### Recovery Time

```
Instance failure: ~5 minutes (launch from AMI)
AZ failure: ~10 minutes (launch in other AZ)
Region failure: Manual DR to other region
```

---

## 📝 Frequently Asked Questions

### Q: Kenapa tidak pakai NAT Gateway?

**A**: Cost saving untuk dev. Private subnet tidak butuh internet di development.

### Q: Kenapa t3.micro?

**A**: Cukup untuk dev, hemat cost (~$7.50/month). Production pakai t3.medium.

### Q: Apakah SSL gratis selamanya?

**A**: Ya! Let's Encrypt gratis dan auto-renewal setiap 90 hari.

### Q: Bisa scaling horizontal?

**A**: Ya, tinggal tambah EC2 + ALB. Architecture sudah ready.

### Q: Bagaimana dengan database?

**A**: Bisa add RDS di private subnet untuk production.

---

## 🎯 Next Steps

1. **Add Database**: RDS MySQL di private subnet
2. **Load Balancer**: ALB untuk distribute traffic
3. **Auto Scaling**: Scale based on CPU/traffic
4. **CDN**: CloudFront untuk static assets
5. **Monitoring**: CloudWatch dashboard + alarms
6. **CI/CD**: GitHub Actions → Auto deploy

---

**Created with**: Terraform + AWS + Nginx + Let's Encrypt
**Environment**: Development
**Last Updated**: January 2026
