# QA Environment Configuration
# This file contains QA-specific values for the Terraform configuration

# Environment Configuration
environment = "qa"
project_name = "my-app"
team_name = "devops"

# AWS Configuration
aws_region = "us-east-1"

# VPC Configuration
vpc_cidr = "10.2.0.0/16"
availability_zones = ["us-east-1a", "us-east-1b"]
private_subnet_cidrs = ["10.2.1.0/24", "10.2.2.0/24"]
public_subnet_cidrs = ["10.2.101.0/24", "10.2.102.0/24"]

# RDS Configuration
rds_instance_class = "db.t3.small"
rds_allocated_storage = 50
rds_engine_version = "8.0"
rds_username = "admin"
# rds_password should be provided via environment variable or AWS Secrets Manager

# Application Configuration
app_image = "123456789012.dkr.ecr.us-east-1.amazonaws.com/my-app:qa"
app_port = 8080
app_count = 2

# Scaling Configuration
min_capacity = 2
max_capacity = 5

# Monitoring Configuration
enable_cloudwatch_alarms = true
enable_xray_tracing = false

# Backup Configuration
enable_backups = true
backup_retention_period = 7

# Security Configuration
enable_encryption = true
enable_ssl = false
certificate_arn = ""

# Domain Configuration
domain_name = "qa.yourdomain.com"
route53_zone_id = "Z1234567890ABCDEFGHIJ"

# WAF Configuration
enable_waf = false
waf_web_acl_arn = ""

# Log Analysis Configuration
enable_log_analysis = false
log_analysis_lambda_arn = ""

# CloudWatch Configuration
enable_log_metrics = true
enable_cloudwatch_insights = false

# ECS Configuration
task_cpu = 1024
task_memory = 2048
container_cpu = 512
container_memory = 1024
desired_count = 2
deployment_maximum_percent = 200
deployment_minimum_healthy_percent = 100
health_check_grace_period = 60

# Auto Scaling Configuration
cpu_target_value = 75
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
enable_access_logs = true

# RDS Module Configuration
create_secrets_manager_secret = true
create_random_password = true
create_read_replica = false
multi_az = false
deletion_protection = false
performance_insights_enabled = true
enable_cloudwatch_alarms = true

# VPC Module Configuration
enable_nat_gateway = true
single_nat_gateway = true
enable_vpn_gateway = false

# ECS Module Configuration
enable_service_discovery = false
enable_execute_command = true
enable_container_insights = true
