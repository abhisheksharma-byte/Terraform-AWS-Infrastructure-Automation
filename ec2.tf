
# -----------------------------------------
# EC2 MODULE
# -----------------------------------------

module "ec2" {
  source = "./modules/ec2"

  ami_id            = "ami-0717b6e82876e98bf"
  instance_type     = "t3.micro"
  subnet_id         = module.vpc.public_subnet_id
  security_group_id = aws_security_group.ec2_security_group.id
  environment       = var.environment
}
