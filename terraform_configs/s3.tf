# Generate a random suffix for bucket names
resource "random_id" "suffix" {
  byte_length = 2
}

locals {
  # Base name for S3 buckets, lowercased and with underscores replaced by hyphens
  base = lower(replace("${var.student_alias}-${var.student_id}", "_", "-"))
  # Fixed keys for different S3 buckets (used during planning)
  bucket_keys = ["logs", "data", "assets", "backups"]
}

# Create multiple S3 buckets with dynamic names based on the student alias, ID, and a random suffix
resource "aws_s3_bucket" "b" {
  for_each      = toset(local.bucket_keys)                               # Create bucket for each entry in the list
  bucket        = "${local.base}-tf-${each.key}-${random_id.suffix.hex}" # Bucket name with random suffix
  force_destroy = true                                                   # Allow the bucket to be forcefully destroyed, even if it contains objects
  tags = {
    Project = "PROG8870"
    Owner   = var.student_alias # Tag with student alias for ownership
  }
}

# Configure public access block for the created buckets
resource "aws_s3_bucket_public_access_block" "pab" {
  for_each                = aws_s3_bucket.b
  bucket                  = each.value.id
  block_public_acls       = true # Block public ACLs
  block_public_policy     = true # Block public policies
  ignore_public_acls      = true # Ignore any public ACLs
  restrict_public_buckets = true # Restrict public bucket access
}

# Configure versioning for the S3 buckets
resource "aws_s3_bucket_versioning" "v" {
  for_each = aws_s3_bucket.b
  bucket   = each.value.id
  versioning_configuration {
    status = var.enable_bucket_versioning ? "Enabled" : "Suspended" # Conditional versioning status
  }
}
