output "vpc_id" {
  description = "ID of the hardened VPC"
  value       = aws_vpc.hardened_vpc.id
}

output "public_subnet_id" {
  description = "ID of the public subnet"
  value       = aws_subnet.hardened_public_subnet.id
}

output "private_subnet_id" {
  description = "ID of the private subnet"
  value       = aws_subnet.hardened_private_subnet.id
}

output "vpc_cidr" {
  description = "CIDR block of the VPC"
  value       = aws_vpc.hardened_vpc.cidr_block
}