
# -----------------------------------------
# S3 BUCKET
# -----------------------------------------

resource "aws_s3_bucket" "project_bucket" {
  bucket = var.bucket_name

  tags = {
    Name        = "Terraform Project Bucket"
    Environment = var.environment
    ManagedBy   = "Terraform"
  }
}

# -----------------------------------------
# VPC MODULE
# -----------------------------------------

module "vpc" {
  source = "./modules/vpc"

  vpc_cidr           = "10.0.0.0/16"
  vpc_name           = "terraform-main-vpc"
  public_subnet_cidr = "10.0.1.0/24"
  availability_zone  = "ap-south-1a"
  subnet_name        = "terraform-public-subnet"
  igw_name           = "terraform-main-igw"
  route_table_name   = "terraform-public-route-table"
  environment        = var.environment
}

# -----------------------------------------
# EC2 SECURITY GROUP
# -----------------------------------------

resource "aws_security_group" "ec2_security_group" {
  name        = "terraform-ec2-security-group"
  description = "Security group for Terraform-managed EC2 instances"
  vpc_id      = module.vpc.vpc_id

  tags = {
    Name        = "terraform-ec2-security-group"
    Environment = var.environment
    ManagedBy   = "Terraform"
  }

  ingress {
    description = "SSH access from my public IP"
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = ["104.28.232.96/32"]
  }

  egress {
    description = "Allow outbound IPv4 traffic"
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }
}
