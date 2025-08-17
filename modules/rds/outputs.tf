# RDS Module Outputs

output "rds_instance_id" {
  description = "RDS instance ID"
  value       = aws_db_instance.main.id
}

output "rds_endpoint" {
  description = "RDS instance endpoint"
  value       = aws_db_instance.main.endpoint
}

output "rds_port" {
  description = "RDS instance port"
  value       = aws_db_instance.main.port
}

output "rds_arn" {
  description = "RDS instance ARN"
  value       = aws_db_instance.main.arn
}

output "rds_identifier" {
  description = "RDS instance identifier"
  value       = aws_db_instance.main.identifier
}

output "rds_engine" {
  description = "RDS engine"
  value       = aws_db_instance.main.engine
}

output "rds_engine_version" {
  description = "RDS engine version"
  value       = aws_db_instance.main.engine_version
}

output "rds_instance_class" {
  description = "RDS instance class"
  value       = aws_db_instance.main.instance_class
}

output "rds_allocated_storage" {
  description = "RDS allocated storage"
  value       = aws_db_instance.main.allocated_storage
}

output "rds_storage_encrypted" {
  description = "RDS storage encryption status"
  value       = aws_db_instance.main.storage_encrypted
}

output "rds_multi_az" {
  description = "RDS Multi-AZ status"
  value       = aws_db_instance.main.multi_az
}

output "rds_availability_zone" {
  description = "RDS availability zone"
  value       = aws_db_instance.main.availability_zone
}

output "rds_subnet_group_name" {
  description = "RDS subnet group name"
  value       = aws_db_subnet_group.main.name
}

output "rds_subnet_group_arn" {
  description = "RDS subnet group ARN"
  value       = aws_db_subnet_group.main.arn
}

output "rds_parameter_group_name" {
  description = "RDS parameter group name"
  value       = aws_db_parameter_group.main.name
}

output "rds_parameter_group_arn" {
  description = "RDS parameter group ARN"
  value       = aws_db_parameter_group.main.arn
}

output "rds_option_group_name" {
  description = "RDS option group name (if created)"
  value       = var.create_option_group ? aws_db_option_group.main[0].name : null
}

output "rds_option_group_arn" {
  description = "RDS option group ARN (if created)"
  value       = var.create_option_group ? aws_db_option_group.main[0].arn : null
}

output "rds_read_replica_id" {
  description = "RDS read replica ID (if created)"
  value       = var.create_read_replica ? aws_db_instance.read_replica[0].id : null
}

output "rds_read_replica_endpoint" {
  description = "RDS read replica endpoint (if created)"
  value       = var.create_read_replica ? aws_db_instance.read_replica[0].endpoint : null
}

output "rds_read_replica_arn" {
  description = "RDS read replica ARN (if created)"
  value       = var.create_read_replica ? aws_db_instance.read_replica[0].arn : null
}

output "rds_password" {
  description = "RDS password (if randomly generated)"
  value       = var.create_random_password ? random_password.rds_password[0].result : null
  sensitive   = true
}

output "rds_cloudwatch_alarms" {
  description = "CloudWatch alarm ARNs for RDS"
  value = var.enable_cloudwatch_alarms ? [
    aws_cloudwatch_metric_alarm.cpu_utilization[0].arn,
    aws_cloudwatch_metric_alarm.free_storage_space[0].arn,
    aws_cloudwatch_metric_alarm.database_connections[0].arn
  ] : []
}

output "rds_secrets_manager_secret_arn" {
  description = "AWS Secrets Manager secret ARN for RDS credentials"
  value       = var.create_secrets_manager_secret ? aws_secretsmanager_secret.rds_credentials[0].arn : null
}

output "rds_secrets_manager_secret_name" {
  description = "AWS Secrets Manager secret name for RDS credentials"
  value       = var.create_secrets_manager_secret ? aws_secretsmanager_secret.rds_credentials[0].name : null
}

output "rds_secrets_manager_secret_id" {
  description = "AWS Secrets Manager secret ID for RDS credentials"
  value       = var.create_secrets_manager_secret ? aws_secretsmanager_secret.rds_credentials[0].id : null
}
