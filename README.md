# AWS VPC Security Architecture with Terraform

## Project Overview

EPAM TechOrda — Module 6: Cloud Security Architectures
Practical Task 2: Design a Secure VPC with Subnets and Routing Rules.

This project demonstrates the deployment of two AWS VPC
architectures using Terraform: a vulnerable configuration
and a hardened configuration.

## Prerequisites

- Terraform 1.0 or later
- AWS CLI 2.0 or later
- AWS credentials with appropriate permissions
- PowerShell for Windows
- Bash for Linux or macOS

AWS Provider: 4.67.0
Deployment region: ap-southeast-2 (Sydney)

## Project Structure

```text
vpc-assignment/
├── vulnerable-vpc/
│   ├── main.tf
│   ├── variables.tf
│   ├── outputs.tf
│   └── scripts/
│       ├── deploy.sh
│       ├── deploy.ps1
│       ├── destroy.sh
│       └── destroy.ps1
├── hardened-vpc/
│   ├── main.tf
│   ├── variables.tf
│   ├── outputs.tf
│   └── scripts/
│       ├── deploy.sh
│       ├── deploy.ps1
│       ├── destroy.sh
│       └── destroy.ps1
└── README.md
```

## Vulnerable VPC

- VPC CIDR: 10.0.0.0/16
- Public subnet: 10.0.1.0/24
- Private subnet: 10.0.2.0/24
- Automatic public IPv4 assignment in the public subnet
- Default Internet Gateway routes in both subnets
- Shared Network ACL allowing all IPv4 traffic
- No dedicated custom Security Groups

This configuration intentionally demonstrates insecure
network architecture practices and must not be used
in production environments.

## Hardened VPC

- VPC CIDR: 10.0.0.0/16
- Public subnet: 10.0.1.0/24
- Private subnet: 10.0.2.0/24
- Automatic public IPv4 assignment disabled
- Internet Gateway route restricted to the public subnet
- Private subnet with local VPC routing only
- Dedicated restrictive Network ACLs
- Dedicated public and private Security Groups
- Restricted HTTPS communication between tiers
- No NAT Gateway

The hardened architecture applies least privilege,
network segmentation, default deny, and defense in depth.

## AWS Authentication

Configure AWS credentials before deployment:

```bash
aws configure
```

Use the AWS region and credentials authorized for your
environment. Never store credentials in Terraform files.

## Deployment

Run the following commands from the project root.

### Windows PowerShell

Vulnerable VPC:

```powershell
cd vulnerable-vpc
.\scripts\deploy.ps1
```

Hardened VPC:

```powershell
cd hardened-vpc
.\scripts\deploy.ps1
```

### Linux / macOS

Vulnerable VPC:

```bash
cd vulnerable-vpc
bash scripts/deploy.sh
```

Hardened VPC:

```bash
cd hardened-vpc
bash scripts/deploy.sh
```

## Validation

Run the following commands from the corresponding
Terraform configuration directory:

```bash
terraform validate
terraform state list
terraform plan
```

## Infrastructure Destruction

Run the destruction script from the corresponding
VPC configuration directory.

Windows PowerShell:

```powershell
.\scripts\destroy.ps1
```

Linux / macOS:

```bash
bash scripts/destroy.sh
```

Verify the Terraform state after destruction:

```bash
terraform state list
```

## Security Comparison

| Security Control | Vulnerable | Hardened |
|---|---|---|
| Public IP assignment | Enabled in public subnet | Disabled |
| Private internet route | Present | Removed |
| Network ACLs | Shared and permissive | Dedicated and restrictive |
| Custom Security Groups | None | Two restrictive groups |
| Traffic filtering | Broad permissions | Least privilege |
| Defense in depth | Limited | Implemented |

## Deployment Results

- Vulnerable VPC: 9 resources deployed and destroyed.
- Hardened VPC: 12 resources deployed and destroyed.
- Hardened configuration validation: no changes detected.
- PowerShell deployment and destruction scripts:
  successfully executed.
- Bash scripts: provided but not execution-tested.

Validation focused on infrastructure configuration
rather than live application traffic testing.

Both environments were successfully destroyed after
validation.