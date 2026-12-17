#!/bin/bash

set -e

echo "Starting VPC deployment..."

cd "$(dirname "$0")/.."

terraform init

terraform validate

terraform plan -out=tfplan

terraform apply -auto-approve tfplan

echo "Deployment completed successfully!"

terraform output vpc_id