# RDS Module with AWS Secrets Manager Integration

This Terraform module creates an RDS instance with integrated AWS Secrets Manager for secure credential storage.

## Features

- **RDS Instance**: MySQL/PostgreSQL database with configurable instance class and storage
- **AWS Secrets Manager**: Automatically stores database credentials securely
- **Security**: Encrypted storage, VPC isolation, security groups
- **Monitoring**: CloudWatch alarms for CPU, storage, and connections
- **Backup**: Configurable backup retention and maintenance windows
- **Read Replica**: Optional read replica for improved performance

## Usage

### Basic Usage

```hcl
module "rds" {
  source = "./modules/rds"
  
  project_name       = "my-app"
  environment        = "production"
  vpc_id             = module.vpc.vpc_id
  private_subnet_ids = module.vpc.private_subnets
  security_group_ids = [module.security_groups.rds_security_group_id]
  
  # Database configuration
  instance_class    = "db.t3.medium"
  allocated_storage = 100
  engine            = "mysql"
  engine_version    = "8.0"
  db_name           = "appdb"
  username          = "admin"
  password          = "your-secure-password"
  
  # Enable Secrets Manager
  create_secrets_manager_secret = true
  
  tags = {
    Environment = "production"
    Project     = "my-app"
  }
}
```

### Using Random Password Generation

```hcl
module "rds" {
  source = "./modules/rds"
  
  project_name       = "my-app"
  environment        = "production"
  vpc_id             = module.vpc.vpc_id
  private_subnet_ids = module.vpc.private_subnets
  security_group_ids = [module.security_groups.rds_security_group_id]
  
  # Database configuration
  instance_class    = "db.t3.medium"
  allocated_storage = 100
  engine            = "mysql"
  engine_version    = "8.0"
  db_name           = "appdb"
  username          = "admin"
  
  # Generate random password and store in Secrets Manager
  create_random_password        = true
  create_secrets_manager_secret = true
  
  tags = {
    Environment = "production"
    Project     = "my-app"
  }
}
```

## Secrets Manager Integration

When `create_secrets_manager_secret = true`, the module automatically:

1. Creates an AWS Secrets Manager secret named `{project_name}-{environment}-rds-credentials`
2. Stores the following information in the secret:
   - `username`: Database username
   - `password`: Database password (generated or provided)
   - `engine`: Database engine (mysql, postgresql, etc.)
   - `host`: RDS endpoint
   - `port`: Database port
   - `dbname`: Database name

### Retrieving Credentials

You can retrieve the stored credentials using AWS CLI:

```bash
# Get the secret value
aws secretsmanager get-secret-value \
  --secret-id "my-app-production-rds-credentials" \
  --region us-east-1

# Parse the JSON response to extract specific values
aws secretsmanager get-secret-value \
  --secret-id "my-app-production-rds-credentials" \
  --region us-east-1 \
  --query 'SecretString' \
  --output text | jq -r '.password'
```

### Using in Applications

Applications can retrieve credentials using AWS SDKs:

```python
import boto3
import json

def get_rds_credentials():
    client = boto3.client('secretsmanager')
    response = client.get_secret_value(
        SecretId='my-app-production-rds-credentials'
    )
    secret = json.loads(response['SecretString'])
    return secret
```

## Variables

| Name | Description | Type | Default | Required |
|------|-------------|------|---------|:--------:|
| `project_name` | Project name for resource naming | `string` | n/a | yes |
| `environment` | Environment name | `string` | n/a | yes |
| `vpc_id` | VPC ID where RDS will be created | `string` | n/a | yes |
| `private_subnet_ids` | List of private subnet IDs | `list(string)` | n/a | yes |
| `security_group_ids` | List of security group IDs | `list(string)` | n/a | yes |
| `create_secrets_manager_secret` | Create AWS Secrets Manager secret | `bool` | `true` | no |
| `create_random_password` | Generate random password | `bool` | `false` | no |
| `username` | Master username | `string` | `"admin"` | no |
| `password` | Master password | `string` | n/a | yes (unless random) |
| `db_name` | Database name | `string` | `"mydb"` | no |

## Outputs

| Name | Description |
|------|-------------|
| `rds_instance_id` | RDS instance ID |
| `rds_endpoint` | RDS instance endpoint |
| `rds_port` | RDS instance port |
| `rds_secrets_manager_secret_arn` | Secrets Manager secret ARN |
| `rds_secrets_manager_secret_name` | Secrets Manager secret name |
| `rds_secrets_manager_secret_id` | Secrets Manager secret ID |

## Security Best Practices

1. **Never hardcode credentials** in Terraform files
2. **Use environment variables** or Terraform Cloud variables for sensitive data
3. **Enable encryption at rest** for RDS storage
4. **Use VPC security groups** to restrict access
5. **Enable deletion protection** for production databases
6. **Use IAM roles** instead of access keys when possible
7. **Enable CloudTrail** for audit logging
8. **Regularly rotate credentials** stored in Secrets Manager

## Example with Environment Variables

```bash
export TF_VAR_rds_username="admin"
export TF_VAR_rds_password="your-secure-password"
```

Then in your Terraform configuration:

```hcl
variable "rds_username" {
  description = "RDS master username"
  type        = string
  sensitive   = true
}

variable "rds_password" {
  description = "RDS master password"
  type        = string
  sensitive   = true
}
```

## Cost Considerations

- **RDS**: Pay per hour for instance and storage
- **Secrets Manager**: $0.40 per secret per month + $0.05 per 10,000 API calls
- **CloudWatch**: Basic monitoring included, detailed monitoring costs extra
- **Storage**: GP2 storage costs per GB-month

## Troubleshooting

### Common Issues

1. **Secret not created**: Ensure `create_secrets_manager_secret = true`
2. **Password not stored**: Check if password variable is set or random generation is enabled
3. **Access denied**: Verify IAM permissions for Secrets Manager
4. **VPC issues**: Ensure subnets are in the correct VPC and availability zones

### IAM Permissions Required

```json
{
  "Version": "2012-10-17",
  "Statement": [
    {
      "Effect": "Allow",
      "Action": [
        "secretsmanager:CreateSecret",
        "secretsmanager:PutSecretValue",
        "secretsmanager:GetSecretValue",
        "secretsmanager:DeleteSecret"
      ],
      "Resource": "*"
    }
  ]
}
```
