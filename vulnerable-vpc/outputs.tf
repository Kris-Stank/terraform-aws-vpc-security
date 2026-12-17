output "vpc_id" {
  description = "ID of the vulnerable VPC"
  value       = aws_vpc.vulnerable_vpc.id
}

output "public_subnet_id" {
  description = "ID of the public subnet"
  value       = aws_subnet.vulnerable_public_subnet.id
}

output "private_subnet_id" {
  description = "ID of the private subnet"
  value       = aws_subnet.vulnerable_private_subnet.id
}

output "vpc_cidr" {
  description = "CIDR block of the VPC"
  value       = aws_vpc.vulnerable_vpc.cidr_block
}