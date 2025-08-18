variable "aws_region" {
  type        = string
  description = "AWS region to deploy into"
}

variable "aws_profile" {
  type        = string
  description = "AWS CLI profile to use"
}

variable "student_alias" {
  type        = string
  description = "Short alias for tagging"
}

variable "student_id" {
  type        = string
  description = "Student ID used in names and tags"
}

variable "enable_bucket_versioning" {
  type        = bool
  description = "Enable versioning on S3 buckets (if any in this stack)"
}

variable "key_name" {
  type        = string
  description = "Existing EC2 key pair name"
}

variable "allowed_ssh_cidr" {
  type        = string
  description = "CIDR allowed to SSH into EC2 (e.g., 1.2.3.4/32)"
}

# IMPORTANT: default to a 1-vCPU type to avoid VcpuLimitExceeded
variable "instance_type" {
  type        = string
  description = "EC2 instance type for web instance (must fit current vCPU quota)"
  default     = "t2.micro"

  validation {
    condition = contains([
      "t2.nano",    # 1 vCPU
      "t2.micro",   # 1 vCPU (default)
      "t2.small"    # 1 vCPU
    ], var.instance_type)
    error_message = "instance_type must be one of: t2.nano, t2.micro, t2.small (1 vCPU each)."
  }
}

variable "vpc_cidr" {
  type        = string
  description = "VPC CIDR block (e.g., 10.0.0.0/16)"
}

variable "public_subnet_cidrs" {
  type        = list(string)
  description = "List of public subnet CIDRs (e.g., [\"10.0.1.0/24\", \"10.0.2.0/24\"])"
}

variable "private_subnet_cidrs" {
  type        = list(string)
  description = "List of private subnet CIDRs (if created)"
}

variable "db_name" {
  type        = string
  description = "RDS database name"
}

variable "db_username" {
  type        = string
  description = "RDS master username"
}

variable "db_password" {
  type        = string
  sensitive   = true
  description = "RDS master password"
}

variable "db_allocated_storage" {
  type        = number
  description = "RDS storage (GiB)"
}
