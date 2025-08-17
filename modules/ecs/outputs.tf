# ECS Module Outputs

output "cluster_id" {
  description = "ECS cluster ID"
  value       = aws_ecs_cluster.main.id
}

output "cluster_name" {
  description = "ECS cluster name"
  value       = aws_ecs_cluster.main.name
}

output "cluster_arn" {
  description = "ECS cluster ARN"
  value       = aws_ecs_cluster.main.arn
}

output "service_id" {
  description = "ECS service ID"
  value       = aws_ecs_service.main.id
}

output "service_name" {
  description = "ECS service name"
  value       = aws_ecs_service.main.name
}

output "service_arn" {
  description = "ECS service ARN"
  value       = aws_ecs_service.main.arn
}

output "task_definition_arn" {
  description = "ECS task definition ARN"
  value       = aws_ecs_task_definition.main.arn
}

output "task_definition_family" {
  description = "ECS task definition family"
  value       = aws_ecs_task_definition.main.family
}

output "task_definition_revision" {
  description = "ECS task definition revision"
  value       = aws_ecs_task_definition.main.revision
}

output "cloudwatch_log_group_name" {
  description = "CloudWatch log group name for ECS tasks"
  value       = aws_cloudwatch_log_group.ecs.name
}

output "cloudwatch_log_group_arn" {
  description = "CloudWatch log group ARN for ECS tasks"
  value       = aws_cloudwatch_log_group.ecs.arn
}

output "service_discovery_namespace_id" {
  description = "Service discovery namespace ID (if enabled)"
  value       = var.enable_service_discovery ? aws_service_discovery_private_dns_namespace.main[0].id : null
}

output "service_discovery_namespace_arn" {
  description = "Service discovery namespace ARN (if enabled)"
  value       = var.enable_service_discovery ? aws_service_discovery_private_dns_namespace.main[0].arn : null
}

output "service_discovery_service_id" {
  description = "Service discovery service ID (if enabled)"
  value       = var.enable_service_discovery ? aws_service_discovery_service.main[0].id : null
}

output "service_discovery_service_arn" {
  description = "Service discovery service ARN (if enabled)"
  value       = var.enable_service_discovery ? aws_service_discovery_service.main[0].arn : null
}

output "auto_scaling_target_id" {
  description = "Application auto scaling target ID (if enabled)"
  value       = var.enable_auto_scaling ? aws_appautoscaling_target.ecs[0].id : null
}

output "auto_scaling_target_arn" {
  description = "Application auto scaling target ARN (if enabled)"
  value       = var.enable_auto_scaling ? aws_appautoscaling_target.ecs[0].arn : null
}

output "cpu_scaling_policy_id" {
  description = "CPU scaling policy ID (if enabled)"
  value       = var.enable_auto_scaling ? aws_appautoscaling_policy.cpu[0].id : null
}

output "cpu_scaling_policy_arn" {
  description = "CPU scaling policy ARN (if enabled)"
  value       = var.enable_auto_scaling ? aws_appautoscaling_policy.cpu[0].arn : null
}

output "memory_scaling_policy_id" {
  description = "Memory scaling policy ID (if enabled)"
  value       = var.enable_auto_scaling ? aws_appautoscaling_policy.memory[0].id : null
}

output "memory_scaling_policy_arn" {
  description = "Memory scaling policy ARN (if enabled)"
  value       = var.enable_auto_scaling ? aws_appautoscaling_policy.memory[0].arn : null
}

output "scheduled_scale_up_action_id" {
  description = "Scheduled scale up action ID (if enabled)"
  value       = var.enable_scheduled_scaling ? aws_appautoscaling_scheduled_action.scale_up[0].id : null
}

output "scheduled_scale_down_action_id" {
  description = "Scheduled scale down action ID (if enabled)"
  value       = var.enable_scheduled_scaling ? aws_appautoscaling_scheduled_action.scale_down[0].id : null
}

output "execution_role_arn" {
  description = "ECS execution role ARN"
  value       = aws_iam_role.ecs_execution_role.arn
}

output "task_role_arn" {
  description = "ECS task role ARN"
  value       = aws_iam_role.ecs_task_role.arn
}

output "execution_role_name" {
  description = "ECS execution role name"
  value       = aws_iam_role.ecs_execution_role.name
}

output "task_role_name" {
  description = "ECS task role name"
  value       = aws_iam_role.ecs_task_role.name
}
