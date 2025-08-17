output "alb_id" {
  description = "ID of the Application Load Balancer"
  value       = aws_lb.main.id
}

output "alb_arn" {
  description = "ARN of the Application Load Balancer"
  value       = aws_lb.main.arn
}

output "alb_name" {
  description = "Name of the Application Load Balancer"
  value       = aws_lb.main.name
}

output "alb_dns_name" {
  description = "DNS name of the Application Load Balancer"
  value       = aws_lb.main.dns_name
}

output "alb_zone_id" {
  description = "Zone ID of the Application Load Balancer"
  value       = aws_lb.main.zone_id
}

output "alb_canonical_hosted_zone_id" {
  description = "Canonical hosted zone ID of the Application Load Balancer"
  value       = aws_lb.main.canonical_hosted_zone_id
}

output "alb_internal" {
  description = "Whether the ALB is internal"
  value       = aws_lb.main.internal
}

output "alb_enable_deletion_protection" {
  description = "Whether deletion protection is enabled"
  value       = aws_lb.main.enable_deletion_protection
}

output "alb_enable_http2" {
  description = "Whether HTTP/2 is enabled"
  value       = aws_lb.main.enable_http2
}

output "alb_idle_timeout" {
  description = "Idle timeout of the ALB"
  value       = aws_lb.main.idle_timeout
}

output "target_group_id" {
  description = "ID of the target group"
  value       = aws_lb_target_group.main.id
}

output "target_group_arn" {
  description = "ARN of the target group"
  value       = aws_lb_target_group.main.arn
}

output "target_group_name" {
  description = "Name of the target group"
  value       = aws_lb_target_group.main.name
}

output "target_group_port" {
  description = "Port of the target group"
  value       = aws_lb_target_group.main.port
}

output "target_group_protocol" {
  description = "Protocol of the target group"
  value       = aws_lb_target_group.main.protocol
}

output "target_group_vpc_id" {
  description = "VPC ID of the target group"
  value       = aws_lb_target_group.main.vpc_id
}

output "target_group_health_check_path" {
  description = "Health check path of the target group"
  value       = aws_lb_target_group.main.health_check[0].path
}

output "target_group_health_check_port" {
  description = "Health check port of the target group"
  value       = aws_lb_target_group.main.health_check[0].port
}

output "target_group_health_check_protocol" {
  description = "Health check protocol of the target group"
  value       = aws_lb_target_group.main.health_check[0].protocol
}

output "target_group_health_check_interval" {
  description = "Health check interval of the target group"
  value       = aws_lb_target_group.main.health_check[0].interval
}

output "target_group_health_check_timeout" {
  description = "Health check timeout of the target group"
  value       = aws_lb_target_group.main.health_check[0].timeout
}

output "target_group_healthy_threshold" {
  description = "Healthy threshold of the target group"
  value       = aws_lb_target_group.main.health_check[0].healthy_threshold
}

output "target_group_unhealthy_threshold" {
  description = "Unhealthy threshold of the target group"
  value       = aws_lb_target_group.main.health_check[0].unhealthy_threshold
}

output "target_group_matcher" {
  description = "Matcher of the target group"
  value       = aws_lb_target_group.main.health_check[0].matcher
}

output "target_group_deregistration_delay" {
  description = "Deregistration delay of the target group"
  value       = aws_lb_target_group.main.deregistration_delay
}

output "target_group_stickiness_enabled" {
  description = "Whether sticky sessions are enabled"
  value       = aws_lb_target_group.main.stickiness[0].enabled
}

output "target_group_stickiness_type" {
  description = "Type of sticky sessions"
  value       = aws_lb_target_group.main.stickiness[0].type
}

output "target_group_stickiness_cookie_duration" {
  description = "Cookie duration for sticky sessions"
  value       = aws_lb_target_group.main.stickiness[0].cookie_duration
}

output "http_listener_id" {
  description = "ID of the HTTP listener"
  value       = aws_lb_listener.http.id
}

output "http_listener_arn" {
  description = "ARN of the HTTP listener"
  value       = aws_lb_listener.http.arn
}

output "https_listener_id" {
  description = "ID of the HTTPS listener"
  value       = try(aws_lb_listener.https[0].id, null)
}

output "https_listener_arn" {
  description = "ARN of the HTTPS listener"
  value       = try(aws_lb_listener.https[0].arn, null)
}

output "redirect_listener_id" {
  description = "ID of the redirect listener"
  value       = try(aws_lb_listener.redirect[0].id, null)
}

output "redirect_listener_arn" {
  description = "ARN of the redirect listener"
  value       = try(aws_lb_listener.redirect[0].arn, null)
}

output "access_logs_bucket_id" {
  description = "ID of the S3 bucket for access logs"
  value       = try(aws_s3_bucket.access_logs[0].id, null)
}

output "access_logs_bucket_arn" {
  description = "ARN of the S3 bucket for access logs"
  value       = try(aws_s3_bucket.access_logs[0].arn, null)
}

output "access_logs_bucket_name" {
  description = "Name of the S3 bucket for access logs"
  value       = try(aws_s3_bucket.access_logs[0].id, null)
}

output "waf_association_id" {
  description = "ID of the WAF association"
  value       = try(aws_wafv2_web_acl_association.main[0].id, null)
}

output "route53_record_name" {
  description = "Name of the Route53 record"
  value       = try(aws_route53_record.main[0].name, null)
}

output "route53_record_fqdn" {
  description = "FQDN of the Route53 record"
  value       = try(aws_route53_record.main[0].fqdn, null)
}

output "route53_record_zone_id" {
  description = "Zone ID of the Route53 record"
  value       = try(aws_route53_record.main[0].zone_id, null)
}

output "cloudwatch_alarm_alb_5xx_count_id" {
  description = "ID of the ALB 5XX count alarm"
  value       = try(aws_cloudwatch_metric_alarm.alb_5xx_count[0].id, null)
}

output "cloudwatch_alarm_alb_5xx_count_arn" {
  description = "ARN of the ALB 5XX count alarm"
  value       = try(aws_cloudwatch_metric_alarm.alb_5xx_count[0].arn, null)
}

output "cloudwatch_alarm_alb_target_response_time_id" {
  description = "ID of the ALB target response time alarm"
  value       = try(aws_cloudwatch_metric_alarm.alb_target_response_time[0].id, null)
}

output "cloudwatch_alarm_alb_target_response_time_arn" {
  description = "ARN of the ALB target response time alarm"
  value       = try(aws_cloudwatch_metric_alarm.alb_target_response_time[0].arn, null)
}

output "cloudwatch_alarm_alb_target_connection_error_count_id" {
  description = "ID of the ALB target connection error count alarm"
  value       = try(aws_cloudwatch_metric_alarm.alb_target_connection_error_count[0].id, null)
}

output "cloudwatch_alarm_alb_target_connection_error_count_arn" {
  description = "ARN of the ALB target connection error count alarm"
  value       = try(aws_cloudwatch_metric_alarm.alb_target_connection_error_count[0].arn, null)
}
