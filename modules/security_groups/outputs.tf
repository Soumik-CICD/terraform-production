# Security Groups Module Outputs

output "alb_security_group_id" {
  description = "ALB security group ID"
  value       = aws_security_group.alb.id
}

output "ecs_security_group_id" {
  description = "ECS security group ID"
  value       = aws_security_group.ecs.id
}

output "rds_security_group_id" {
  description = "RDS security group ID"
  value       = aws_security_group.rds.id
}

output "redis_security_group_id" {
  description = "Redis security group ID (if enabled)"
  value       = var.enable_redis ? aws_security_group.redis[0].id : null
}

output "bastion_security_group_id" {
  description = "Bastion host security group ID (if enabled)"
  value       = var.enable_bastion ? aws_security_group.bastion[0].id : null
}

output "alb_security_group_arn" {
  description = "ALB security group ARN"
  value       = aws_security_group.alb.arn
}

output "ecs_security_group_arn" {
  description = "ECS security group ARN"
  value       = aws_security_group.ecs.arn
}

output "rds_security_group_arn" {
  description = "RDS security group ARN"
  value       = aws_security_group.rds.arn
}

output "redis_security_group_arn" {
  description = "Redis security group ARN (if enabled)"
  value       = var.enable_redis ? aws_security_group.redis[0].arn : null
}

output "bastion_security_group_arn" {
  description = "Bastion host security group ARN (if enabled)"
  value       = var.enable_bastion ? aws_security_group.bastion[0].arn : null
}
