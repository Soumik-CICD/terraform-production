# Production Environment Configuration
# This file contains production-specific values for the Terraform configuration

# Environment Configuration
environment = "production"
project_name = "my-app"
team_name = "devops"

# AWS Configuration
aws_region = "us-east-1"

# VPC Configuration
vpc_cidr = "10.0.0.0/16"
availability_zones = ["us-east-1a", "us-east-1b", "us-east-1c"]
private_subnet_cidrs = ["10.0.1.0/24", "10.0.2.0/24", "10.0.3.0/24"]
public_subnet_cidrs = ["10.0.101.0/24", "10.0.102.0/24", "10.0.103.0/24"]

# RDS Configuration
rds_instance_class = "db.t3.large"
rds_allocated_storage = 200
rds_engine_version = "8.0"
rds_username = "admin"
# rds_password should be provided via environment variable or AWS Secrets Manager

# Application Configuration
app_image = "123456789012.dkr.ecr.us-east-1.amazonaws.com/my-app:latest"
app_port = 8080
app_count = 3

# Scaling Configuration
min_capacity = 3
max_capacity = 15

# Monitoring Configuration
enable_cloudwatch_alarms = true
enable_xray_tracing = true

# Backup Configuration
enable_backups = true
backup_retention_period = 35

# Security Configuration
enable_encryption = true
enable_ssl = true
certificate_arn = "arn:aws:acm:us-east-1:123456789012:certificate/your-certificate-id"

# Domain Configuration
domain_name = "app.yourdomain.com"
route53_zone_id = "Z1234567890ABCDEFGHIJ"

# WAF Configuration
enable_waf = true
waf_web_acl_arn = "arn:aws:wafv2:us-east-1:123456789012:regional/webacl/your-waf-id"

# Log Analysis Configuration
enable_log_analysis = true
log_analysis_lambda_arn = "arn:aws:lambda:us-east-1:123456789012:function:log-analysis"

# CloudWatch Configuration
enable_log_metrics = true
enable_cloudwatch_insights = true

# ECS Configuration
task_cpu = 1024
task_memory = 2048
container_cpu = 512
container_memory = 1024
desired_count = 3
deployment_maximum_percent = 200
deployment_minimum_healthy_percent = 100
health_check_grace_period = 60

# Auto Scaling Configuration
cpu_target_value = 70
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
enable_stickiness = true
stickiness_duration = 86400
idle_timeout = 60
enable_access_logs = true

# Redis Configuration (if using ElastiCache)
enable_redis = false

# Bastion Host Configuration
enable_bastion = false
bastion_allowed_ips = ["10.0.0.0/8"]

# Service Discovery Configuration
enable_service_discovery = true
enable_service_connect = true

# Deployment Configuration
enable_deployment_circuit_breaker = true
enable_deployment_rollback = true
force_new_deployment = false

# Scheduled Scaling Configuration
enable_scheduled_scaling = false
scale_up_schedule = "cron(0 8 * * ? *)"
scale_down_schedule = "cron(0 18 * * ? *)"
scheduled_scale_up_capacity = 5
scheduled_scale_down_capacity = 2

# ECS Exec Configuration
enable_execute_command = true

# Container Environment Variables
container_environment = [
  {
    name  = "NODE_ENV"
    value = "production"
  },
  {
    name  = "LOG_LEVEL"
    value = "info"
  },
  {
    name  = "API_VERSION"
    value = "v1"
  }
]

# Container Secrets (should be managed via AWS Secrets Manager)
container_secrets = [
  {
    name      = "DB_PASSWORD"
    valueFrom = "arn:aws:secretsmanager:us-east-1:123456789012:secret:my-app/db-password"
  },
  {
    name      = "API_KEY"
    valueFrom = "arn:aws:secretsmanager:us-east-1:123456789012:secret:my-app/api-key"
  }
]

# CloudWatch Alarm Actions
alarm_actions = [
  "arn:aws:sns:us-east-1:123456789012:production-alerts"
]
ok_actions = [
  "arn:aws:sns:us-east-1:123456789012:production-alerts"
]

# Log Retention
log_retention_days = 90

# RDS Module Configuration
create_secrets_manager_secret = true
create_random_password = false
create_read_replica = true
multi_az = true
deletion_protection = true
performance_insights_enabled = true
enable_cloudwatch_alarms = true

# VPC Module Configuration
enable_nat_gateway = true
single_nat_gateway = false
enable_vpn_gateway = false

# ECS Module Configuration
enable_service_discovery = true
enable_execute_command = true
enable_container_insights = true
