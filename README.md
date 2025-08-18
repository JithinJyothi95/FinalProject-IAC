# PROG8850 – Final Project (Jithin Jyothi – **8876281**)

Web application with **MySQL**, and **IaC** with **Terraform & CloudFormation**.  
This repo is organized so you can use **either** Terraform (secure/private RDS) **or** CloudFormation (demo/public RDS for screenshots).

---

## Repository Layout

```
FinalProject-IAC/
├── aws/
│   ├── cloudformation/                 # CloudFormation stacks (demo-friendly)
│   │   ├── ec2.yaml                    # VPC + EC2 (public) + SSH SG
│   │   ├── rds.yaml                    # RDS MySQL (public demo)
│   │   └── s3.yaml                     # Three private S3 buckets (PAB + optional versioning)
│   └── terraform_configs/              # Terraform (secure/private RDS; quota-safe)
│       ├── backend.tf                  # (optional) remote state backend
│       ├── ec2.tf                      # EC2 + SG
│       ├── main.tf                     # VPC, subnets, routes, IGW, etc.
│       ├── outputs.tf                  # Useful outputs (EC2 IP, RDS endpoint, S3 names)
│       ├── provider.tf                 # AWS provider + region/profile
│       ├── rds.tf                      # RDS instance (private) + subnet group + SG-to-SG
│       ├── s3.tf                       # Buckets (assets, backups, data, logs)
│       ├── variables.tf                # All variables (with validations)
│       └── terraform.tfvars.eg         # Sample values to copy -> terraform.tfvars
├── app/
│   ├── app.py                          # Flask app (login inserts users)
│   └── templates/
│       ├── index.html                  # login form
│       └── success.html                # confirmation page
├── tests/
│   ├── test_login_automation.py        # Selenium tests
│   └── run_tests.py                    # Orchestrated test runner
├── scripts/
│   ├── setup.sh                        # Optional: one-shot local/env setup
│   └── setup_database.sql              # MySQL schema for quick init
└── README.md                           # You are here
```

> **Tip:** Keep Terraform & CloudFormation **isolated**. Don’t point them at the same VPC or resources.

---

## Prerequisites

- AWS CLI configured: `aws sts get-caller-identity` should work
- Key pair in target region (ex: `JithinJyothi-key`) with local `~/.ssh/JithinJyothi-key.pem`
- Python 3.10+, Chrome/Chromedriver (or run Selenium in headless mode – the script supports it)
- EC2 On-Demand vCPU quota: **1 vCPU** is enough if you use `t2.micro`

---

## Option A – Terraform (secure/private RDS)

**Path:** `aws/terraform_configs`

1) **Create `terraform.tfvars` from example**

```hcl
aws_region            = "us-east-1"
aws_profile           = "default"

student_alias         = "jithin"
student_id            = "8876281"

enable_bucket_versioning = true

key_name              = "JithinJyothi-key"
allowed_ssh_cidr      = "<YOUR.PUBLIC.IP>/32"
instance_type         = "t2.micro"   # quota-safe (1 vCPU)

vpc_cidr              = "10.30.0.0/16"
public_subnet_cidrs   = ["10.30.1.0/24", "10.30.2.0/24"]
private_subnet_cidrs  = ["10.30.11.0/24", "10.30.12.0/24"]

db_name               = "user_auth_db"
db_username           = "root"
db_password           = "StrongPassw0rd!"
db_allocated_storage  = 20
```

2) **Init/plan/apply**
```bash
cd aws/terraform_configs
terraform init
terraform validate
terraform plan
terraform apply
```

3) **Grab outputs**
```bash
terraform output
EC2_PUBLIC_IP=$(terraform output -raw ec2_public_ip)
RDS_ENDPOINT=$(terraform output -raw rds_endpoint)
```

4) **SSH + RDS test**
```bash
ssh -i ~/.ssh/JithinJyothi-key.pem ec2-user@"$EC2_PUBLIC_IP"
sudo yum install -y mysql || sudo dnf install -y mysql
mysql -h "$RDS_ENDPOINT" -u root -p -e "SELECT 1;"
```

> Terraform RDS is **private**. Connectivity works from EC2 (SG-to-SG), not from the internet.

---

## Option B – CloudFormation (public RDS)

**Path:** `aws/cloudformation`

> The EC2 stack is quota-safe with **t2.micro**; the RDS is **public** (3306 open) for easy screenshots/marking (not for prod).

```bash
cd aws/cloudformation

REGION=us-east-1
export AWS_REGION=$REGION AWS_DEFAULT_REGION=$REGION

KEYNAME=JithinJyothi-key
MYIP="$(curl -s https://checkip.amazonaws.com)/32"
SUFFIX=$(date +%y%m%d%H%M)

# 1) EC2
aws cloudformation create-stack \
  --region "$REGION" \
  --stack-name ec2-stack-8876281 \
  --template-body file://ec2.yaml \
  --parameters \
    ParameterKey=KeyName,ParameterValue="$KEYNAME" \
    ParameterKey=SSHCidr,ParameterValue="$MYIP" \
    ParameterKey=PreferredAZ,ParameterValue=us-east-1a \
    ParameterKey=VpcCidr,ParameterValue=10.60.0.0/16 \
    ParameterKey=PublicSubnetCidr,ParameterValue=10.60.1.0/24 \
    ParameterKey=InstanceType,ParameterValue=t2.micro

# 2) S3
aws cloudformation create-stack \
  --region "$REGION" \
  --stack-name s3-stack-8876281 \
  --template-body file://s3.yaml \
  --parameters \
    ParameterKey=BucketPrefix,ParameterValue="jithin-8876281" \
    ParameterKey=Suffix,ParameterValue="$SUFFIX" \
    ParameterKey=EnableVersioning,ParameterValue=true

# 3) RDS (demo/public)
aws cloudformation create-stack \
  --region "$REGION" \
  --stack-name rds-stack-8876281 \
  --template-body file://rds.yaml \
  --parameters \
    ParameterKey=DBName,ParameterValue=user_auth_db \
    ParameterKey=MasterUsername,ParameterValue=adminuser \
    ParameterKey=MasterPassword,ParameterValue='StrongPassw0rd!' \
    ParameterKey=DBInstanceClass,ParameterValue=db.t3.micro \
    ParameterKey=AllocatedStorage,ParameterValue=20
```

**Outputs** (handy to copy into your report):
```bash
aws cloudformation describe-stacks --region "$REGION" --stack-name ec2-stack-8876281 --query "Stacks[0].Outputs" --output table
aws cloudformation describe-stacks --region "$REGION" --stack-name rds-stack-8876281 --query "Stacks[0].Outputs" --output table
aws cloudformation describe-stacks --region "$REGION" --stack-name s3-stack-8876281 --query "Stacks[0].Outputs" --output table
```

**SSH + MySQL (demo RDS):**
```bash
EC2_IP=$(aws cloudformation describe-stacks --stack-name ec2-stack-8876281 \
  --query "Stacks[0].Outputs[?OutputKey=='PublicIP'].OutputValue" --output text)
ssh -i ~/.ssh/$KEYNAME.pem ec2-user@"$EC2_IP"

sudo yum install -y mysql || sudo dnf install -y mysql
RDS_ENDPOINT=$(aws cloudformation describe-stacks --stack-name rds-stack-8876281 \
  --query "Stacks[0].Outputs[?OutputKey=='RDSEndpoint'].OutputValue" --output text)
mysql -h "$RDS_ENDPOINT" -u adminuser -p -e "SELECT 1;"
```

> Demo RDS is **public** (0.0.0.0/0 on 3306). Use for screenshots only. Prefer the Terraform path for a secure/private RDS.



## Screenshot checklist (for your PDF)

**IaC**
- Terraform: `init/plan/apply` & `terraform output`
- CFN: Stack outputs (EC2 PublicIP, RDS Endpoint/Port, S3 bucket names)

**Networking & SGs**
- VPC & subnets (CIDRs/route to IGW for public)
- EC2 SG: SSH from **your /32**
- (Terraform path) RDS SG: **source = EC2 SG** on 3306
- (CFN demo) RDS SG: **0.0.0.0/0** on 3306 (note: demo only)

**Compute/DB**
- EC2 details: name `cfn-ec2-8876281`, type `t2.micro`, 2/2 checks
- RDS: status `available`, engine 8.0, endpoint visible
- EC2 shell: `mysql -h <endpoint> -u ... -p -e "SELECT 1;"`

---

## Challenges faced/Troubleshooting

**VcpuLimitExceeded**  
Use `t2.micro`, and make sure no other instance is running in the region:
```bash
aws ec2 describe-instances --filters Name=instance-state-name,Values=pending,running \
  --query "Reservations[].Instances[].{Id:InstanceId,Type:InstanceType,Name:Tags[?Key=='Name']|[0].Value}" --output table
```

**SSH Permission denied (publickey)**  
Ensure you’re using the correct `.pem` for the EC2 **KeyName** and:
```bash
chmod 400 ~/.ssh/JithinJyothi-key.pem
```

**S3 Stack won’t delete**  
Empty the buckets first:
```bash
for b in $(aws cloudformation describe-stacks --stack-name s3-stack-8876281 \
  --query "Stacks[0].Outputs[].OutputValue" --output text); do
  aws s3 rm "s3://$b" --recursive || true
done
```

---

##  Cleanup (CloudFormation)

```bash
aws cloudformation delete-stack --stack-name rds-stack-8876281
aws cloudformation wait stack-delete-complete --stack-name rds-stack-8876281

# empty S3 buckets first (see Troubleshooting), then:
aws cloudformation delete-stack --stack-name s3-stack-8876281
aws cloudformation wait stack-delete-complete --stack-name s3-stack-8876281

aws cloudformation delete-stack --stack-name ec2-stack-8876281
aws cloudformation wait stack-delete-complete --stack-name ec2-stack-8876281
```

**Terraform**
```bash
cd aws/terraform_configs
terraform destroy
```
---

