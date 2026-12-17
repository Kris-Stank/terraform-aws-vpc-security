terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 4.0"
    }
  }
}

provider "aws" {
  region = var.aws_region
}

# Hardened VPC
resource "aws_vpc" "hardened_vpc" {
  cidr_block           = "10.0.0.0/16"
  enable_dns_support   = true
  enable_dns_hostnames = true

  tags = {
    Name        = "hardened-vpc"
    Environment = var.environment
  }
}

# Public subnet without automatic public IP assignment
resource "aws_subnet" "hardened_public_subnet" {
  vpc_id                  = aws_vpc.hardened_vpc.id
  cidr_block              = "10.0.1.0/24"
  availability_zone       = "${var.aws_region}a"
  map_public_ip_on_launch = false

  tags = {
    Name        = "hardened-public-subnet"
    Environment = var.environment
  }
}

# Isolated private subnet
resource "aws_subnet" "hardened_private_subnet" {
  vpc_id                  = aws_vpc.hardened_vpc.id
  cidr_block              = "10.0.2.0/24"
  availability_zone       = "${var.aws_region}b"
  map_public_ip_on_launch = false

  tags = {
    Name        = "hardened-private-subnet"
    Environment = var.environment
  }
}

# Internet Gateway
resource "aws_internet_gateway" "hardened_igw" {
  vpc_id = aws_vpc.hardened_vpc.id

  tags = {
    Name        = "hardened-igw"
    Environment = var.environment
  }
}

# Public route table
resource "aws_route_table" "hardened_public_rt" {
  vpc_id = aws_vpc.hardened_vpc.id

  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.hardened_igw.id
  }

  tags = {
    Name        = "hardened-public-rt"
    Environment = var.environment
  }
}

resource "aws_route_table_association" "hardened_public_assoc" {
  subnet_id      = aws_subnet.hardened_public_subnet.id
  route_table_id = aws_route_table.hardened_public_rt.id
}

# Private route table without internet access
resource "aws_route_table" "hardened_private_rt" {
  vpc_id = aws_vpc.hardened_vpc.id

  tags = {
    Name        = "hardened-private-rt"
    Environment = var.environment
  }
}

resource "aws_route_table_association" "hardened_private_assoc" {
  subnet_id      = aws_subnet.hardened_private_subnet.id
  route_table_id = aws_route_table.hardened_private_rt.id
}

# Restricted Network ACL for the public subnet
resource "aws_network_acl" "hardened_public_nacl" {
  vpc_id = aws_vpc.hardened_vpc.id

  subnet_ids = [
    aws_subnet.hardened_public_subnet.id
  ]

  # Allow inbound HTTPS requests
  ingress {
    protocol   = "tcp"
    rule_no    = 100
    action     = "allow"
    cidr_block = "0.0.0.0/0"
    from_port  = 443
    to_port    = 443
  }

  # Allow responses from the private application
  ingress {
    protocol   = "tcp"
    rule_no    = 110
    action     = "allow"
    cidr_block = "10.0.2.0/24"
    from_port  = 1024
    to_port    = 65535
  }

  # Allow HTTPS responses to external clients
  egress {
    protocol   = "tcp"
    rule_no    = 100
    action     = "allow"
    cidr_block = "0.0.0.0/0"
    from_port  = 1024
    to_port    = 65535
  }

  # Allow communication with the private application
  egress {
    protocol   = "tcp"
    rule_no    = 110
    action     = "allow"
    cidr_block = "10.0.2.0/24"
    from_port  = 443
    to_port    = 443
  }

  tags = {
    Name        = "hardened-public-nacl"
    Environment = var.environment
  }
}

# Restricted Network ACL for the private subnet
resource "aws_network_acl" "hardened_private_nacl" {
  vpc_id = aws_vpc.hardened_vpc.id

  subnet_ids = [
    aws_subnet.hardened_private_subnet.id
  ]

  # Allow HTTPS only from the public subnet
  ingress {
    protocol   = "tcp"
    rule_no    = 100
    action     = "allow"
    cidr_block = "10.0.1.0/24"
    from_port  = 443
    to_port    = 443
  }

  # Allow response traffic to the public subnet
  egress {
    protocol   = "tcp"
    rule_no    = 100
    action     = "allow"
    cidr_block = "10.0.1.0/24"
    from_port  = 1024
    to_port    = 65535
  }

  tags = {
    Name        = "hardened-private-nacl"
    Environment = var.environment
  }
}

# Security Group for public-facing resources
resource "aws_security_group" "hardened_public_sg" {
  name        = "hardened-public-sg"
  description = "Allow inbound HTTPS and restricted backend access"
  vpc_id      = aws_vpc.hardened_vpc.id

  ingress {
    description = "HTTPS from external clients"
    from_port   = 443
    to_port     = 443
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  egress {
    description = "HTTPS to the private subnet"
    from_port   = 443
    to_port     = 443
    protocol    = "tcp"
    cidr_blocks = ["10.0.2.0/24"]
  }

  tags = {
    Name        = "hardened-public-sg"
    Environment = var.environment
  }
}

# Security Group for private application resources
resource "aws_security_group" "hardened_private_sg" {
  name        = "hardened-private-sg"
  description = "Allow HTTPS only from the public security group"
  vpc_id      = aws_vpc.hardened_vpc.id

  ingress {
    description     = "HTTPS from public-facing resources"
    from_port       = 443
    to_port         = 443
    protocol        = "tcp"
    security_groups = [aws_security_group.hardened_public_sg.id]
  }

  # No new outbound connections are permitted
  egress = []

  tags = {
    Name        = "hardened-private-sg"
    Environment = var.environment
  }
}