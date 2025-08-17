# Multi-Environment Deployment Script (PowerShell)
# Usage: .\deploy-env.ps1 [environment] [action]
# Actions: plan, apply, destroy, validate, output
# Environments: production, development, qa, test

param(
    [Parameter(Position=0)]
    [ValidateSet("production", "development", "qa", "test")]
    [string]$Environment = "development",
    
    [Parameter(Position=1)]
    [ValidateSet("plan", "apply", "destroy", "validate", "output", "init", "refresh")]
    [string]$Action = "plan"
)

# Set error action preference
$ErrorActionPreference = "Stop"

# Function to write colored output
function Write-Status {
    param(
        [string]$Message,
        [string]$Color = "White"
    )
    
    $timestamp = Get-Date -Format "HH:mm:ss"
    Write-Host "[$timestamp] $Message" -ForegroundColor $Color
}

# Function to check prerequisites
function Test-Prerequisites {
    Write-Status "Checking prerequisites..." "Cyan"
    
    # Check if Terraform is installed
    try {
        $terraformVersion = terraform version 2>$null
        if ($LASTEXITCODE -ne 0) {
            throw "Terraform not found"
        }
        Write-Status "✓ Terraform found" "Green"
    }
    catch {
        Write-Status "✗ Terraform is not installed or not in PATH" "Red"
        exit 1
    }
    
    # Check if AWS CLI is installed
    try {
        $awsVersion = aws --version 2>$null
        if ($LASTEXITCODE -ne 0) {
            throw "AWS CLI not found"
        }
        Write-Status "✓ AWS CLI found" "Green"
    }
    catch {
        Write-Status "✗ AWS CLI is not installed or not in PATH" "Red"
        exit 1
    }
    
    # Check AWS credentials
    try {
        $callerIdentity = aws sts get-caller-identity 2>$null | ConvertFrom-Json
        Write-Status "✓ AWS credentials configured (Account: $($callerIdentity.Account))" "Green"
    }
    catch {
        Write-Status "✗ AWS credentials not configured" "Red"
        exit 1
    }
    
    Write-Status "Prerequisites check passed" "Green"
}

# Function to update backend configuration
function Update-Backend {
    param(
        [string]$Environment,
        [string]$BackendKey
    )
    
    Write-Status "Updating backend configuration..." "Cyan"
    
    # Create backend configuration
    $backendConfig = @"
terraform {
  required_version = ">= 1.0"
  
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }
  
  backend "s3" {
    bucket = "your-terraform-state-bucket"
    key    = "$BackendKey"
    region = "us-east-1"
    dynamodb_table = "terraform-state-lock"
    encrypt        = true
  }
}
"@
    
    $backendConfig | Out-File -FilePath "backend.tf" -Encoding UTF8
    Write-Status "Backend configuration updated for $Environment" "Green"
}

# Function to run Terraform command
function Invoke-Terraform {
    param(
        [string]$Command,
        [string]$Description
    )
    
    Write-Status "$Description..." "Cyan"
    
    # Safety check for production
    if ($Command -like "*apply*" -and $Environment -eq "production") {
        Write-Status "⚠️  WARNING: You are about to apply changes to PRODUCTION environment" "Yellow"
        $confirmation = Read-Host "Are you sure you want to continue? (yes/no)"
        if ($confirmation -notmatch "^[Yy][Ee][Ss]$") {
            Write-Status "Operation cancelled by user" "Yellow"
            exit 0
        }
    }
    
    # Run the command
    try {
        Invoke-Expression $Command
        if ($LASTEXITCODE -eq 0) {
            Write-Status "$Description completed successfully" "Green"
        } else {
            throw "Command failed with exit code $LASTEXITCODE"
        }
    }
    catch {
        Write-Status "Error: $Description failed" "Red"
        Write-Status "Error details: $_" "Red"
        exit 1
    }
}

# Main execution
function Main {
    # Display header
    Write-Host "================================================" -ForegroundColor Magenta
    Write-Host "  Terraform Deployment Script (PowerShell)" -ForegroundColor Magenta
    Write-Host "================================================" -ForegroundColor Magenta
    Write-Host "Environment: $Environment" -ForegroundColor Yellow
    Write-Host "Action: $Action" -ForegroundColor Yellow
    
    # Set environment-specific configurations
    switch ($Environment) {
        "production" {
            $EnvFile = "environments/production.tfvars"
            $BackendKey = "production/terraform.tfstate"
            $EnvColor = "Red"
        }
        "development" {
            $EnvFile = "environments/development.tfvars"
            $BackendKey = "development/terraform.tfstate"
            $EnvColor = "Blue"
        }
        "qa" {
            $EnvFile = "environments/qa.tfvars"
            $BackendKey = "qa/terraform.tfstate"
            $EnvColor = "Yellow"
        }
        "test" {
            $EnvFile = "environments/test.tfvars"
            $BackendKey = "test/terraform.tfstate"
            $EnvColor = "Green"
        }
    }
    
    Write-Host "Config File: $EnvFile" -ForegroundColor Gray
    Write-Host "Backend Key: $BackendKey" -ForegroundColor Gray
    Write-Host ""
    
    # Check if environment file exists
    if (-not (Test-Path $EnvFile)) {
        Write-Status "Error: Environment file '$EnvFile' not found" "Red"
        exit 1
    }
    
    # Check prerequisites
    Test-Prerequisites
    
    # Update backend configuration
    Update-Backend -Environment $Environment -BackendKey $BackendKey
    
    # Execute based on action
    switch ($Action) {
        "init" {
            Invoke-Terraform -Command "terraform init" -Description "Initializing Terraform"
        }
        "plan" {
            Invoke-Terraform -Command "terraform plan -var-file=`"$EnvFile`" -out=tfplan" -Description "Planning Terraform changes"
        }
        "apply" {
            if (Test-Path "tfplan") {
                Invoke-Terraform -Command "terraform apply tfplan" -Description "Applying Terraform changes"
            } else {
                Invoke-Terraform -Command "terraform apply -var-file=`"$EnvFile`"" -Description "Applying Terraform changes"
            }
        }
        "destroy" {
            Write-Status "⚠️  WARNING: You are about to DESTROY the $Environment environment" "Yellow"
            $confirmation = Read-Host "Are you sure you want to continue? Type 'destroy' to confirm"
            if ($confirmation -eq "destroy") {
                Invoke-Terraform -Command "terraform destroy -var-file=`"$EnvFile`"" -Description "Destroying Terraform resources"
            } else {
                Write-Status "Destroy operation cancelled by user" "Yellow"
                exit 0
            }
        }
        "validate" {
            Invoke-Terraform -Command "terraform validate" -Description "Validating Terraform configuration"
        }
        "output" {
            Invoke-Terraform -Command "terraform output" -Description "Showing Terraform outputs"
        }
        "refresh" {
            Invoke-Terraform -Command "terraform refresh -var-file=`"$EnvFile`"" -Description "Refreshing Terraform state"
        }
    }
    
    Write-Host ""
    Write-Status "Deployment script completed successfully" "Green"
}

# Run main function
Main
