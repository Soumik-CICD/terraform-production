# CloudWatch Module - Main configuration

# CloudWatch Log Group for Application Logs
resource "aws_cloudwatch_log_group" "application" {
  name              = "/aws/application/${var.project_name}-${var.environment}"
  retention_in_days = var.log_retention_days
  
  tags = merge(var.tags, {
    Name = "${var.project_name}-${var.environment}-app-logs"
  })
}

# CloudWatch Log Group for System Logs
resource "aws_cloudwatch_log_group" "system" {
  name              = "/aws/system/${var.project_name}-${var.environment}"
  retention_in_days = var.log_retention_days
  
  tags = merge(var.tags, {
    Name = "${var.project_name}-${var.environment}-system-logs"
  })
}

# CloudWatch Log Group for Security Logs
resource "aws_cloudwatch_log_group" "security" {
  name              = "/aws/security/${var.project_name}-${var.environment}"
  retention_in_days = var.log_retention_days
  
  tags = merge(var.tags, {
    Name = "${var.project_name}-${var.environment}-security-logs"
  })
}

# CloudWatch Dashboard
resource "aws_cloudwatch_dashboard" "main" {
  dashboard_name = "${var.project_name}-${var.environment}-dashboard"
  
  dashboard_body = jsonencode({
    widgets = [
      {
        type   = "metric"
        x      = 0
        y      = 0
        width  = 12
        height = 6
        
        properties = {
          metrics = [
            ["AWS/ECS", "CPUUtilization", "ServiceName", "${var.project_name}-${var.environment}-service", "ClusterName", "${var.project_name}-${var.environment}-cluster"],
            [".", "MemoryUtilization", ".", ".", ".", "."]
          ]
          period = 300
          stat   = "Average"
          region = data.aws_region.current.name
          title  = "ECS Service Metrics"
        }
      },
      {
        type   = "metric"
        x      = 12
        y      = 0
        width  = 12
        height = 6
        
        properties = {
          metrics = [
            ["AWS/RDS", "CPUUtilization", "DBInstanceIdentifier", "${var.project_name}-${var.environment}-rds"],
            [".", "DatabaseConnections", ".", "."],
            [".", "FreeStorageSpace", ".", "."]
          ]
          period = 300
          stat   = "Average"
          region = data.aws_region.current.name
          title  = "RDS Metrics"
        }
      },
      {
        type   = "metric"
        x      = 0
        y      = 6
        width  = 12
        height = 6
        
        properties = {
          metrics = [
            ["AWS/ApplicationELB", "RequestCount", "LoadBalancer", "${var.project_name}-${var.environment}-alb"],
            [".", "TargetResponseTime", ".", "."],
            [".", "HTTPCode_Target_2XX_Count", ".", "."],
            [".", "HTTPCode_Target_4XX_Count", ".", "."],
            [".", "HTTPCode_Target_5XX_Count", ".", "."]
          ]
          period = 300
          stat   = "Sum"
          region = data.aws_region.current.name
          title  = "ALB Metrics"
        }
      },
      {
        type   = "metric"
        x      = 12
        y      = 6
        width  = 12
        height = 6
        
        properties = {
          metrics = [
            ["AWS/EC2", "CPUUtilization", "AutoScalingGroupName", "${var.project_name}-${var.environment}-asg"],
            [".", "NetworkIn", ".", "."],
            [".", "NetworkOut", ".", "."]
          ]
          period = 300
          stat   = "Average"
          region = data.aws_region.current.name
          title  = "EC2 Metrics"
        }
      },
      {
        type   = "log"
        x      = 0
        y      = 12
        width  = 24
        height = 6
        
        properties = {
          query   = "SOURCE '${aws_cloudwatch_log_group.application.name}'\n| fields @timestamp, @message\n| filter @message like /ERROR/\n| sort @timestamp desc\n| limit 100"
          region  = data.aws_region.current.name
          title   = "Application Error Logs"
          view    = "table"
        }
      }
    ]
  })
}

# CloudWatch Alarm for High CPU Utilization
resource "aws_cloudwatch_metric_alarm" "high_cpu" {
  count = var.enable_cloudwatch_alarms ? 1 : 0
  
  alarm_name          = "${var.project_name}-${var.environment}-high-cpu"
  comparison_operator = "GreaterThanThreshold"
  evaluation_periods  = "2"
  metric_name         = "CPUUtilization"
  namespace           = "AWS/ECS"
  period              = "300"
  statistic           = "Average"
  threshold           = "80"
  alarm_description   = "This metric monitors ECS CPU utilization"
  
  dimensions = {
    ServiceName = "${var.project_name}-${var.environment}-service"
    ClusterName = "${var.project_name}-${var.environment}-cluster"
  }
  
  alarm_actions = var.alarm_actions
  ok_actions    = var.ok_actions
  
  tags = var.tags
}

# CloudWatch Alarm for High Memory Utilization
resource "aws_cloudwatch_metric_alarm" "high_memory" {
  count = var.enable_cloudwatch_alarms ? 1 : 0
  
  alarm_name          = "${var.project_name}-${var.environment}-high-memory"
  comparison_operator = "GreaterThanThreshold"
  evaluation_periods  = "2"
  metric_name         = "MemoryUtilization"
  namespace           = "AWS/ECS"
  period              = "300"
  statistic           = "Average"
  threshold           = "80"
  alarm_description   = "This metric monitors ECS memory utilization"
  
  dimensions = {
    ServiceName = "${var.project_name}-${var.environment}-service"
    ClusterName = "${var.project_name}-${var.environment}-cluster"
  }
  
  alarm_actions = var.alarm_actions
  ok_actions    = var.ok_actions
  
  tags = var.tags
}

# CloudWatch Alarm for High Error Rate
resource "aws_cloudwatch_metric_alarm" "high_error_rate" {
  count = var.enable_cloudwatch_alarms ? 1 : 0
  
  alarm_name          = "${var.project_name}-${var.environment}-high-error-rate"
  comparison_operator = "GreaterThanThreshold"
  evaluation_periods  = "2"
  metric_name         = "HTTPCode_Target_5XX_Count"
  namespace           = "AWS/ApplicationELB"
  period              = "300"
  statistic           = "Sum"
  threshold           = "10"
  alarm_description   = "This metric monitors 5XX error rate"
  
  dimensions = {
    LoadBalancer = "${var.project_name}-${var.environment}-alb"
    TargetGroup  = "${var.project_name}-${var.environment}-tg"
  }
  
  alarm_actions = var.alarm_actions
  ok_actions    = var.ok_actions
  
  tags = var.tags
}

# CloudWatch Alarm for High Response Time
resource "aws_cloudwatch_metric_alarm" "high_response_time" {
  count = var.enable_cloudwatch_alarms ? 1 : 0
  
  alarm_name          = "${var.project_name}-${var.environment}-high-response-time"
  comparison_operator = "GreaterThanThreshold"
  evaluation_periods  = "2"
  metric_name         = "TargetResponseTime"
  namespace           = "AWS/ApplicationELB"
  period              = "300"
  statistic           = "Average"
  threshold           = "2"
  alarm_description   = "This metric monitors target response time"
  
  dimensions = {
    LoadBalancer = "${var.project_name}-${var.environment}-alb"
    TargetGroup  = "${var.project_name}-${var.environment}-tg"
  }
  
  alarm_actions = var.alarm_actions
  ok_actions    = var.ok_actions
  
  tags = var.tags
}

# CloudWatch Log Metric Filter for Error Count
resource "aws_cloudwatch_log_metric_filter" "error_count" {
  count = var.enable_log_metrics ? 1 : 0
  
  name           = "${var.project_name}-${var.environment}-error-count"
  pattern        = "[timestamp, level=ERROR, message]"
  log_group_name = aws_cloudwatch_log_group.application.name
  
  metric_transformation {
    name      = "ErrorCount"
    namespace = "ApplicationMetrics"
    value     = "1"
  }
}

# CloudWatch Log Metric Filter for Warning Count
resource "aws_cloudwatch_log_metric_filter" "warning_count" {
  count = var.enable_log_metrics ? 1 : 0
  
  name           = "${var.project_name}-${var.environment}-warning-count"
  pattern        = "[timestamp, level=WARN, message]"
  log_group_name = aws_cloudwatch_log_group.application.name
  
  metric_transformation {
    name      = "WarningCount"
    namespace = "ApplicationMetrics"
    value     = "1"
  }
}

# CloudWatch Log Metric Filter for Info Count
resource "aws_cloudwatch_log_metric_filter" "info_count" {
  count = var.enable_log_metrics ? 1 : 0
  
  name           = "${var.project_name}-${var.environment}-info-count"
  pattern        = "[timestamp, level=INFO, message]"
  log_group_name = aws_cloudwatch_log_group.application.name
  
  metric_transformation {
    name      = "InfoCount"
    namespace = "ApplicationMetrics"
    value     = "1"
  }
}

# CloudWatch Alarm for High Error Count
resource "aws_cloudwatch_metric_alarm" "high_error_count" {
  count = var.enable_cloudwatch_alarms && var.enable_log_metrics ? 1 : 0
  
  alarm_name          = "${var.project_name}-${var.environment}-high-error-count"
  comparison_operator = "GreaterThanThreshold"
  evaluation_periods  = "2"
  metric_name         = "ErrorCount"
  namespace           = "ApplicationMetrics"
  period              = "300"
  statistic           = "Sum"
  threshold           = "5"
  alarm_description   = "This metric monitors application error count"
  
  alarm_actions = var.alarm_actions
  ok_actions    = var.ok_actions
  
  tags = var.tags
}

# CloudWatch Event Rule for Log Analysis
resource "aws_cloudwatch_event_rule" "log_analysis" {
  count = var.enable_log_analysis ? 1 : 0
  
  name        = "${var.project_name}-${var.environment}-log-analysis"
  description = "Trigger log analysis when errors occur"
  
  event_pattern = jsonencode({
    source      = ["aws.logs"]
    detail-type = ["AWS Logs"]
    detail = {
      logGroup = [aws_cloudwatch_log_group.application.name]
      logEvents = [
        {
          message = [{
            anything-but = {
              string-like = "*ERROR*"
            }
          }]
        }
      ]
    }
  })
  
  tags = var.tags
}

# CloudWatch Event Target for Log Analysis
resource "aws_cloudwatch_event_target" "log_analysis" {
  count = var.enable_log_analysis ? 1 : 0
  
  rule      = aws_cloudwatch_event_rule.log_analysis[0].name
  target_id = "LogAnalysisTarget"
  arn       = var.log_analysis_lambda_arn
  
  input_transformer {
    input_paths = {
      logGroup = "$.detail.logGroup"
      logEvents = "$.detail.logEvents"
    }
    input_template = jsonencode({
      logGroup  = "<logGroup>"
      logEvents = "<logEvents>"
      timestamp = "$${time}"
    })
  }
}

# CloudWatch Insights Query for Performance Analysis
resource "aws_cloudwatch_query_definition" "performance_analysis" {
  count = var.enable_cloudwatch_insights ? 1 : 0
  
  name = "${var.project_name}-${var.environment}-performance-analysis"
  
  log_group_names = [
    aws_cloudwatch_log_group.application.name,
    aws_cloudwatch_log_group.system.name
  ]
  
  query_string = <<EOF
fields @timestamp, @message, @duration
| filter @message like /performance|response_time|latency/
| sort @timestamp desc
| limit 100
EOF
  
  tags = var.tags
}

# CloudWatch Insights Query for Error Analysis
resource "aws_cloudwatch_query_definition" "error_analysis" {
  count = var.enable_cloudwatch_insights ? 1 : 0
  
  name = "${var.project_name}-${var.environment}-error-analysis"
  
  log_group_names = [
    aws_cloudwatch_log_group.application.name,
    aws_cloudwatch_log_group.security.name
  ]
  
  query_string = <<EOF
fields @timestamp, @message, @level
| filter @level = "ERROR" or @message like /error|exception|fail/
| sort @timestamp desc
| limit 100
EOF
  
  tags = var.tags
}
