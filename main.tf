# Main Terraform configuration for production deployment
terraform {
  required_version = ">= 1.0"
  
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }
  
  # Configure remote state storage (recommended for production)
  backend "s3" {
    bucket = "your-terraform-state-bucket"
    key    = "production/terraform.tfstate"
    region = "us-east-1"
    
    # Enable state locking and consistency checking
    dynamodb_table = "terraform-state-lock"
    encrypt        = true
  }
}

# Configure AWS Provider
provider "aws" {
  region = var.aws_region
  
  # Use AWS credentials from environment variables or IAM roles
  # DO NOT hardcode credentials in production
  
  default_tags {
    tags = {
      Environment = "production"
      Project     = var.project_name
      ManagedBy   = "terraform"
      Owner       = var.team_name
    }
  }
}

# Data sources for existing resources
data "aws_caller_identity" "current" {}
data "aws_region" "current" {}

# VPC Module
module "vpc" {
  source = "./modules/vpc"
  
  environment     = var.environment
  project_name   = var.project_name
  vpc_cidr       = var.vpc_cidr
  azs            = var.availability_zones
  private_subnets = var.private_subnet_cidrs
  public_subnets  = var.public_subnet_cidrs
  
  enable_nat_gateway = true
  single_nat_gateway = false
  enable_vpn_gateway = false
  
  tags = local.common_tags
}

# Security Groups Module
module "security_groups" {
  source = "./modules/security_groups"
  
  vpc_id      = module.vpc.vpc_id
  environment = var.environment
  
  tags = local.common_tags
}

# RDS Module
module "rds" {
  source = "./modules/rds"
  
  project_name       = var.project_name
  environment        = var.environment
  vpc_id             = module.vpc.vpc_id
  private_subnet_ids = module.vpc.private_subnets
  security_group_ids = [module.security_groups.rds_security_group_id]
  
  instance_class    = var.rds_instance_class
  allocated_storage = var.rds_allocated_storage
  engine_version   = var.rds_engine_version
  username         = var.rds_username
  password         = var.rds_password
  db_name          = "appdb"
  engine           = "mysql"
  
  create_secrets_manager_secret = true
  create_random_password        = false
  
  tags = local.common_tags
}

# Application Load Balancer Module
module "alb" {
  source = "./modules/alb"
  
  environment        = var.environment
  vpc_id            = module.vpc.vpc_id
  public_subnet_ids = module.vpc.public_subnets
  security_group_ids = [module.security_groups.alb_security_group_id]
  
  tags = local.common_tags
}

# ECS Cluster Module
module "ecs" {
  source = "./modules/ecs"
  
  environment        = var.environment
  vpc_id            = module.vpc.vpc_id
  private_subnet_ids = module.vpc.private_subnets
  security_group_ids = [module.security_groups.ecs_security_group_id]
  
  alb_target_group_arn = module.alb.target_group_arn
  app_image            = var.app_image
  app_port             = var.app_port
  
  tags = local.common_tags
}

# CloudWatch Logs Module
module "cloudwatch" {
  source = "./modules/cloudwatch"
  
  environment = var.environment
  project_name = var.project_name
  
  tags = local.common_tags
}

# Outputs
output "vpc_id" {
  description = "VPC ID"
  value       = module.vpc.vpc_id
}

output "alb_dns_name" {
  description = "Application Load Balancer DNS name"
  value       = module.alb.alb_dns_name
}

output "rds_endpoint" {
  description = "RDS instance endpoint"
  value       = module.rds.rds_endpoint
}

output "rds_secrets_manager_secret_arn" {
  description = "AWS Secrets Manager secret ARN for RDS credentials"
  value       = module.rds.rds_secrets_manager_secret_arn
}

output "rds_secrets_manager_secret_name" {
  description = "AWS Secrets Manager secret name for RDS credentials"
  value       = module.rds.rds_secrets_manager_secret_name
}

output "ecs_cluster_name" {
  description = "ECS cluster name"
  value       = module.ecs.cluster_name
}
