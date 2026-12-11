
resource "aws_instance" "terraform_ec2" {
  ami                    = var.ami_id
  instance_type          = var.instance_type
  subnet_id              = var.subnet_id
  vpc_security_group_ids = [var.security_group_id]

  associate_public_ip_address = true

  root_block_device {
    volume_size = 8
    volume_type = "gp3"
  }

  tags = {
    Name        = "terraform-managed-ec2"
    Environment = var.environment
    ManagedBy   = "Terraform"
  }

  volume_tags = {
    Name        = "terraform-managed-ec2-root-volume"
    Environment = var.environment
    ManagedBy   = "Terraform"
  }
}
