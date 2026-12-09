
output "s3_bucket_name" {
  description = "Name of the created S3 bucket"
  value       = aws_s3_bucket.project_bucket.id
}

output "s3_bucket_arn" {
  description = "ARN of the S3 bucket"
  value       = aws_s3_bucket.project_bucket.arn
}

output "aws_region" {
  description = "AWS deployment region"
  value       = var.aws_region
}

# -----------------------------------------
# EC2 OUTPUTS
# -----------------------------------------

output "ec2_instance_id" {
  description = "ID of the Terraform-managed EC2 instance"
  value       = module.ec2.ec2_instance_id
}

output "ec2_public_ip" {
  description = "Public IPv4 address of the EC2 instance"
  value       = module.ec2.ec2_public_ip
}

output "ec2_availability_zone" {
  description = "Availability Zone of the EC2 instance"
  value       = module.ec2.ec2_availability_zone
}
