# RDS Module - Main configuration

# Random password for RDS (if not provided)
resource "random_password" "rds_password" {
  count   = var.create_random_password ? 1 : 0
  length  = 16
  special = true
  upper   = true
  lower   = true
  numeric = true
}

# AWS Secrets Manager Secret for RDS credentials
resource "aws_secretsmanager_secret" "rds_credentials" {
  count = var.create_secrets_manager_secret ? 1 : 0
  
  name        = "${var.project_name}-${var.environment}-rds-credentials"
  description = "RDS database credentials for ${var.project_name}-${var.environment}"
  
  tags = merge(var.tags, {
    Name = "${var.project_name}-${var.environment}-rds-credentials"
    Type = "RDS Credentials"
  })
}

# AWS Secrets Manager Secret Version with RDS credentials
resource "aws_secretsmanager_secret_version" "rds_credentials" {
  count = var.create_secrets_manager_secret ? 1 : 0
  
  secret_id = aws_secretsmanager_secret.rds_credentials[0].id
  
  secret_string = jsonencode({
    username = var.username
    password = var.create_random_password ? random_password.rds_password[0].result : var.password
    engine   = var.engine
    host     = aws_db_instance.main.endpoint
    port     = aws_db_instance.main.port
    dbname   = var.db_name
  })
  
  depends_on = [aws_db_instance.main]
}

# RDS Subnet Group
resource "aws_db_subnet_group" "main" {
  name_prefix = "${var.project_name}-${var.environment}-rds-subnet"
  description = "Database subnet group for ${var.project_name}-${var.environment}"
  subnet_ids  = var.private_subnet_ids
  
  tags = merge(var.tags, {
    Name = "${var.project_name}-${var.environment}-rds-subnet-group"
  })
}

# RDS Parameter Group
resource "aws_db_parameter_group" "main" {
  family = "${var.engine}-${var.engine_version}"
  name   = "${var.project_name}-${var.environment}-rds-params"
  
  dynamic "parameter" {
    for_each = var.parameter_group_parameters
    content {
      name  = parameter.value.name
      value = parameter.value.value
    }
  }
  
  tags = merge(var.tags, {
    Name = "${var.project_name}-${var.environment}-rds-params"
  })
}

# RDS Option Group
resource "aws_db_option_group" "main" {
  count                = var.create_option_group ? 1 : 0
  engine_name          = var.engine
  major_engine_version = var.engine_version
  
  name = "${var.project_name}-${var.environment}-rds-options"
  
  dynamic "option" {
    for_each = var.option_group_options
    content {
      option_name = option.value.name
      
      dynamic "option_settings" {
        for_each = lookup(option.value, "option_settings", [])
        content {
          name  = option_settings.value.name
          value = option_settings.value.value
        }
      }
    }
  }
  
  tags = merge(var.tags, {
    Name = "${var.project_name}-${var.environment}-rds-options"
  })
}

# RDS Instance
resource "aws_db_instance" "main" {
  identifier = "${var.project_name}-${var.environment}-rds"
  
  # Engine configuration
  engine               = var.engine
  engine_version       = var.engine_version
  instance_class       = var.instance_class
  
  # Storage configuration
  allocated_storage     = var.allocated_storage
  max_allocated_storage = var.max_allocated_storage
  storage_type          = var.storage_type
  storage_encrypted     = var.storage_encrypted
  kms_key_id           = var.kms_key_id
  
  # Database configuration
  db_name  = var.db_name
  username = var.username
  password = var.create_random_password ? random_password.rds_password[0].result : var.password
  
  # Network configuration
  vpc_security_group_ids = var.security_group_ids
  db_subnet_group_name   = aws_db_subnet_group.main.name
  
  # Backup configuration
  backup_retention_period = var.backup_retention_period
  backup_window          = var.backup_window
  maintenance_window     = var.maintenance_window
  
  # Monitoring configuration
  monitoring_interval = var.monitoring_interval
  monitoring_role_arn = var.monitoring_role_arn
  
  # Performance Insights
  performance_insights_enabled          = var.performance_insights_enabled
  performance_insights_retention_period = var.performance_insights_retention_period
  
  # Deletion protection
  deletion_protection = var.deletion_protection
  skip_final_snapshot = var.skip_final_snapshot
  final_snapshot_identifier = var.final_snapshot_identifier
  
  # Parameter and option groups
  parameter_group_name = aws_db_parameter_group.main.name
  option_group_name    = var.create_option_group ? aws_db_option_group.main[0].name : null
  
  # Multi-AZ configuration
  multi_az = var.multi_az
  
  # Public accessibility
  publicly_accessible = var.publicly_accessible
  
  # SSL configuration
  apply_immediately = var.apply_immediately
  
  tags = merge(var.tags, {
    Name = "${var.project_name}-${var.environment}-rds"
  })
  
  lifecycle {
    ignore_changes = [
      password,
      final_snapshot_identifier
    ]
  }
}

# RDS Read Replica (if enabled)
resource "aws_db_instance" "read_replica" {
  count = var.create_read_replica ? 1 : 0
  
  identifier = "${var.project_name}-${var.environment}-rds-read"
  
  # Replica configuration
  replicate_source_db = aws_db_instance.main.identifier
  
  # Engine configuration
  engine               = var.engine
  engine_version       = var.engine_version
  instance_class       = var.read_replica_instance_class
  
  # Storage configuration
  allocated_storage     = var.read_replica_allocated_storage
  max_allocated_storage = var.read_replica_max_allocated_storage
  storage_type          = var.storage_type
  storage_encrypted     = var.storage_encrypted
  kms_key_id           = var.kms_key_id
  
  # Network configuration
  vpc_security_group_ids = var.security_group_ids
  db_subnet_group_name   = aws_db_subnet_group.main.name
  
  # Backup configuration
  backup_retention_period = 0  # Read replicas don't support backups
  skip_final_snapshot     = true
  
  # Monitoring configuration
  monitoring_interval = var.monitoring_interval
  monitoring_role_arn = var.monitoring_role_arn
  
  # Performance Insights
  performance_insights_enabled          = var.performance_insights_enabled
  performance_insights_retention_period = var.performance_insights_retention_period
  
  # Deletion protection
  deletion_protection = var.deletion_protection
  
  # Multi-AZ configuration
  multi_az = false  # Read replicas don't support Multi-AZ
  
  # Public accessibility
  publicly_accessible = false  # Read replicas should not be publicly accessible
  
  tags = merge(var.tags, {
    Name = "${var.project_name}-${var.environment}-rds-read"
    Type = "Read Replica"
  })
}

# CloudWatch Alarms for RDS
resource "aws_cloudwatch_metric_alarm" "cpu_utilization" {
  count = var.enable_cloudwatch_alarms ? 1 : 0
  
  alarm_name          = "${var.project_name}-${var.environment}-rds-cpu"
  comparison_operator = "GreaterThanThreshold"
  evaluation_periods  = "2"
  metric_name         = "CPUUtilization"
  namespace           = "AWS/RDS"
  period              = "300"
  statistic           = "Average"
  threshold           = "80"
  alarm_description   = "This metric monitors RDS CPU utilization"
  
  dimensions = {
    DBInstanceIdentifier = aws_db_instance.main.identifier
  }
  
  tags = var.tags
}

resource "aws_cloudwatch_metric_alarm" "free_storage_space" {
  count = var.enable_cloudwatch_alarms ? 1 : 0
  
  alarm_name          = "${var.project_name}-${var.environment}-rds-storage"
  comparison_operator = "LessThanThreshold"
  evaluation_periods  = "2"
  metric_name         = "FreeStorageSpace"
  namespace           = "AWS/RDS"
  period              = "300"
  statistic           = "Average"
  threshold           = "1000000000"  # 1 GB in bytes
  alarm_description   = "This metric monitors RDS free storage space"
  
  dimensions = {
    DBInstanceIdentifier = aws_db_instance.main.identifier
  }
  
  tags = var.tags
}

resource "aws_cloudwatch_metric_alarm" "database_connections" {
  count = var.enable_cloudwatch_alarms ? 1 : 0
  
  alarm_name          = "${var.project_name}-${var.environment}-rds-connections"
  comparison_operator = "GreaterThanThreshold"
  evaluation_periods  = "2"
  metric_name         = "DatabaseConnections"
  namespace           = "AWS/RDS"
  period              = "300"
  statistic           = "Average"
  threshold           = "80"
  alarm_description   = "This metric monitors RDS database connections"
  
  dimensions = {
    DBInstanceIdentifier = aws_db_instance.main.identifier
  }
  
  tags = var.tags
}
