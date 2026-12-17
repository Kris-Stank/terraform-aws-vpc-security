$ErrorActionPreference = "Stop"

Write-Host "Starting VPC deployment..." -ForegroundColor Cyan

Set-Location (Join-Path $PSScriptRoot "..")

terraform init
if ($LASTEXITCODE -ne 0) { exit 1 }

terraform validate
if ($LASTEXITCODE -ne 0) { exit 1 }

terraform plan -out=tfplan
if ($LASTEXITCODE -ne 0) { exit 1 }

terraform apply -auto-approve tfplan
if ($LASTEXITCODE -ne 0) { exit 1 }

Write-Host "Deployment completed successfully!" -ForegroundColor Green

terraform output vpc_id