output "application_log_group_id" {
  description = "ID of the application log group"
  value       = try(aws_cloudwatch_log_group.application[0].id, null)
}

output "application_log_group_arn" {
  description = "ARN of the application log group"
  value       = try(aws_cloudwatch_log_group.application[0].arn, null)
}

output "application_log_group_name" {
  description = "Name of the application log group"
  value       = try(aws_cloudwatch_log_group.application[0].name, null)
}

output "system_log_group_id" {
  description = "ID of the system log group"
  value       = try(aws_cloudwatch_log_group.system[0].id, null)
}

output "system_log_group_arn" {
  description = "ARN of the system log group"
  value       = try(aws_cloudwatch_log_group.system[0].arn, null)
}

output "system_log_group_name" {
  description = "Name of the system log group"
  value       = try(aws_cloudwatch_log_group.system[0].name, null)
}

output "security_log_group_id" {
  description = "ID of the security log group"
  value       = try(aws_cloudwatch_log_group.security[0].id, null)
}

output "security_log_group_arn" {
  description = "ARN of the security log group"
  value       = try(aws_cloudwatch_log_group.security[0].arn, null)
}

output "security_log_group_name" {
  description = "Name of the security log group"
  value       = try(aws_cloudwatch_log_group.security[0].name, null)
}

output "dashboard_id" {
  description = "ID of the CloudWatch dashboard"
  value       = try(aws_cloudwatch_dashboard.main[0].id, null)
}

output "dashboard_arn" {
  description = "ARN of the CloudWatch dashboard"
  value       = try(aws_cloudwatch_dashboard.main[0].arn, null)
}

output "dashboard_name" {
  description = "Name of the CloudWatch dashboard"
  value       = try(aws_cloudwatch_dashboard.main[0].dashboard_name, null)
}

output "ecs_cpu_utilization_alarm_id" {
  description = "ID of the ECS CPU utilization alarm"
  value       = try(aws_cloudwatch_metric_alarm.ecs_cpu_utilization[0].id, null)
}

output "ecs_cpu_utilization_alarm_arn" {
  description = "ARN of the ECS CPU utilization alarm"
  value       = try(aws_cloudwatch_metric_alarm.ecs_cpu_utilization[0].arn, null)
}

output "ecs_memory_utilization_alarm_id" {
  description = "ID of the ECS memory utilization alarm"
  value       = try(aws_cloudwatch_metric_alarm.ecs_memory_utilization[0].id, null)
}

output "ecs_memory_utilization_alarm_arn" {
  description = "ARN of the ECS memory utilization alarm"
  value       = try(aws_cloudwatch_metric_alarm.ecs_memory_utilization[0].arn, null)
}

output "ecs_error_rate_alarm_id" {
  description = "ID of the ECS error rate alarm"
  value       = try(aws_cloudwatch_metric_alarm.ecs_error_rate[0].id, null)
}

output "ecs_error_rate_alarm_arn" {
  description = "ARN of the ECS error rate alarm"
  value       = try(aws_cloudwatch_metric_alarm.ecs_error_rate[0].arn, null)
}

output "ecs_response_time_alarm_id" {
  description = "ID of the ECS response time alarm"
  value       = try(aws_cloudwatch_metric_alarm.ecs_response_time[0].id, null)
}

output "ecs_response_time_alarm_arn" {
  description = "ARN of the ECS response time alarm"
  value       = try(aws_cloudwatch_metric_alarm.ecs_response_time[0].arn, null)
}

output "rds_cpu_utilization_alarm_id" {
  description = "ID of the RDS CPU utilization alarm"
  value       = try(aws_cloudwatch_metric_alarm.rds_cpu_utilization[0].id, null)
}

output "rds_cpu_utilization_alarm_arn" {
  description = "ARN of the RDS CPU utilization alarm"
  value       = try(aws_cloudwatch_metric_alarm.rds_cpu_utilization[0].arn, null)
}

output "rds_free_storage_space_alarm_id" {
  description = "ID of the RDS free storage space alarm"
  value       = try(aws_cloudwatch_metric_alarm.rds_free_storage_space[0].id, null)
}

output "rds_free_storage_space_alarm_arn" {
  description = "ARN of the RDS free storage space alarm"
  value       = try(aws_cloudwatch_metric_alarm.rds_free_storage_space[0].arn, null)
}

output "rds_connections_alarm_id" {
  description = "ID of the RDS connections alarm"
  value       = try(aws_cloudwatch_metric_alarm.rds_connections[0].id, null)
}

output "rds_connections_alarm_arn" {
  description = "ARN of the RDS connections alarm"
  value       = try(aws_cloudwatch_metric_alarm.rds_connections[0].arn, null)
}

output "rds_replica_lag_alarm_id" {
  description = "ID of the RDS replica lag alarm"
  value       = try(aws_cloudwatch_metric_alarm.rds_replica_lag[0].id, null)
}

output "rds_replica_lag_alarm_arn" {
  description = "ARN of the RDS replica lag alarm"
  value       = try(aws_cloudwatch_metric_alarm.rds_replica_lag[0].arn, null)
}

output "alb_5xx_error_alarm_id" {
  description = "ID of the ALB 5XX error alarm"
  value       = try(aws_cloudwatch_metric_alarm.alb_5xx_error[0].id, null)
}

output "alb_5xx_error_alarm_arn" {
  description = "ARN of the ALB 5XX error alarm"
  value       = try(aws_cloudwatch_metric_alarm.alb_5xx_error[0].arn, null)
}

output "alb_target_response_time_alarm_id" {
  description = "ID of the ALB target response time alarm"
  value       = try(aws_cloudwatch_metric_alarm.alb_target_response_time[0].id, null)
}

output "alb_target_response_time_alarm_arn" {
  description = "ARN of the ALB target response time alarm"
  value       = try(aws_cloudwatch_metric_alarm.alb_target_response_time[0].arn, null)
}

output "alb_target_connection_error_alarm_id" {
  description = "ID of the ALB target connection error alarm"
  value       = try(aws_cloudwatch_metric_alarm.alb_target_connection_error[0].id, null)
}

output "alb_target_connection_error_alarm_arn" {
  description = "ARN of the ALB target connection error alarm"
  value       = try(aws_cloudwatch_metric_alarm.alb_target_connection_error[0].arn, null)
}

output "error_log_filter_id" {
  description = "ID of the error log metric filter"
  value       = try(aws_cloudwatch_log_metric_filter.error[0].id, null)
}

output "error_log_filter_name" {
  description = "Name of the error log metric filter"
  value       = try(aws_cloudwatch_log_metric_filter.error[0].name, null)
}

output "warning_log_filter_id" {
  description = "ID of the warning log metric filter"
  value       = try(aws_cloudwatch_log_metric_filter.warning[0].id, null)
}

output "warning_log_filter_name" {
  description = "Name of the warning log metric filter"
  value       = try(aws_cloudwatch_log_metric_filter.warning[0].name, null)
}

output "critical_log_filter_id" {
  description = "ID of the critical log metric filter"
  value       = try(aws_cloudwatch_log_metric_filter.critical[0].id, null)
}

output "critical_log_filter_name" {
  description = "Name of the critical log metric filter"
  value       = try(aws_cloudwatch_log_metric_filter.critical[0].name, null)
}

output "log_analysis_event_rule_id" {
  description = "ID of the log analysis event rule"
  value       = try(aws_cloudwatch_event_rule.log_analysis[0].id, null)
}

output "log_analysis_event_rule_arn" {
  description = "ARN of the log analysis event rule"
  value       = try(aws_cloudwatch_event_rule.log_analysis[0].arn, null)
}

output "log_analysis_event_rule_name" {
  description = "Name of the log analysis event rule"
  value       = try(aws_cloudwatch_event_rule.log_analysis[0].name, null)
}

output "log_analysis_event_target_id" {
  description = "ID of the log analysis event target"
  value       = try(aws_cloudwatch_event_target.log_analysis[0].id, null)
}

output "sns_notification_event_rule_id" {
  description = "ID of the SNS notification event rule"
  value       = try(aws_cloudwatch_event_rule.sns_notification[0].id, null)
}

output "sns_notification_event_rule_arn" {
  description = "ARN of the SNS notification event rule"
  value       = try(aws_cloudwatch_event_rule.sns_notification[0].arn, null)
}

output "sns_notification_event_rule_name" {
  description = "Name of the SNS notification event rule"
  value       = try(aws_cloudwatch_event_rule.sns_notification[0].name, null)
}

output "sns_notification_event_target_id" {
  description = "ID of the SNS notification event target"
  value       = try(aws_cloudwatch_event_target.sns_notification[0].id, null)
}

output "all_alarm_ids" {
  description = "List of all CloudWatch alarm IDs"
  value       = concat(
    try([aws_cloudwatch_metric_alarm.ecs_cpu_utilization[0].id], []),
    try([aws_cloudwatch_metric_alarm.ecs_memory_utilization[0].id], []),
    try([aws_cloudwatch_metric_alarm.ecs_error_rate[0].id], []),
    try([aws_cloudwatch_metric_alarm.ecs_response_time[0].id], []),
    try([aws_cloudwatch_metric_alarm.rds_cpu_utilization[0].id], []),
    try([aws_cloudwatch_metric_alarm.rds_free_storage_space[0].id], []),
    try([aws_cloudwatch_metric_alarm.rds_connections[0].id], []),
    try([aws_cloudwatch_metric_alarm.rds_replica_lag[0].id], []),
    try([aws_cloudwatch_metric_alarm.alb_5xx_error[0].id], []),
    try([aws_cloudwatch_metric_alarm.alb_target_response_time[0].id], []),
    try([aws_cloudwatch_metric_alarm.alb_target_connection_error[0].id], [])
  )
}

output "all_alarm_arns" {
  description = "List of all CloudWatch alarm ARNs"
  value       = concat(
    try([aws_cloudwatch_metric_alarm.ecs_cpu_utilization[0].arn], []),
    try([aws_cloudwatch_metric_alarm.ecs_memory_utilization[0].arn], []),
    try([aws_cloudwatch_metric_alarm.ecs_error_rate[0].arn], []),
    try([aws_cloudwatch_metric_alarm.ecs_response_time[0].arn], []),
    try([aws_cloudwatch_metric_alarm.rds_cpu_utilization[0].arn], []),
    try([aws_cloudwatch_metric_alarm.rds_free_storage_space[0].arn], []),
    try([aws_cloudwatch_metric_alarm.rds_connections[0].arn], []),
    try([aws_cloudwatch_metric_alarm.rds_replica_lag[0].arn], []),
    try([aws_cloudwatch_metric_alarm.alb_5xx_error[0].arn], []),
    try([aws_cloudwatch_metric_alarm.alb_target_response_time[0].arn], []),
    try([aws_cloudwatch_metric_alarm.alb_target_connection_error[0].arn], [])
  )
}

output "all_log_group_names" {
  description = "List of all CloudWatch log group names"
  value       = concat(
    try([aws_cloudwatch_log_group.application[0].name], []),
    try([aws_cloudwatch_log_group.system[0].name], []),
    try([aws_cloudwatch_log_group.security[0].name], [])
  )
}

output "all_log_group_arns" {
  description = "List of all CloudWatch log group ARNs"
  value       = concat(
    try([aws_cloudwatch_log_group.application[0].arn], []),
    try([aws_cloudwatch_log_group.system[0].arn], []),
    try([aws_cloudwatch_log_group.security[0].arn], [])
  )
}
