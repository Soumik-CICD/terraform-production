# Development Environment Configuration
# This file contains development-specific values for the Terraform configuration

# Environment Configuration
environment = "development"
project_name = "my-app"
team_name = "devops"

# AWS Configuration
aws_region = "us-east-1"

# VPC Configuration
vpc_cidr = "10.1.0.0/16"
availability_zones = ["us-east-1a", "us-east-1b"]
private_subnet_cidrs = ["10.1.1.0/24", "10.1.2.0/24"]
public_subnet_cidrs = ["10.1.101.0/24", "10.1.102.0/24"]

# RDS Configuration
rds_instance_class = "db.t3.micro"
rds_allocated_storage = 20
rds_engine_version = "8.0"
rds_username = "admin"
# rds_password should be provided via environment variable or AWS Secrets Manager

# Application Configuration
app_image = "123456789012.dkr.ecr.us-east-1.amazonaws.com/my-app:dev"
app_port = 8080
app_count = 1

# Scaling Configuration
min_capacity = 1
max_capacity = 3

# Monitoring Configuration
enable_cloudwatch_alarms = false
enable_xray_tracing = false

# Backup Configuration
enable_backups = false
backup_retention_period = 1

# Security Configuration
enable_encryption = true
enable_ssl = false
certificate_arn = ""

# Domain Configuration
domain_name = "dev.yourdomain.com"
route53_zone_id = "Z1234567890ABCDEFGHIJ"

# WAF Configuration
enable_waf = false
waf_web_acl_arn = ""

# Log Analysis Configuration
enable_log_analysis = false
log_analysis_lambda_arn = ""

# CloudWatch Configuration
enable_log_metrics = false
enable_cloudwatch_insights = false

# ECS Configuration
task_cpu = 512
task_memory = 1024
container_cpu = 256
container_memory = 512
desired_count = 1
deployment_maximum_percent = 200
deployment_minimum_healthy_percent = 100
health_check_grace_period = 60

# Auto Scaling Configuration
cpu_target_value = 80
memory_target_value = 80
scale_in_cooldown = 300
scale_out_cooldown = 60

# Health Check Configuration
health_check_command = ["CMD-SHELL", "curl -f http://localhost:8080/health || exit 1"]
health_check_interval = 30
health_check_timeout = 5
health_check_retries = 3
health_check_start_period = 60

# ALB Configuration
target_port = 8080
target_protocol = "HTTP"
health_check_path = "/health"
health_check_protocol = "HTTP"
health_check_interval = 30
health_check_timeout = 5
health_check_healthy_threshold = 2
health_check_unhealthy_threshold = 3
health_check_matcher = "200"
enable_stickiness = false
stickiness_duration = 86400
idle_timeout = 60
enable_access_logs = false

# RDS Module Configuration
create_secrets_manager_secret = true
create_random_password = true
create_read_replica = false
multi_az = false
deletion_protection = false
performance_insights_enabled = false
enable_cloudwatch_alarms = false

# VPC Module Configuration
enable_nat_gateway = true
single_nat_gateway = true
enable_vpn_gateway = false

# ECS Module Configuration
enable_service_discovery = false
enable_execute_command = true
enable_container_insights = false
