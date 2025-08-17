# Common Environment Configuration
# This file contains shared values across all environments

# Project Configuration
project_name = "my-app"
team_name = "devops"

# AWS Configuration
aws_region = "us-east-1"

# Common Tags
common_tags = {
  Project     = "my-app"
  ManagedBy   = "terraform"
  Owner       = "devops"
  CostCenter  = "engineering"
  DataClass   = "internal"
}

# Common Application Configuration
app_port = 8080
health_check_path = "/health"
health_check_protocol = "HTTP"
health_check_interval = 30
health_check_timeout = 5
health_check_healthy_threshold = 2
health_check_unhealthy_threshold = 3
health_check_matcher = "200"

# Common Health Check Configuration
health_check_command = ["CMD-SHELL", "curl -f http://localhost:8080/health || exit 1"]
health_check_start_period = 60

# Common ECS Configuration
deployment_maximum_percent = 200
deployment_minimum_healthy_percent = 100
health_check_grace_period = 60

# Common Auto Scaling Configuration
scale_in_cooldown = 300
scale_out_cooldown = 60

# Common ALB Configuration
target_port = 8080
target_protocol = "HTTP"
idle_timeout = 60

# Common Security Configuration
enable_encryption = true

# Common RDS Configuration
rds_engine_version = "8.0"
rds_username = "admin"

# Common VPC Configuration
enable_vpn_gateway = false
