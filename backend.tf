# Backend Configuration for Terraform State Management
# This file should be configured before running terraform init

terraform {
  backend "s3" {
    # S3 bucket for storing Terraform state
    bucket = "your-terraform-state-bucket"
    
    # Key for this specific environment/project
    key = "production/terraform.tfstate"
    
    # AWS region where the S3 bucket is located
    region = "us-east-1"
    
    # DynamoDB table for state locking (prevents concurrent modifications)
    dynamodb_table = "terraform-state-lock"
    
    # Enable encryption for state files
    encrypt = true
    
    # Optional: Enable versioning for state files
    # versioning = true
    
    # Optional: Enable server-side encryption with KMS
    # kms_key_id = "arn:aws:kms:us-east-1:123456789012:key/your-kms-key-id"
    
    # Optional: Enable access logging for the S3 bucket
    # access_log_bucket_name = "your-terraform-logs-bucket"
    # access_log_bucket_prefix = "production/"
  }
}

# Note: This backend configuration requires the following resources to exist:
# 1. S3 bucket: your-terraform-state-bucket
# 2. DynamoDB table: terraform-state-lock
# 3. Appropriate IAM permissions for Terraform to access these resources
#
# You can create these resources manually or use the setup-backend.sh script
# in the scripts/ directory to create them automatically.
