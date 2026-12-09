
output "ec2_instance_id" {
  description = "ID of the EC2 instance"
  value       = aws_instance.terraform_ec2.id
}

output "ec2_public_ip" {
  description = "Public IPv4 address of the EC2 instance"
  value       = aws_instance.terraform_ec2.public_ip
}

output "ec2_availability_zone" {
  description = "Availability Zone of the EC2 instance"
  value       = aws_instance.terraform_ec2.availability_zone
}
