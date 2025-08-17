# Local values for common tags and computed values

locals {
  # Common tags applied to all resources
  common_tags = {
    Environment = var.environment
    Project     = var.project_name
    ManagedBy   = "terraform"
    Owner       = var.team_name
    CostCenter  = "engineering"
    Backup      = var.enable_backups ? "true" : "false"
    Encryption  = var.enable_encryption ? "true" : "false"
  }
  
  # Resource naming convention
  name_prefix = "${var.project_name}-${var.environment}"
  
  # VPC naming
  vpc_name = "${local.name_prefix}-vpc"
  
  # Subnet naming
  private_subnet_names = [
    for i, cidr in var.private_subnet_cidrs : "${local.name_prefix}-private-${var.availability_zones[i]}"
  ]
  
  public_subnet_names = [
    for i, cidr in var.public_subnet_cidrs : "${local.name_prefix}-public-${var.availability_zones[i]}"
  ]
  
  # Security group naming
  alb_sg_name = "${local.name_prefix}-alb-sg"
  ecs_sg_name = "${local.name_prefix}-ecs-sg"
  rds_sg_name = "${local.name_prefix}-rds-sg"
  
  # RDS naming
  rds_name = "${local.name_prefix}-rds"
  
  # ECS naming
  ecs_cluster_name = "${local.name_prefix}-cluster"
  ecs_service_name = "${local.name_prefix}-service"
  ecs_task_family = "${local.name_prefix}-task"
  
  # ALB naming
  alb_name = "${local.name_prefix}-alb"
  target_group_name = "${local.name_prefix}-tg"
  
  # CloudWatch naming
  log_group_name = "/aws/ecs/${local.name_prefix}"
  
  # Current timestamp for resource versioning
  timestamp = formatdate("YYYY-MM-DD-hhmm", timestamp())
  
  # Availability zone mapping for subnets
  az_subnet_map = {
    for i, az in var.availability_zones : az => {
      private_subnet_cidr = var.private_subnet_cidrs[i]
      public_subnet_cidr  = var.public_subnet_cidrs[i]
      private_subnet_name = local.private_subnet_names[i]
      public_subnet_name  = local.public_subnet_names[i]
    }
  }
}
