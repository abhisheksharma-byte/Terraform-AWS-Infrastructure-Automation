variable "aws_region" {
  description = "AWS region where infrastructure will be deployed"
  type        = string
  default     = "ap-south-1"
}

variable "bucket_name" {
  description = "Name of the S3 bucket"
  type        = string
  default     = "terraform-aws-automation-abhishek-2026"
}

variable "environment" {
  description = "Deployment environment"
  type        = string
  default     = "Development"
}
