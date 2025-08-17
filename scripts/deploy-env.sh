#!/bin/bash

# Multi-Environment Deployment Script
# Usage: ./deploy-env.sh [environment] [action]
# Actions: plan, apply, destroy, validate, output
# Environments: production, development, qa, test

set -e

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Default values
DEFAULT_ENV="development"
DEFAULT_ACTION="plan"

# Get environment and action from arguments
ENVIRONMENT=${1:-$DEFAULT_ENV}
ACTION=${2:-$DEFAULT_ACTION}

# Validate environment
VALID_ENVIRONMENTS=("production" "development" "qa" "test")
if [[ ! " ${VALID_ENVIRONMENTS[@]} " =~ " ${ENVIRONMENT} " ]]; then
    echo -e "${RED}Error: Invalid environment '${ENVIRONMENT}'${NC}"
    echo "Valid environments: ${VALID_ENVIRONMENTS[*]}"
    exit 1
fi

# Validate action
VALID_ACTIONS=("plan" "apply" "destroy" "validate" "output" "init" "refresh")
if [[ ! " ${VALID_ACTIONS[@]} " =~ " ${ACTION} " ]]; then
    echo -e "${RED}Error: Invalid action '${ACTION}'${NC}"
    echo "Valid actions: ${VALID_ACTIONS[*]}"
    exit 1
fi

# Environment-specific configurations
case $ENVIRONMENT in
    "production")
        ENV_FILE="environments/production.tfvars"
        BACKEND_KEY="production/terraform.tfstate"
        ENV_COLOR=$RED
        ;;
    "development")
        ENV_FILE="environments/development.tfvars"
        BACKEND_KEY="development/terraform.tfstate"
        ENV_COLOR=$BLUE
        ;;
    "qa")
        ENV_FILE="environments/qa.tfvars"
        BACKEND_KEY="qa/terraform.tfstate"
        ENV_COLOR=$YELLOW
        ;;
    "test")
        ENV_FILE="environments/test.tfvars"
        BACKEND_KEY="test/terraform.tfstate"
        ENV_COLOR=$GREEN
        ;;
esac

# Check if environment file exists
if [[ ! -f "$ENV_FILE" ]]; then
    echo -e "${RED}Error: Environment file '${ENV_FILE}' not found${NC}"
    exit 1
fi

# Function to print colored output
print_status() {
    echo -e "${ENV_COLOR}[${ENVIRONMENT^^}]${NC} $1"
}

# Function to check prerequisites
check_prerequisites() {
    print_status "Checking prerequisites..."
    
    # Check if Terraform is installed
    if ! command -v terraform &> /dev/null; then
        echo -e "${RED}Error: Terraform is not installed${NC}"
        exit 1
    fi
    
    # Check if AWS CLI is installed
    if ! command -v aws &> /dev/null; then
        echo -e "${RED}Error: AWS CLI is not installed${NC}"
        exit 1
    fi
    
    # Check AWS credentials
    if ! aws sts get-caller-identity &> /dev/null; then
        echo -e "${RED}Error: AWS credentials not configured${NC}"
        exit 1
    fi
    
    print_status "Prerequisites check passed"
}

# Function to update backend configuration
update_backend() {
    print_status "Updating backend configuration..."
    
    # Create backend configuration file
    cat > backend.tf << EOF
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
    key    = "${BACKEND_KEY}"
    region = "us-east-1"
    dynamodb_table = "terraform-state-lock"
    encrypt        = true
  }
}
EOF
    
    print_status "Backend configuration updated for ${ENVIRONMENT}"
}

# Function to run Terraform command
run_terraform() {
    local cmd="$1"
    local description="$2"
    
    print_status "${description}..."
    
    if [[ "$cmd" == *"apply"* ]] && [[ "$ENVIRONMENT" == "production" ]]; then
        echo -e "${YELLOW}⚠️  WARNING: You are about to apply changes to PRODUCTION environment${NC}"
        read -p "Are you sure you want to continue? (yes/no): " -r
        if [[ ! $REPLY =~ ^[Yy][Ee][Ss]$ ]]; then
            print_status "Operation cancelled by user"
            exit 0
        fi
    fi
    
    # Run the command
    if eval "$cmd"; then
        print_status "${description} completed successfully"
    else
        echo -e "${RED}Error: ${description} failed${NC}"
        exit 1
    fi
}

# Main execution
main() {
    echo -e "${ENV_COLOR}================================${NC}"
    echo -e "${ENV_COLOR}  Terraform Deployment Script${NC}"
    echo -e "${ENV_COLOR}================================${NC}"
    echo -e "Environment: ${ENV_COLOR}${ENVIRONMENT}${NC}"
    echo -e "Action: ${ENV_COLOR}${ACTION}${NC}"
    echo -e "Config File: ${ENV_FILE}"
    echo -e "Backend Key: ${BACKEND_KEY}"
    echo ""
    
    # Check prerequisites
    check_prerequisites
    
    # Update backend configuration
    update_backend
    
    # Execute based on action
    case $ACTION in
        "init")
            run_terraform "terraform init" "Initializing Terraform"
            ;;
        "plan")
            run_terraform "terraform plan -var-file=\"${ENV_FILE}\" -out=tfplan" "Planning Terraform changes"
            ;;
        "apply")
            if [[ -f "tfplan" ]]; then
                run_terraform "terraform apply tfplan" "Applying Terraform changes"
            else
                run_terraform "terraform apply -var-file=\"${ENV_FILE}\"" "Applying Terraform changes"
            fi
            ;;
        "destroy")
            echo -e "${YELLOW}⚠️  WARNING: You are about to DESTROY the ${ENVIRONMENT} environment${NC}"
            read -p "Are you sure you want to continue? Type 'destroy' to confirm: " -r
            if [[ "$REPLY" == "destroy" ]]; then
                run_terraform "terraform destroy -var-file=\"${ENV_FILE}\"" "Destroying Terraform resources"
            else
                print_status "Destroy operation cancelled by user"
                exit 0
            fi
            ;;
        "validate")
            run_terraform "terraform validate" "Validating Terraform configuration"
            ;;
        "output")
            run_terraform "terraform output" "Showing Terraform outputs"
            ;;
        "refresh")
            run_terraform "terraform refresh -var-file=\"${ENV_FILE}\"" "Refreshing Terraform state"
            ;;
    esac
    
    echo ""
    print_status "Deployment script completed successfully"
}

# Run main function
main "$@"
