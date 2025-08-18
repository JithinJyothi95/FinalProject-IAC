# Output for EC2 Public IP
output "ec2_public_ip" {
  description = "Public IP of the EC2 instance"
  value       = aws_instance.web.public_ip
}

# Output for RDS Endpoint
output "rds_endpoint" {
  description = "RDS endpoint address"
  value       = aws_db_instance.mysql.address
}

# Output for RDS Port
output "rds_port" {
  description = "RDS port"
  value       = aws_db_instance.mysql.port
}

# Output for all S3 bucket names (for multiple buckets)
output "s3_bucket_names" {
  description = "All S3 bucket names"
  value       = [for b in aws_s3_bucket.b : b.bucket]
}
