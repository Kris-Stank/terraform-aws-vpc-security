#!/bin/bash

set -e

echo "Starting VPC destruction..."

cd "$(dirname "$0")/.."

terraform destroy -auto-approve

echo "Infrastructure destroyed successfully!"