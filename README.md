# Multi-Tier Web App Deployment with Terraform on AWS

A beginner-friendly project that deploys a multi-tier web application 
on AWS using Terraform (Infrastructure as Code).

---

## What is this project?

This project provisions a fully working web application infrastructure 
on AWS using Terraform. Instead of clicking through the AWS Console, 
every resource is defined as code and deployed automatically.

---

## Architecture Overview
```
Internet
   │
   ▼
[Application Load Balancer] — public subnets (2 AZs)
   │
   ▼
[EC2 Auto Scaling Group] — private app subnets (2 AZs)
   │
   ▼
[RDS MySQL Database] — private DB subnets (2 AZs)
```

### AWS Resources Created
| Resource | Purpose |
|---|---|
| VPC | Isolated network for all resources |
| 2 Public Subnets | ALB lives here |
| 2 Private App Subnets | EC2 instances live here |
| 2 Private DB Subnets | RDS lives here |
| Internet Gateway | Allows public internet access |
| NAT Gateway | Allows private EC2s to access internet |
| Application Load Balancer | Distributes traffic across EC2s |
| Auto Scaling Group | Automatically manages EC2 instances |
| RDS MySQL | Database layer |
| Security Groups | Controls traffic between each layer |

---

## Prerequisites

Before deploying this project you will need:

- An [AWS Account](https://aws.amazon.com/free/)
- [Terraform](https://developer.hashicorp.com/terraform/install) installed (v1.3+)
- [AWS CLI](https://aws.amazon.com/cli/) installed and configured
- An SSH key pair generated on your machine

### Configure AWS CLI
```bash
aws configure
```

### Generate SSH Key Pair
```bash
ssh-keygen -t rsa -b 4096 -f ~/.ssh/multi-tier-app
```

---

## Project Structure
```
.
├── main.tf              # Terraform and provider configuration
├── vpc.tf               # VPC, subnets, IGW, NAT, route tables
├── security_groups.tf   # Security groups for each tier
├── compute.tf           # EC2, ALB, Launch Template, Auto Scaling
├── database.tf          # RDS MySQL instance
├── variables.tf         # All input variables
├── outputs.tf           # Useful outputs after deployment
├── terraform.tfvars     # Your variable values (never commit this!)
└── .gitignore           # Excludes sensitive files from git
```

---

## How to Deploy

### 1. Clone the repository
```bash
git clone 
cd multi-tier-webapp-terraform
```

### 2. Create your terraform.tfvars file
```hcl
project_name = "multi-tier-web-app"
environment  = "dev"
db_password  = "YourStrongPassword123!"
```

### 3. Initialize Terraform
```bash
terraform init
```

### 4. Preview the changes
```bash
terraform plan
```

### 5. Deploy
```bash
terraform apply
```
Type `yes` when prompted. Deployment takes around 10-15 minutes.

### 6. Access the app
After deployment copy the `alb_dns_name` output and open it in your browser:
```
http://<alb_dns_name>
```

You should see **Hello, World!**

---

## Errors Encountered & Fixes

### 1. AMI ID does not exist
**Error:**
```
The image id 'ami-0c55b159cbfafe1f0' does not exist
```
**Fix:** The AMI ID was outdated. Updated to a valid Amazon Linux 2 AMI for us-east-1:
```hcl
image_id = "ami-0dba2cb6798deb6d8"
```

### 2. yum command not found
**Error:**
```
/var/lib/cloud/instance/scripts/part-001: line 2: yum: command not found
```
**Fix:** The AMI was Ubuntu-based, not Amazon Linux. Ubuntu uses `apt` 
and `apache2` instead of `yum` and `httpd`. Updated the user data script:
```bash
apt update -y
apt install -y apache2
systemctl start apache2
systemctl enable apache2
```

### 3. DB Subnet Group already exists
**Error:**
```
DBSubnetGroupAlreadyExists: The DB subnet group already exists
```
**Fix:** A partial apply had already created the resource. 
Removed it from state and deleted it manually in the AWS Console:
```bash
terraform state rm aws_db_subnet_group.main
```

### 4. EC2 instances not reachable via Session Manager
**Error:** SSM agent showed instances as offline.

**Fix:** EC2 instances were missing an IAM role. Added an IAM role 
with the `AmazonSSMManagedInstanceCore` policy and attached it 
to the Launch Template.

### 5. Instance type not Free Tier eligible
**Error:**
```
The specified instance type is not eligible for Free Tier
```
**Fix:** Changed instance type from `t2.micro` to `t3.micro`.

---

## Lessons Learned

- **Infrastructure as Code** saves time — instead of clicking through 
  the AWS Console, everything is defined in code and repeatable
- **Terraform file structure** — splitting resources into separate 
  `.tf` files makes the project easier to manage
- **Variables** make your code reusable and avoid hardcoded values
- **Sensitive values** like passwords should never be hardcoded — 
  use `sensitive = true` and `terraform.tfvars`
- **Security groups** follow least privilege — each layer only 
  accepts traffic from the layer above it
- **AMI IDs** are region specific and can become outdated
- **Always run `terraform destroy`** when done to avoid AWS charges

---

## Tear Down

To destroy all resources and avoid AWS charges:
```bash
terraform destroy
```

---

## Author
Lesley Kutazaushe
