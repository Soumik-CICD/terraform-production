# ECS Module - Main configuration

# ECS Cluster
resource "aws_ecs_cluster" "main" {
  name = "${var.project_name}-${var.environment}-cluster"
  
  setting {
    name  = "containerInsights"
    value = "enabled"
  }
  
  configuration {
    execute_command_configuration {
      logging = "DEFAULT"
    }
  }
  
  tags = merge(var.tags, {
    Name = "${var.project_name}-${var.environment}-cluster"
  })
}

# CloudWatch Log Group for ECS Tasks
resource "aws_cloudwatch_log_group" "ecs" {
  name              = "/aws/ecs/${var.project_name}-${var.environment}"
  retention_in_days = var.log_retention_days
  
  tags = var.tags
}

# ECS Task Definition
resource "aws_ecs_task_definition" "main" {
  family                   = "${var.project_name}-${var.environment}-task"
  network_mode             = "awsvpc"
  requires_compatibilities = ["FARGATE"]
  cpu                      = var.task_cpu
  memory                   = var.task_memory
  execution_role_arn       = aws_iam_role.ecs_execution_role.arn
  task_role_arn            = aws_iam_role.ecs_task_role.arn
  
  # Container definitions
  container_definitions = jsonencode([
    {
      name  = "${var.project_name}-${var.environment}-container"
      image = var.app_image
      
      portMappings = [
        {
          containerPort = var.app_port
          protocol      = "tcp"
        }
      ]
      
      environment = var.container_environment
      secrets     = var.container_secrets
      
      logConfiguration = {
        logDriver = "awslogs"
        options = {
          awslogs-group         = aws_cloudwatch_log_group.ecs.name
          awslogs-region        = data.aws_region.current.name
          awslogs-stream-prefix = "ecs"
        }
      }
      
      # Health check configuration
      healthCheck = {
        command     = var.health_check_command
        interval    = var.health_check_interval
        timeout     = var.health_check_timeout
        retries     = var.health_check_retries
        startPeriod = var.health_check_start_period
      }
      
      # Resource limits
      cpu    = var.container_cpu
      memory = var.container_memory
      
      # Essential for primary container
      essential = true
      
      # Mount points for volumes (if any)
      mountPoints = var.mount_points
      
      # Ulimits (if needed)
      ulimits = var.ulimits
      
      # Docker labels
      dockerLabels = var.docker_labels
    }
  ])
  
  # Volume configuration (if needed)
  dynamic "volume" {
    for_each = var.volumes
    content {
      name = volume.value.name
      
      dynamic "efs_volume_configuration" {
        for_each = lookup(volume.value, "efs_volume_configuration", [])
        content {
          file_system_id = efs_volume_configuration.value.file_system_id
          root_directory = lookup(efs_volume_configuration.value, "root_directory", "/")
          
          dynamic "authorization_config" {
            for_each = lookup(efs_volume_configuration.value, "authorization_config", [])
            content {
              access_point_id = lookup(authorization_config.value, "access_point_id", null)
              iam            = lookup(authorization_config.value, "iam", false)
            }
          }
        }
      }
    }
  }
  
  tags = var.tags
}

# ECS Service
resource "aws_ecs_service" "main" {
  name            = "${var.project_name}-${var.environment}-service"
  cluster         = aws_ecs_cluster.main.id
  task_definition = aws_ecs_task_definition.main.arn
  desired_count   = var.desired_count
  launch_type     = "FARGATE"
  
  # Network configuration
  network_configuration {
    subnets          = var.private_subnet_ids
    security_groups  = var.security_group_ids
    assign_public_ip = false
  }
  
  # Load balancer configuration
  dynamic "load_balancer" {
    for_each = var.alb_target_group_arn != null ? [1] : []
    content {
      target_group_arn = var.alb_target_group_arn
      container_name   = "${var.project_name}-${var.environment}-container"
      container_port   = var.app_port
    }
  }
  
  # Service discovery (if enabled)
  dynamic "service_registries" {
    for_each = var.enable_service_discovery ? [1] : []
    content {
      registry_arn = aws_service_discovery_service.main[0].arn
    }
  }
  
  # Deployment configuration
  deployment_maximum_percent         = var.deployment_maximum_percent
  deployment_minimum_healthy_percent = var.deployment_minimum_healthy_percent
  
  # Health check grace period
  health_check_grace_period_seconds = var.health_check_grace_period
  
  # Enable ECS Exec
  enable_execute_command = var.enable_execute_command
  
  # Service connect (if enabled)
  dynamic "service_connect_configuration" {
    for_each = var.enable_service_connect ? [1] : []
    content {
      enabled = true
      
      dynamic "service" {
        for_each = var.service_connect_services
        content {
          port_name = service.value.port_name
          
          dynamic "client_alias" {
            for_each = lookup(service.value, "client_alias", [])
            content {
              port     = client_alias.value.port
              dns_name = client_alias.value.dns_name
            }
          }
        }
      }
    }
  }
  
  # Deployment circuit breaker
  deployment_circuit_breaker {
    enable   = var.enable_deployment_circuit_breaker
    rollback = var.enable_deployment_rollback
  }
  
  # Force new deployment
  force_new_deployment = var.force_new_deployment
  
  tags = var.tags
  
  depends_on = [
    aws_ecs_task_definition.main,
    aws_cloudwatch_log_group.ecs
  ]
}

# Service Discovery Namespace (if enabled)
resource "aws_service_discovery_private_dns_namespace" "main" {
  count = var.enable_service_discovery ? 1 : 0
  
  name        = "${var.project_name}.${var.environment}.local"
  description = "Service discovery namespace for ${var.project_name}-${var.environment}"
  vpc         = var.vpc_id
  
  tags = var.tags
}

# Service Discovery Service (if enabled)
resource "aws_service_discovery_service" "main" {
  count = var.enable_service_discovery ? 1 : 0
  
  name = "${var.project_name}-${var.environment}-service"
  
  dns_config {
    namespace_id = aws_service_discovery_private_dns_namespace.main[0].id
    
    dns_records {
      ttl  = 10
      type = "A"
    }
    
    routing_policy = "MULTIVALUE"
  }
  
  health_check_custom_config {
    failure_threshold = 1
  }
  
  tags = var.tags
}

# Application Auto Scaling Target
resource "aws_appautoscaling_target" "ecs" {
  count = var.enable_auto_scaling ? 1 : 0
  
  max_capacity       = var.max_capacity
  min_capacity       = var.min_capacity
  resource_id        = "service/${aws_ecs_cluster.main.name}/${aws_ecs_service.main.name}"
  scalable_dimension = "ecs:service:DesiredCount"
  service_namespace  = "ecs"
}

# CPU Utilization Auto Scaling Policy
resource "aws_appautoscaling_policy" "cpu" {
  count = var.enable_auto_scaling ? 1 : 0
  
  name               = "${var.project_name}-${var.environment}-cpu-scaling"
  policy_type        = "TargetTrackingScaling"
  resource_id        = aws_appautoscaling_target.ecs[0].resource_id
  scalable_dimension = aws_appautoscaling_target.ecs[0].scalable_dimension
  service_namespace  = aws_appautoscaling_target.ecs[0].service_namespace
  
  target_tracking_scaling_policy_configuration {
    predefined_metric_specification {
      predefined_metric_type = "ECSServiceAverageCPUUtilization"
    }
    
    target_value       = var.cpu_target_value
    scale_in_cooldown  = var.scale_in_cooldown
    scale_out_cooldown = var.scale_out_cooldown
  }
}

# Memory Utilization Auto Scaling Policy
resource "aws_appautoscaling_policy" "memory" {
  count = var.enable_auto_scaling ? 1 : 0
  
  name               = "${var.project_name}-${var.environment}-memory-scaling"
  policy_type        = "TargetTrackingScaling"
  resource_id        = aws_appautoscaling_target.ecs[0].resource_id
  scalable_dimension = aws_appautoscaling_target.ecs[0].scalable_dimension
  service_namespace  = aws_appautoscaling_target.ecs[0].service_namespace
  
  target_tracking_scaling_policy_configuration {
    predefined_metric_specification {
      predefined_metric_type = "ECSServiceAverageMemoryUtilization"
    }
    
    target_value       = var.memory_target_value
    scale_in_cooldown  = var.scale_in_cooldown
    scale_out_cooldown = var.scale_out_cooldown
  }
}

# Scheduled Auto Scaling (if enabled)
resource "aws_appautoscaling_scheduled_action" "scale_up" {
  count = var.enable_scheduled_scaling ? 1 : 0
  
  name               = "${var.project_name}-${var.environment}-scale-up"
  resource_id        = aws_appautoscaling_target.ecs[0].resource_id
  scalable_dimension = aws_appautoscaling_target.ecs[0].scalable_dimension
  service_namespace  = aws_appautoscaling_target.ecs[0].service_namespace
  
  scalable_target_action {
    max_capacity = var.scheduled_scale_up_capacity
  }
  
  schedule = var.scale_up_schedule
}

resource "aws_appautoscaling_scheduled_action" "scale_down" {
  count = var.enable_scheduled_scaling ? 1 : 0
  
  name               = "${var.project_name}-${var.environment}-scale-down"
  resource_id        = aws_appautoscaling_target.ecs[0].resource_id
  scalable_dimension = aws_appautoscaling_target.ecs[0].scalable_dimension
  service_namespace  = aws_appautoscaling_target.ecs[0].service_namespace
  
  scalable_target_action {
    min_capacity = var.scheduled_scale_down_capacity
  }
  
  schedule = var.scale_down_schedule
}
