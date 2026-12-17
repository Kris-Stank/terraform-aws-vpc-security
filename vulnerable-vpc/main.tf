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

# Vulnerable VPC with overly permissive configurations
resource "aws_vpc" "vulnerable_vpc" {
  cidr_block           = "10.0.0.0/16"
  enable_dns_support   = true
  enable_dns_hostnames = true

  tags = {
    Name = "vulnerable-vpc"
  }
}

# Public subnet with overly permissive routing
resource "aws_subnet" "vulnerable_public_subnet" {
  vpc_id                  = aws_vpc.vulnerable_vpc.id
  cidr_block              = "10.0.1.0/24"
  availability_zone       = "${var.aws_region}a"
  map_public_ip_on_launch = true # автоматическое отправл ресурсов в интернет

  # Security risk: Auto-assign public IP

  tags = {
    Name = "vulnerable-public-subnet"
  }
}

# Private subnet with overly permissive NACL
resource "aws_subnet" "vulnerable_private_subnet" {
  vpc_id            = aws_vpc.vulnerable_vpc.id
  cidr_block        = "10.0.2.0/24"
  availability_zone = "${var.aws_region}b"

  tags = {
    Name = "vulnerable-private-subnet"
  }
}

# Internet Gateway
resource "aws_internet_gateway" "vulnerable_igw" {
  vpc_id = aws_vpc.vulnerable_vpc.id

  tags = {
    Name = "vulnerable-igw"
  }
}

# Overly permissive route table for public subnet
resource "aws_route_table" "vulnerable_public_rt" {
  vpc_id = aws_vpc.vulnerable_vpc.id

  route {
    cidr_block = "0.0.0.0/0" # нарушение сетевой изоляции
    gateway_id = aws_internet_gateway.vulnerable_igw.id
  }

  tags = {
    Name = "vulnerable-public-rt"
  }
}

# Route table association - public
resource "aws_route_table_association" "vulnerable_public_assoc" {
  subnet_id      = aws_subnet.vulnerable_public_subnet.id
  route_table_id = aws_route_table.vulnerable_public_rt.id
}

# Overly permissive route table for private subnet
# (direct internet access)
resource "aws_route_table" "vulnerable_private_rt" {
  vpc_id = aws_vpc.vulnerable_vpc.id

  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.vulnerable_igw.id
    # Security risk: Private subnet has direct internet access
  }

  tags = {
    Name = "vulnerable-private-rt"
  }
}

# Route table association - private
resource "aws_route_table_association" "vulnerable_private_assoc" {
  subnet_id      = aws_subnet.vulnerable_private_subnet.id
  route_table_id = aws_route_table.vulnerable_private_rt.id
}

# Overly permissive Network ACL
resource "aws_network_acl" "vulnerable_nacl" {
  vpc_id = aws_vpc.vulnerable_vpc.id

  # Allow all inbound traffic
  ingress {
    protocol   = "-1" # неограниченный входящ трафик
    rule_no    = 100
    action     = "allow"
    cidr_block = "0.0.0.0/0"
    from_port  = 0
    to_port    = 0
  }

  # Allow all outbound traffic
  egress {
    protocol   = "-1"
    rule_no    = 100
    action     = "allow"
    cidr_block = "0.0.0.0/0"
    from_port  = 0
    to_port    = 0
  }

  subnet_ids = [
    aws_subnet.vulnerable_public_subnet.id,
    aws_subnet.vulnerable_private_subnet.id
  ]

  tags = {
    Name = "vulnerable-nacl"
  }
}