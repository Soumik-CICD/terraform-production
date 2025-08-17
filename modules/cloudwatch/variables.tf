variable "project_name" {
  description = "Name of the project"
  type        = string
}

variable "environment" {
  description = "Environment name (e.g., production, staging)"
  type        = string
}

variable "ecs_cluster_name" {
  description = "Name of the ECS cluster"
  type        = string
}

variable "ecs_service_name" {
  description = "Name of the ECS service"
  type        = string
}

variable "rds_instance_id" {
  description = "ID of the RDS instance"
  type        = string
}

variable "alb_arn_suffix" {
  description = "ARN suffix of the Application Load Balancer"
  type        = string
}

variable "target_group_arn_suffix" {
  description = "ARN suffix of the ALB target group"
  type        = string
}

variable "enable_application_logs" {
  description = "Enable CloudWatch log group for application logs"
  type        = bool
  default     = true
}

variable "application_log_retention_days" {
  description = "Retention period for application logs in days"
  type        = number
  default     = 30
}

variable "application_log_kms_key_id" {
  description = "KMS key ID for encrypting application logs"
  type        = string
  default     = null
}

variable "enable_system_logs" {
  description = "Enable CloudWatch log group for system logs"
  type        = bool
  default     = true
}

variable "system_log_retention_days" {
  description = "Retention period for system logs in days"
  type        = number
  default     = 90
}

variable "system_log_kms_key_id" {
  description = "KMS key ID for encrypting system logs"
  type        = string
  default     = null
}

variable "enable_security_logs" {
  description = "Enable CloudWatch log group for security logs"
  type        = bool
  default     = true
}

variable "security_log_retention_days" {
  description = "Retention period for security logs in days"
  type        = number
  default     = 365
}

variable "security_log_kms_key_id" {
  description = "KMS key ID for encrypting security logs"
  type        = string
  default     = null
}

variable "enable_dashboard" {
  description = "Enable CloudWatch dashboard"
  type        = bool
  default     = true
}

variable "dashboard_period" {
  description = "Period for dashboard metrics in seconds"
  type        = number
  default     = 300
}

variable "enable_ecs_alarms" {
  description = "Enable CloudWatch alarms for ECS"
  type        = bool
  default     = true
}

variable "ecs_cpu_utilization_threshold" {
  description = "CPU utilization threshold for ECS alarms (percentage)"
  type        = number
  default     = 80
}

variable "ecs_memory_utilization_threshold" {
  description = "Memory utilization threshold for ECS alarms (percentage)"
  type        = number
  default     = 80
}

variable "ecs_error_rate_threshold" {
  description = "Error rate threshold for ECS alarms (percentage)"
  type        = number
  default     = 5
}

variable "ecs_response_time_threshold" {
  description = "Response time threshold for ECS alarms (milliseconds)"
  type        = number
  default     = 1000
}

variable "enable_rds_alarms" {
  description = "Enable CloudWatch alarms for RDS"
  type        = bool
  default     = true
}

variable "rds_cpu_utilization_threshold" {
  description = "CPU utilization threshold for RDS alarms (percentage)"
  type        = number
  default     = 80
}

variable "rds_free_storage_space_threshold" {
  description = "Free storage space threshold for RDS alarms (GB)"
  type        = number
  default     = 10
}

variable "rds_connections_threshold" {
  description = "Database connections threshold for RDS alarms"
  type        = number
  default     = 100
}

variable "rds_replica_lag_threshold" {
  description = "Replica lag threshold for RDS alarms (seconds)"
  type        = number
  default     = 300
}

variable "enable_alb_alarms" {
  description = "Enable CloudWatch alarms for ALB"
  type        = bool
  default     = true
}

variable "alb_5xx_error_threshold" {
  description = "5XX error threshold for ALB alarms (count)"
  type        = number
  default     = 10
}

variable "alb_target_response_time_threshold" {
  description = "Target response time threshold for ALB alarms (seconds)"
  type        = number
  default     = 5
}

variable "alb_target_connection_error_threshold" {
  description = "Target connection error threshold for ALB alarms (count)"
  type        = number
  default     = 5
}

variable "enable_log_metric_filters" {
  description = "Enable CloudWatch log metric filters"
  type        = bool
  default     = true
}

variable "enable_error_log_filter" {
  description = "Enable log metric filter for error logs"
  type        = bool
  default     = true
}

variable "enable_warning_log_filter" {
  description = "Enable log metric filter for warning logs"
  type        = bool
  default     = true
}

variable "enable_critical_log_filter" {
  description = "Enable log metric filter for critical logs"
  type        = bool
  default     = true
}

variable "enable_event_rules" {
  description = "Enable CloudWatch event rules"
  type        = bool
  default     = true
}

variable "enable_log_analysis_lambda" {
  description = "Enable CloudWatch event rule for log analysis Lambda"
  type        = bool
  default     = false
}

variable "log_analysis_lambda_arn" {
  description = "ARN of the log analysis Lambda function"
  type        = string
  default     = null
}

variable "enable_sns_notifications" {
  description = "Enable SNS notifications for CloudWatch events"
  type        = bool
  default     = false
}

variable "sns_topic_arn" {
  description = "ARN of the SNS topic for notifications"
  type        = string
  default     = null
}

variable "alarm_actions" {
  description = "List of ARNs for alarm actions (SNS topics, etc.)"
  type        = list(string)
  default     = []
}

variable "ok_actions" {
  description = "List of ARNs for OK actions (SNS topics, etc.)"
  type        = list(string)
  default     = []
}

variable "insufficient_data_actions" {
  description = "List of ARNs for insufficient data actions (SNS topics, etc.)"
  type        = list(string)
  default     = []
}

variable "evaluation_periods" {
  description = "Number of evaluation periods for alarms"
  type        = number
  default     = 2
}

variable "datapoints_to_alarm" {
  description = "Number of datapoints that must be in ALARM state to trigger alarm"
  type        = number
  default     = 2
}

variable "alarm_description" {
  description = "Description for CloudWatch alarms"
  type        = string
  default     = "Automatically created by Terraform"
}

variable "tags" {
  description = "Additional tags for resources"
  type        = map(string)
  default     = {}
}
