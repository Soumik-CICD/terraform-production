#!/bin/bash

# Setup Backend Script for Terraform State Management
# This script creates the necessary S3 bucket and DynamoDB table for Terraform backend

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
REGION=${2:-us-east-1}
PROJECT_NAME=${3:-my-app}

# Default values
BUCKET_NAME="${PROJECT_NAME}-terraform-state-${ENVIRONMENT}"
DYNAMODB_TABLE="terraform-state-lock"
BACKEND_CONFIG_FILE="../backend.tf"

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
    
    # Check if AWS CLI is installed
    if ! command -v aws &> /dev/null; then
        error "AWS CLI is not installed. Please install AWS CLI"
        exit 1
    fi
    
    # Check if AWS CLI is configured
    if ! aws sts get-caller-identity &> /dev/null; then
        error "AWS CLI is not configured. Please run 'aws configure'"
        exit 1
    fi
    
    # Check if jq is installed
    if ! command -v jq &> /dev/null; then
        error "jq is not installed. Please install jq for JSON processing"
        exit 1
    fi
    
    success "Prerequisites check passed"
}

# Get AWS account ID
get_account_id() {
    log "Getting AWS account ID..."
    
    ACCOUNT_ID=$(aws sts get-caller-identity --query 'Account' --output text)
    if [ -z "$ACCOUNT_ID" ]; then
        error "Failed to get AWS account ID"
        exit 1
    fi
    
    success "AWS Account ID: $ACCOUNT_ID"
}

# Create S3 bucket
create_s3_bucket() {
    log "Creating S3 bucket: $BUCKET_NAME"
    
    # Check if bucket already exists
    if aws s3api head-bucket --bucket "$BUCKET_NAME" 2>/dev/null; then
        warning "S3 bucket $BUCKET_NAME already exists"
        return 0
    fi
    
    # Create bucket
    if aws s3api create-bucket \
        --bucket "$BUCKET_NAME" \
        --region "$REGION" \
        --create-bucket-configuration LocationConstraint="$REGION" 2>/dev/null; then
        success "S3 bucket created successfully"
    else
        # Try without LocationConstraint for us-east-1
        if aws s3api create-bucket --bucket "$BUCKET_NAME" --region "$REGION"; then
            success "S3 bucket created successfully"
        else
            error "Failed to create S3 bucket"
            exit 1
        fi
    fi
    
    # Enable versioning
    aws s3api put-bucket-versioning \
        --bucket "$BUCKET_NAME" \
        --versioning-configuration Status=Enabled
    
    # Enable server-side encryption
    aws s3api put-bucket-encryption \
        --bucket "$BUCKET_NAME" \
        --server-side-encryption-configuration '{
            "Rules": [
                {
                    "ApplyServerSideEncryptionByDefault": {
                        "SSEAlgorithm": "AES256"
                    }
                }
            ]
        }'
    
    # Block public access
    aws s3api put-public-access-block \
        --bucket "$BUCKET_NAME" \
        --public-access-block-configuration \
        BlockPublicAcls=true,IgnorePublicAcls=true,BlockPublicPolicy=true,RestrictPublicBuckets=true
    
    # Add bucket policy for Terraform access
    aws s3api put-bucket-policy \
        --bucket "$BUCKET_NAME" \
        --policy "{
            \"Version\": \"2012-10-17\",
            \"Statement\": [
                {
                    \"Sid\": \"TerraformStateAccess\",
                    \"Effect\": \"Allow\",
                    \"Principal\": {
                        \"AWS\": \"arn:aws:iam::$ACCOUNT_ID:root\"
                    },
                    \"Action\": [
                        \"s3:GetObject\",
                        \"s3:PutObject\",
                        \"s3:DeleteObject\",
                        \"s3:ListBucket\"
                    ],
                    \"Resource\": [
                        \"arn:aws:s3:::$BUCKET_NAME\",
                        \"arn:aws:s3:::$BUCKET_NAME/*\"
                    ]
                }
            ]
        }"
    
    success "S3 bucket configured successfully"
}

# Create DynamoDB table
create_dynamodb_table() {
    log "Creating DynamoDB table: $DYNAMODB_TABLE"
    
    # Check if table already exists
    if aws dynamodb describe-table --table-name "$DYNAMODB_TABLE" --region "$REGION" 2>/dev/null; then
        warning "DynamoDB table $DYNAMODB_TABLE already exists"
        return 0
    fi
    
    # Create table
    if aws dynamodb create-table \
        --table-name "$DYNAMODB_TABLE" \
        --attribute-definitions AttributeName=LockID,AttributeType=S \
        --key-schema AttributeName=LockID,KeyType=HASH \
        --billing-mode PAY_PER_REQUEST \
        --region "$REGION"; then
        success "DynamoDB table created successfully"
        
        # Wait for table to be active
        log "Waiting for table to be active..."
        aws dynamodb wait table-exists --table-name "$DYNAMODB_TABLE" --region "$REGION"
    else
        error "Failed to create DynamoDB table"
        exit 1
    fi
}

# Update backend configuration
update_backend_config() {
    log "Updating backend configuration..."
    
    cd "$PROJECT_ROOT"
    
    # Create backup of existing backend.tf
    if [ -f "backend.tf" ]; then
        cp backend.tf backend.tf.backup
        log "Backup created: backend.tf.backup"
    fi
    
    # Update backend.tf with actual values
    cat > backend.tf << EOF
# Backend Configuration for Terraform State Management
# This file is automatically generated by setup-backend.sh

terraform {
  backend "s3" {
    # S3 bucket for storing Terraform state
    bucket = "$BUCKET_NAME"
    
    # Key for this specific environment/project
    key = "$ENVIRONMENT/terraform.tfstate"
    
    # AWS region where the S3 bucket is located
    region = "$REGION"
    
    # DynamoDB table for state locking (prevents concurrent modifications)
    dynamodb_table = "$DYNAMODB_TABLE"
    
    # Enable encryption for state files
    encrypt = true
  }
}

# Note: This backend configuration was automatically generated by setup-backend.sh
# The following resources have been created:
# 1. S3 bucket: $BUCKET_NAME
# 2. DynamoDB table: $DYNAMODB_TABLE
# 3. Appropriate bucket policies and encryption settings
EOF
    
    success "Backend configuration updated successfully"
}

# Create IAM policy for Terraform
create_iam_policy() {
    log "Creating IAM policy for Terraform..."
    
    POLICY_NAME="${PROJECT_NAME}-terraform-policy-${ENVIRONMENT}"
    
    # Check if policy already exists
    if aws iam get-policy --policy-arn "arn:aws:iam::$ACCOUNT_ID:policy/$POLICY_NAME" 2>/dev/null; then
        warning "IAM policy $POLICY_NAME already exists"
        return 0
    fi
    
    # Create policy document
    cat > /tmp/terraform-policy.json << EOF
{
    "Version": "2012-10-17",
    "Statement": [
        {
            "Sid": "TerraformStateAccess",
            "Effect": "Allow",
            "Action": [
                "s3:GetObject",
                "s3:PutObject",
                "s3:DeleteObject",
                "s3:ListBucket"
            ],
            "Resource": [
                "arn:aws:s3:::$BUCKET_NAME",
                "arn:aws:s3:::$BUCKET_NAME/*"
            ]
        },
        {
            "Sid": "TerraformStateLocking",
            "Effect": "Allow",
            "Action": [
                "dynamodb:GetItem",
                "dynamodb:PutItem",
                "dynamodb:DeleteItem"
            ],
            "Resource": "arn:aws:dynamodb:$REGION:$ACCOUNT_ID:table/$DYNAMODB_TABLE"
        }
    ]
}
EOF
    
    # Create policy
    if aws iam create-policy \
        --policy-name "$POLICY_NAME" \
        --policy-document file:///tmp/terraform-policy.json \
        --description "Policy for Terraform state management"; then
        success "IAM policy created successfully"
        
        # Clean up temporary file
        rm /tmp/terraform-policy.json
        
        log "Policy ARN: arn:aws:iam::$ACCOUNT_ID:policy/$POLICY_NAME"
        log "Attach this policy to your Terraform execution role/user"
    else
        error "Failed to create IAM policy"
        exit 1
    fi
}

# Display setup summary
display_summary() {
    echo
    success "🎉 Backend setup completed successfully!"
    echo
    log "Setup Summary:"
    echo "  S3 Bucket: $BUCKET_NAME"
    echo "  DynamoDB Table: $DYNAMODB_TABLE"
    echo "  Region: $REGION"
    echo "  Environment: $ENVIRONMENT"
    echo "  Project: $PROJECT_NAME"
    echo
    log "Next steps:"
    echo "  1. Review the updated backend.tf file"
    echo "  2. Attach the IAM policy to your Terraform execution role/user"
    echo "  3. Run 'terraform init' to initialize the backend"
    echo "  4. Run 'terraform plan' to verify the configuration"
    echo
    log "IAM Policy ARN: arn:aws:iam::$ACCOUNT_ID:policy/${PROJECT_NAME}-terraform-policy-${ENVIRONMENT}"
    echo
}

# Main function
main() {
    log "Starting backend setup for environment: $ENVIRONMENT"
    
    # Check if we're in the right directory
    if [ ! -f "main.tf" ]; then
        error "This script must be run from the terraform-production directory"
        exit 1
    fi
    
    # Run setup steps
    check_prerequisites
    get_account_id
    create_s3_bucket
    create_dynamodb_table
    update_backend_config
    create_iam_policy
    display_summary
}

# Handle script interruption
trap 'error "Setup interrupted"; exit 1' INT TERM

# Run main function
main "$@"
