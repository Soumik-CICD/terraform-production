#!/bin/bash

# Production Terraform Deployment Script
# This script provides a safe way to deploy infrastructure changes

set -euo pipefail

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Configuration
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_ROOT="$(dirname "$SCRIPT_DIR")"
ENVIRONMENT=${1:-production}
VAR_FILE="environments/${ENVIRONMENT}.tfvars"
PLAN_FILE="terraform.plan"
BACKUP_DIR="backups/$(date +%Y%m%d_%H%M%S)"

# Logging function
log() {
    echo -e "${BLUE}[$(date +'%Y-%m-%d %H:%M:%S')]${NC} $1"
}

error() {
    echo -e "${RED}[ERROR]${NC} $1" >&2
}

warning() {
    echo -e "${YELLOW}[WARNING]${NC} $1"
}

success() {
    echo -e "${GREEN}[SUCCESS]${NC} $1"
}

# Check prerequisites
check_prerequisites() {
    log "Checking prerequisites..."
    
    # Check if Terraform is installed
    if ! command -v terraform &> /dev/null; then
        error "Terraform is not installed. Please install Terraform >= 1.0"
        exit 1
    fi
    
    # Check Terraform version
    TF_VERSION=$(terraform version -json | jq -r '.terraform_version')
    REQUIRED_VERSION="1.0.0"
    
    if [ "$(printf '%s\n' "$REQUIRED_VERSION" "$TF_VERSION" | sort -V | head -n1)" != "$REQUIRED_VERSION" ]; then
        error "Terraform version $TF_VERSION is below required version $REQUIRED_VERSION"
        exit 1
    fi
    
    # Check if AWS CLI is configured
    if ! aws sts get-caller-identity &> /dev/null; then
        error "AWS CLI is not configured. Please run 'aws configure'"
        exit 1
    fi
    
    # Check if var file exists
    if [ ! -f "$VAR_FILE" ]; then
        error "Environment file $VAR_FILE not found"
        exit 1
    fi
    
    success "Prerequisites check passed"
}

# Backup current state
backup_state() {
    log "Creating backup of current state..."
    
    mkdir -p "$BACKUP_DIR"
    
    if [ -f "terraform.tfstate" ]; then
        cp terraform.tfstate "$BACKUP_DIR/"
        success "State backed up to $BACKUP_DIR"
    else
        warning "No existing state file to backup"
    fi
}

# Initialize Terraform
init_terraform() {
    log "Initializing Terraform..."
    
    cd "$PROJECT_ROOT"
    
    if ! terraform init; then
        error "Terraform initialization failed"
        exit 1
    fi
    
    success "Terraform initialized successfully"
}

# Validate configuration
validate_config() {
    log "Validating Terraform configuration..."
    
    if ! terraform validate; then
        error "Terraform configuration validation failed"
        exit 1
    fi
    
    success "Configuration validation passed"
}

# Format code
format_code() {
    log "Formatting Terraform code..."
    
    if ! terraform fmt -check; then
        warning "Code formatting issues detected. Running terraform fmt..."
        terraform fmt -recursive
    fi
    
    success "Code formatting completed"
}

# Plan deployment
plan_deployment() {
    log "Planning deployment..."
    
    if ! terraform plan -var-file="$VAR_FILE" -out="$PLAN_FILE"; then
        error "Terraform plan failed"
        exit 1
    fi
    
    success "Deployment plan created successfully"
    
    # Show plan summary
    log "Plan summary:"
    terraform show -json "$PLAN_FILE" | jq -r '.resource_changes[] | "\(.change.actions[]) \(.type) \(.name)"' | sort | uniq -c
}

# Confirm deployment
confirm_deployment() {
    echo
    warning "⚠️  This will deploy infrastructure changes to the $ENVIRONMENT environment"
    echo
    
    # Show what will be created/modified/destroyed
    log "Resources to be created:"
    terraform show -json "$PLAN_FILE" | jq -r '.resource_changes[] | select(.change.actions[] == "create") | "  + \(.type) \(.name)"'
    
    log "Resources to be modified:"
    terraform show -json "$PLAN_FILE" | jq -r '.resource_changes[] | select(.change.actions[] == "update") | "  ~ \(.type) \(.name)"'
    
    log "Resources to be destroyed:"
    terraform show -json "$PLAN_FILE" | jq -r '.resource_changes[] | select(.change.actions[] == "delete") | "  - \(.type) \(.name)"'
    
    echo
    read -p "Do you want to proceed with the deployment? (yes/no): " -r
    echo
    
    if [[ ! $REPLY =~ ^[Yy][Ee][Ss]$ ]]; then
        log "Deployment cancelled by user"
        exit 0
    fi
}

# Apply deployment
apply_deployment() {
    log "Applying deployment..."
    
    if ! terraform apply "$PLAN_FILE"; then
        error "Deployment failed"
        
        # Offer rollback option
        echo
        read -p "Deployment failed. Do you want to rollback to previous state? (yes/no): " -r
        if [[ $REPLY =~ ^[Yy][Ee][Ss]$ ]]; then
            rollback_deployment
        fi
        
        exit 1
    fi
    
    success "Deployment completed successfully"
}

# Rollback deployment
rollback_deployment() {
    log "Rolling back deployment..."
    
    if [ -f "$BACKUP_DIR/terraform.tfstate" ]; then
        cp "$BACKUP_DIR/terraform.tfstate" .
        log "State restored from backup"
        
        # Re-apply with previous state
        if terraform apply -var-file="$VAR_FILE"; then
            success "Rollback completed successfully"
        else
            error "Rollback failed"
            exit 1
        fi
    else
        error "No backup state file found for rollback"
        exit 1
    fi
}

# Post-deployment validation
post_deployment_validation() {
    log "Running post-deployment validation..."
    
    # Check if resources are accessible
    log "Validating ALB health..."
    ALB_DNS=$(terraform output -raw alb_dns_name 2>/dev/null || echo "")
    if [ -n "$ALB_DNS" ]; then
        if curl -f -s "http://$ALB_DNS/health" > /dev/null; then
            success "ALB health check passed"
        else
            warning "ALB health check failed - this may be expected during initial deployment"
        fi
    fi
    
    # Check CloudWatch alarms
    log "Checking CloudWatch alarms..."
    ALARM_COUNT=$(aws cloudwatch describe-alarms --alarm-names-prefix "$(terraform output -raw project_name)-$ENVIRONMENT" --query 'length(MetricAlarms)' --output text 2>/dev/null || echo "0")
    log "Found $ALARM_COUNT CloudWatch alarms"
    
    success "Post-deployment validation completed"
}

# Cleanup
cleanup() {
    log "Cleaning up temporary files..."
    
    if [ -f "$PLAN_FILE" ]; then
        rm "$PLAN_FILE"
    fi
    
    success "Cleanup completed"
}

# Main deployment function
main() {
    log "Starting deployment for environment: $ENVIRONMENT"
    
    # Check if we're in the right directory
    if [ ! -f "main.tf" ]; then
        error "This script must be run from the terraform-production directory"
        exit 1
    fi
    
    # Run deployment steps
    check_prerequisites
    backup_state
    init_terraform
    validate_config
    format_code
    plan_deployment
    confirm_deployment
    apply_deployment
    post_deployment_validation
    cleanup
    
    success "🎉 Deployment completed successfully!"
    
    # Show outputs
    echo
    log "Deployment outputs:"
    terraform output
}

# Handle script interruption
trap 'error "Deployment interrupted"; exit 1' INT TERM

# Run main function
main "$@"
