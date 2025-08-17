# ECS Module Variables

variable "project_name" {
  description = "Project name for resource naming"
  type        = string
}

variable "environment" {
  description = "Environment name"
  type        = string
}

variable "vpc_id" {
  description = "VPC ID where ECS will be created"
  type        = string
}

variable "private_subnet_ids" {
  description = "List of private subnet IDs for ECS tasks"
  type        = list(string)
}

variable "security_group_ids" {
  description = "List of security group IDs for ECS tasks"
  type        = list(string)
}

variable "alb_target_group_arn" {
  description = "ALB target group ARN for ECS service"
  type        = string
  default     = null
}

variable "app_image" {
  description = "Docker image for the application"
  type        = string
  default     = "nginx:latest"
}

variable "app_port" {
  description = "Port the application listens on"
  type        = number
  default     = 80
}

variable "task_cpu" {
  description = "CPU units for ECS task (1024 = 1 vCPU)"
  type        = number
  default     = 1024
}

variable "task_memory" {
  description = "Memory for ECS task in MiB"
  type        = number
  default     = 2048
}

variable "container_cpu" {
  description = "CPU units for container (1024 = 1 vCPU)"
  type        = number
  default     = 512
}

variable "container_memory" {
  description = "Memory for container in MiB"
  type        = number
  default     = 1024
}

variable "desired_count" {
  description = "Desired number of ECS tasks"
  type        = number
  default     = 2
}

variable "deployment_maximum_percent" {
  description = "Maximum percent for deployment"
  type        = number
  default     = 200
}

variable "deployment_minimum_healthy_percent" {
  description = "Minimum healthy percent for deployment"
  type        = number
  default     = 100
}

variable "health_check_grace_period" {
  description = "Health check grace period in seconds"
  type        = number
  default     = 60
}

variable "health_check_command" {
  description = "Health check command for container"
  type        = list(string)
  default     = ["CMD-SHELL", "curl -f http://localhost:80/ || exit 1"]
}

variable "health_check_interval" {
  description = "Health check interval in seconds"
  type        = number
  default     = 30
}

variable "health_check_timeout" {
  description = "Health check timeout in seconds"
  type        = number
  default     = 5
}

variable "health_check_retries" {
  description = "Health check retries"
  type        = number
  default     = 3
}

variable "health_check_start_period" {
  description = "Health check start period in seconds"
  type        = number
  default     = 60
}

variable "enable_auto_scaling" {
  description = "Enable auto scaling for ECS service"
  type        = bool
  default     = true
}

variable "min_capacity" {
  description = "Minimum capacity for auto scaling"
  type        = number
  default     = 2
}

variable "max_capacity" {
  description = "Maximum capacity for auto scaling"
  type        = number
  default     = 10
}

variable "cpu_target_value" {
  description = "CPU target value for auto scaling"
  type        = number
  default     = 70
}

variable "memory_target_value" {
  description = "Memory target value for auto scaling"
  type        = number
  default     = 80
}

variable "scale_in_cooldown" {
  description = "Scale in cooldown in seconds"
  type        = number
  default     = 300
}

variable "scale_out_cooldown" {
  description = "Scale out cooldown in seconds"
  type        = number
  default     = 60
}

variable "enable_scheduled_scaling" {
  description = "Enable scheduled scaling"
  type        = bool
  default     = false
}

variable "scale_up_schedule" {
  description = "Cron expression for scale up"
  type        = string
  default     = "cron(0 8 * * ? *)"
}

variable "scale_down_schedule" {
  description = "Cron expression for scale down"
  type        = string
  default     = "cron(0 18 * * ? *)"
}

variable "scheduled_scale_up_capacity" {
  description = "Capacity for scheduled scale up"
  type        = number
  default     = 5
}

variable "scheduled_scale_down_capacity" {
  description = "Capacity for scheduled scale down"
  type        = number
  default     = 2
}

variable "enable_service_discovery" {
  description = "Enable service discovery"
  type        = bool
  default     = false
}

variable "enable_service_connect" {
  description = "Enable service connect"
  type        = bool
  default     = false
}

variable "service_connect_services" {
  description = "Service connect services configuration"
  type = list(object({
    port_name = string
    client_alias = optional(list(object({
      port     = number
      dns_name = string
    })))
  }))
  default = []
}

variable "enable_execute_command" {
  description = "Enable ECS Exec"
  type        = bool
  default     = false
}

variable "enable_deployment_circuit_breaker" {
  description = "Enable deployment circuit breaker"
  type        = bool
  default     = true
}

variable "enable_deployment_rollback" {
  description = "Enable deployment rollback"
  type        = bool
  default     = true
}

variable "force_new_deployment" {
  description = "Force new deployment"
  type        = bool
  default     = false
}

variable "container_environment" {
  description = "Environment variables for container"
  type = list(object({
    name  = string
    value = string
  }))
  default = []
}

variable "container_secrets" {
  description = "Secrets for container from AWS Secrets Manager"
  type = list(object({
    name      = string
    valueFrom = string
  }))
  default = []
}

variable "mount_points" {
  description = "Mount points for container volumes"
  type = list(object({
    sourceVolume  = string
    containerPath = string
    readOnly      = optional(bool)
  }))
  default = []
}

variable "volumes" {
  description = "Volume definitions for ECS task"
  type = list(object({
    name = string
    efs_volume_configuration = optional(list(object({
      file_system_id = string
      root_directory = optional(string)
      authorization_config = optional(list(object({
        access_point_id = optional(string)
        iam            = optional(bool)
      })))
    })))
  }))
  default = []
}

variable "ulimits" {
  description = "Ulimits for container"
  type = list(object({
    name      = string
    softLimit = number
    hardLimit = number
  }))
  default = []
}

variable "docker_labels" {
  description = "Docker labels for container"
  type        = map(string)
  default     = {}
}

variable "log_retention_days" {
  description = "CloudWatch log retention in days"
  type        = number
  default     = 30
}

variable "tags" {
  description = "Common tags for all resources"
  type        = map(string)
  default     = {}
}
