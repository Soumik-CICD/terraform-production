# Production Terraform Infrastructure

This repository contains a comprehensive, production-ready Terraform configuration for deploying a scalable, secure, and monitored application infrastructure on AWS.

## 🏗️ Architecture Overview

The infrastructure is designed following AWS Well-Architected Framework principles and includes:

- **Multi-AZ VPC** with public and private subnets
- **Application Load Balancer** with SSL termination and access logging
- **ECS Fargate** cluster with auto-scaling and service discovery
- **RDS MySQL/PostgreSQL** with Multi-AZ, encryption, automated backups, and **AWS Secrets Manager** integration
- **CloudWatch** monitoring, logging, and alerting
- **Security Groups** with least-privilege access
- **WAF** protection (optional)
- **Route53** DNS management
- **S3** for ALB access logs with lifecycle policies

## 📁 Directory Structure

```
terraform-production/
├── main.tf                 # Main Terraform configuration
├── variables.tf            # Variable definitions
├── locals.tf              # Local values and computed values
├── environments/           # Environment-specific configurations
│   ├── common.tfvars      # Shared configuration across environments
│   ├── production.tfvars  # Production environment values
│   ├── development.tfvars # Development environment values
│   ├── qa.tfvars         # QA environment values
│   └── test.tfvars       # Test environment values
├── modules/               # Reusable Terraform modules
│   ├── vpc/              # VPC and networking
│   ├── security_groups/  # Security group definitions
│   ├── rds/              # Database infrastructure
│   ├── ecs/              # Container orchestration
│   ├── alb/              # Load balancer configuration
│   └── cloudwatch/       # Monitoring and logging
├── scripts/               # Deployment and utility scripts
│   ├── deploy-env.sh     # Multi-environment deployment (Bash)
│   ├── deploy-env.ps1    # Multi-environment deployment (PowerShell)
│   ├── manage-workspaces.sh # Workspace management
│   ├── compare-environments.sh # Environment comparison
│   ├── health-check.py   # Health check validation
│   ├── smoke-tests.py    # Post-deployment testing
│   ├── start-blue-green-deployment.py # CodeDeploy integration
│   └── get-rds-credentials.sh # Secrets Manager integration
├── .github/workflows/     # GitHub Actions CI/CD workflows
│   ├── ci-cd-pipeline.yml # Main CI/CD pipeline
│   └── blue-green-deployment.yml # Blue/green deployment workflow
├── appspec.yml            # AWS CodeDeploy configuration
├── docs/                  # Additional documentation
├── MULTI_ENVIRONMENT_README.md # Multi-environment setup guide
├── CI_CD_README.md        # CI/CD pipeline documentation
└── README.md             # This file
```

## 🚀 Quick Start

### Multi-Environment Support

This infrastructure now supports multiple environments with environment-specific configurations:

- **Production**: Full-scale, high-availability deployment
- **Development**: Minimal resources for developer testing
- **QA**: Medium-scale for quality assurance testing
- **Test**: Minimal resources for automated testing

For detailed multi-environment setup and usage, see [MULTI_ENVIRONMENT_README.md](MULTI_ENVIRONMENT_README.md).

### Prerequisites

1. **Terraform** >= 1.0
2. **AWS CLI** configured with appropriate credentials
3. **S3 bucket** for Terraform state storage
4. **DynamoDB table** for state locking
5. **AWS credentials** with necessary permissions

### Initial Setup

1. **Clone and navigate to the repository:**
   ```bash
   cd terraform-production
   ```

2. **Configure your backend (update `main.tf`):**
   ```hcl
   backend "s3" {
     bucket = "your-terraform-state-bucket"
     key    = "production/terraform.tfstate"
     region = "us-east-1"
     dynamodb_table = "terraform-state-lock"
     encrypt        = true
   }
   ```

3. **Update environment configuration:**
   - Edit `environments/production.tfvars`
   - Update project name, domain, and other environment-specific values
   - Configure AWS account IDs and ARNs

4. **Initialize Terraform:**
   ```bash
   terraform init
   ```

5. **Plan the deployment:**
   ```bash
   terraform plan -var-file="environments/production.tfvars"
   ```

6. **Apply the configuration:**
   ```bash
   terraform apply -var-file="environments/production.tfvars"
   ```

## 🚀 CI/CD Pipeline with AWS CodeDeploy

This infrastructure includes a comprehensive **CI/CD pipeline** using GitHub Actions and AWS CodeDeploy for automated deployments and blue/green deployments across all environments.

### Pipeline Features
- **Automated Security Scanning**: Trivy and Checkov for vulnerability detection
- **Multi-Environment Deployment**: Development, QA, and Production automation
- **Blue/Green Deployments**: Zero-downtime deployments using AWS CodeDeploy
- **Comprehensive Testing**: Health checks, smoke tests, and performance validation
- **Automated Rollbacks**: Built-in rollback mechanisms for failed deployments

### Quick Start
```bash
# Run health checks
python scripts/health-check.py --environment production

# Execute blue/green deployment
python scripts/start-blue-green-deployment.py --environment production --wait

# Run smoke tests
python scripts/smoke-tests.py --environment qa
```

For detailed CI/CD setup and usage, see [CI_CD_README.md](CI_CD_README.md).

## 🔐 AWS Secrets Manager Integration

The infrastructure now includes **AWS Secrets Manager** for secure credential storage, particularly for RDS database credentials. This provides several security benefits:

### Features
- **Automatic credential storage** in AWS Secrets Manager
- **Secure encryption** of sensitive data at rest and in transit
- **Centralized management** of database credentials
- **Automatic rotation** support (can be configured)
- **IAM-based access control** for applications and users

### How It Works
1. **RDS Module** automatically creates a Secrets Manager secret
2. **Database credentials** are stored securely in the secret
3. **Applications** retrieve credentials using AWS SDKs or CLI
4. **No hardcoded passwords** in configuration files

### Usage Examples

#### Retrieve Credentials via AWS CLI
```bash
# Get the secret value
aws secretsmanager get-secret-value \
  --secret-id "my-app-production-rds-credentials" \
  --region us-east-1

# Extract specific values
aws secretsmanager get-secret-value \
  --secret-id "my-app-production-rds-credentials" \
  --region us-east-1 \
  --query 'SecretString' \
  --output text | jq -r '.password'
```

#### Using the Provided Scripts
```bash
# Shell script
./scripts/get-rds-credentials.sh "my-app-production-rds-credentials" "us-east-1"

# Python script
python scripts/get-rds-credentials.py "my-app-production-rds-credentials" --region us-east-1
```

#### Application Integration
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

### Security Best Practices
- **Never hardcode credentials** in Terraform files
- **Use environment variables** for sensitive data during deployment
- **Enable encryption at rest** for all resources
- **Use IAM roles** instead of access keys when possible
- **Regularly rotate credentials** stored in Secrets Manager
- **Monitor access** using CloudTrail and CloudWatch

## 🔧 Configuration

### Environment Variables

Set these environment variables for sensitive data:

```bash
export TF_VAR_rds_password="your-secure-password"
export TF_VAR_certificate_arn="arn:aws:acm:region:account:certificate/id"
export TF_VAR_route53_zone_id="Z1234567890ABCDEFGHIJ"
```

### Key Configuration Files

- **`main.tf`**: Main infrastructure configuration
- **`variables.tf`**: All configurable variables with validation
- **`environments/production.tfvars`**: Production-specific values
- **`locals.tf`**: Computed values and common tags

## 🏛️ Modules

### VPC Module (`modules/vpc/`)

- Creates VPC with public and private subnets
- Configures NAT Gateways for private subnet internet access
- Sets up route tables and internet gateway
- Supports VPN Gateway (optional)

### Security Groups Module (`modules/security_groups/`)

- ALB security group (HTTP/HTTPS inbound)
- ECS security group (traffic from ALB)
- RDS security group (traffic from ECS)
- Redis security group (optional)
- Bastion host security group (optional)

### RDS Module (`modules/rds/`)

- Multi-AZ RDS instance with encryption
- Automated backups and maintenance windows
- Performance Insights and monitoring
- Read replicas (optional)
- CloudWatch alarms

### ECS Module (`modules/ecs/`)

- Fargate cluster with container insights
- Service with auto-scaling policies
- Task definition with health checks
- Service discovery and service connect
- CloudWatch logging

### ALB Module (`modules/alb/`)

- Application Load Balancer with SSL termination
- Target group with health checks
- S3 access logging with lifecycle policies
- WAF integration (optional)
- Route53 alias records

### CloudWatch Module (`modules/cloudwatch/`)

- Log groups for application, system, and security logs
- Comprehensive dashboard with key metrics
- CloudWatch alarms for critical metrics
- Log metric filters and insights queries

## 🔒 Security Features

- **Encryption at rest** for RDS and S3
- **Encryption in transit** with SSL/TLS
- **Least-privilege security groups**
- **Private subnets** for application and database
- **WAF protection** (optional)
- **CloudTrail logging** (configure separately)
- **IAM roles** with minimal permissions

## 📊 Monitoring and Alerting

### CloudWatch Metrics

- ECS service metrics (CPU, memory, network)
- RDS performance metrics
- ALB request metrics and response times
- Custom application metrics

### CloudWatch Alarms

- High CPU and memory utilization
- High error rates and response times
- Database connection limits
- Storage space warnings

### CloudWatch Dashboard

- Real-time infrastructure overview
- Performance metrics visualization
- Log analysis and insights

## 🔄 Auto-scaling

### ECS Service Auto-scaling

- **CPU-based scaling**: Scales based on CPU utilization
- **Memory-based scaling**: Scales based on memory utilization
- **Scheduled scaling**: Scales up/down based on time patterns
- **Cooldown periods**: Prevents rapid scaling oscillations

### Configuration

```hcl
# Auto-scaling settings in production.tfvars
min_capacity = 3
max_capacity = 15
cpu_target_value = 70
memory_target_value = 80
scale_in_cooldown = 300
scale_out_cooldown = 60
```

## 🚨 Backup and Recovery

### RDS Backups

- **Automated backups** with configurable retention
- **Point-in-time recovery** capability
- **Multi-AZ deployment** for high availability
- **Read replicas** for read scaling

### S3 Lifecycle Policies

- **ALB access logs** with automated rotation
- **Cost optimization** with storage class transitions
- **Compliance** with retention policies

## 🌐 DNS and Domain Management

### Route53 Configuration

- **Alias records** for ALB
- **Health checks** for failover
- **Geolocation routing** (if needed)
- **SSL certificate** management

## 📝 Logging and Auditing

### Application Logs

- **Structured logging** to CloudWatch
- **Log retention** policies
- **Log analysis** with CloudWatch Insights
- **Error tracking** and alerting

### Infrastructure Logs

- **ALB access logs** to S3
- **CloudTrail** for API calls
- **VPC Flow Logs** for network traffic
- **RDS audit logs**

## 🚀 Deployment Strategies

### Blue-Green Deployment

- **ECS service updates** with zero downtime
- **Health check validation** before traffic switch
- **Rollback capability** on failures
- **Circuit breaker** for deployment protection

### Configuration Management

- **Environment-specific** configurations
- **Secrets management** via AWS Secrets Manager
- **Parameter validation** and constraints
- **Tag-based** resource organization

## 🧪 Testing and Validation

### Pre-deployment Checks

1. **Terraform plan** validation
2. **Security group** rule review
3. **IAM policy** validation
4. **Network ACL** verification

### Post-deployment Validation

1. **Health check** verification
2. **SSL certificate** validation
3. **Database connectivity** testing
4. **Monitoring** setup verification

## 🔧 Maintenance and Updates

### Regular Maintenance

- **Security patches** and updates
- **Terraform version** updates
- **AWS provider** updates
- **Backup verification**

### Scaling Operations

- **Capacity planning** and adjustments
- **Performance tuning** based on metrics
- **Cost optimization** and rightsizing
- **Disaster recovery** testing

## 📚 Additional Resources

### Documentation

- [AWS Well-Architected Framework](https://aws.amazon.com/architecture/well-architected/)
- [Terraform Best Practices](https://www.terraform.io/docs/cloud/guides/recommended-practices/)
- [ECS Best Practices](https://docs.aws.amazon.com/AmazonECS/latest/bestpracticesguide/)
- [RDS Best Practices](https://docs.aws.amazon.com/AmazonRDS/latest/UserGuide/CHAP_BestPractices.html)

### Tools and Extensions

- **Terraform Cloud** for remote state and collaboration
- **Atlantis** for GitOps workflows
- **Terragrunt** for DRY configurations
- **Terraform Validator** for policy compliance

## 🤝 Contributing

1. **Fork** the repository
2. **Create** a feature branch
3. **Make** your changes
4. **Test** thoroughly
5. **Submit** a pull request

## 📄 License

This project is licensed under the MIT License - see the LICENSE file for details.

## 🆘 Support

For support and questions:

- **Issues**: Create a GitHub issue
- **Documentation**: Check the docs/ directory
- **Community**: Join our Slack/Discord

## 🔄 Version History

- **v1.0.0**: Initial production-ready configuration
- **v1.1.0**: Added CloudWatch Insights and log analysis
- **v1.2.0**: Enhanced security groups and WAF integration
- **v1.3.0**: Added scheduled scaling and service discovery

---

**⚠️ Important**: This configuration is designed for production use. Always review and customize according to your specific requirements, compliance needs, and security policies before deployment.
