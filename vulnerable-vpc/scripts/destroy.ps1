$ErrorActionPreference = "Stop"

Write-Host "Starting VPC destruction..." -ForegroundColor Yellow

Set-Location (Join-Path $PSScriptRoot "..")

terraform destroy -auto-approve
if ($LASTEXITCODE -ne 0) { exit 1 }

Write-Host "Infrastructure destroyed successfully!" -ForegroundColor Green