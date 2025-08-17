# CI/CD Pipeline with AWS CodeDeploy

This repository includes a comprehensive CI/CD pipeline using GitHub Actions and AWS CodeDeploy for blue/green deployments across multiple environments.

## 🚀 Overview

The CI/CD pipeline provides:
- **Automated Security Scanning**: Trivy and Checkov for vulnerability detection
- **Multi-Environment Deployment**: Development, QA, and Production
- **Blue/Green Deployments**: Zero-downtime deployments using AWS CodeDeploy
- **Comprehensive Testing**: Health checks, smoke tests, and performance validation
- **Automated Rollbacks**: Built-in rollback mechanisms for failed deployments

## 📁 Pipeline Structure

### GitHub Actions Workflows

```
.github/workflows/
├── ci-cd-pipeline.yml          # Main CI/CD pipeline
└── blue-green-deployment.yml   # Specialized blue/green deployment
```

### Scripts

```
scripts/
├── health-check.py              # Health check validation
├── smoke-tests.py               # Post-deployment testing
├── start-blue-green-deployment.py # CodeDeploy integration
└── get-rds-credentials.sh       # Secrets Manager integration
```

### Configuration Files

```
├── appspec.yml                  # CodeDeploy configuration
├── environments/                # Environment-specific configs
│   ├── common.tfvars           # Shared configuration
│   ├── production.tfvars       # Production settings
│   ├── development.tfvars      # Development settings
│   ├── qa.tfvars              # QA settings
│   └── test.tfvars            # Test settings
└── scripts/requirements.txt     # Python dependencies
```

## 🔄 CI/CD Pipeline Flow

### 1. Security & Quality Checks
- **Trivy**: Container and dependency vulnerability scanning
- **Checkov**: Infrastructure as Code security validation
- **Terraform**: Format checking and validation

### 2. Infrastructure Validation
- **Multi-environment Planning**: Parallel Terraform planning for all environments
- **Configuration Validation**: Environment-specific configuration validation
- **Artifact Storage**: Terraform plans stored as artifacts

### 3. Application Build & Test
- **Dependency Installation**: Python and Node.js dependencies
- **Unit Testing**: Application unit tests
- **Docker Build**: Container image creation
- **Integration Testing**: End-to-end functionality tests

### 4. Multi-Environment Deployment
- **Development**: Automatic deployment on `develop` branch
- **QA**: Automatic deployment on `develop` branch
- **Production**: Manual deployment on `main` branch

### 5. Post-Deployment Validation
- **Health Checks**: Infrastructure and application health validation
- **Smoke Tests**: Basic functionality verification
- **Performance Testing**: Response time and throughput validation

## 🔐 AWS CodeDeploy Integration

### Blue/Green Deployment Strategy

AWS CodeDeploy manages blue/green deployments for ECS services:

1. **Blue Environment**: Current production environment
2. **Green Environment**: New deployment environment
3. **Traffic Routing**: Gradual traffic migration
4. **Validation**: Health checks and testing
5. **Cutover**: Complete traffic switch
6. **Cleanup**: Old environment termination

### Deployment Types

- **Blue/Green**: Full environment replacement
- **Canary**: Gradual traffic shifting
- **Linear**: Incremental deployment

### AppSpec Configuration

The `appspec.yml` file defines:
- **ECS Service Configuration**: Task definition, load balancer, networking
- **Deployment Strategy**: Rolling updates, health checks, rollback
- **Lifecycle Hooks**: Pre/post-deployment validation

## 🛠️ Setup and Configuration

### 1. GitHub Secrets

Configure these secrets in your GitHub repository:

```bash
# AWS Credentials
AWS_ACCESS_KEY_ID=your-access-key
AWS_SECRET_ACCESS_KEY=your-secret-key

# Optional: Slack Notifications
SLACK_WEBHOOK_URL=your-slack-webhook
```

### 2. AWS IAM Permissions

Create an IAM user with these permissions:

```json
{
  "Version": "2012-10-17",
  "Statement": [
    {
      "Effect": "Allow",
      "Action": [
        "ecs:*",
        "ec2:*",
        "elasticloadbalancing:*",
        "codedeploy:*",
        "rds:*",
        "secretsmanager:*",
        "cloudwatch:*",
        "logs:*",
        "iam:PassRole"
      ],
      "Resource": "*"
    }
  ]
}
```

### 3. CodeDeploy Application Setup

```bash
# Create CodeDeploy application
aws deploy create-application --application-name my-app

# Create deployment groups for each environment
aws deploy create-deployment-group \
  --application-name my-app \
  --deployment-group-name my-app-production \
  --deployment-config-name CodeDeployDefault.ECSAllAtOnce \
  --ecs-services serviceName=my-app-production,clusterName=my-app-production
```

## 🚀 Usage Examples

### Manual Deployment

#### Deploy to Development
```bash
# Via GitHub Actions UI
# 1. Go to Actions > CI/CD Pipeline
# 2. Click "Run workflow"
# 3. Select environment: development
# 4. Select action: apply
```

#### Blue/Green Deployment
```bash
# Via GitHub Actions UI
# 1. Go to Actions > Blue/Green Deployment
# 2. Click "Run workflow"
# 3. Select environment: production
# 4. Select deployment type: blue-green
# 5. Enable rollback on failure
```

### Command Line Usage

#### Health Check
```bash
# Check development environment
python scripts/health-check.py --environment development

# Check production environment
python scripts/health-check.py --environment production --output json
```

#### Smoke Tests
```bash
# Run smoke tests on QA
python scripts/smoke-tests.py --environment qa

# Run with custom timeout
python scripts/smoke-tests.py --environment production --timeout 30
```

#### Blue/Green Deployment
```bash
# Start deployment to production
python scripts/start-blue-green-deployment.py \
  --environment production \
  --deployment-type blue-green \
  --wait \
  --timeout 45
```

## 🔍 Monitoring and Validation

### Health Checks

The pipeline includes comprehensive health checks:

- **ECS Service Health**: Task count, status, and availability
- **ALB Health**: Target group health and routing
- **RDS Health**: Database status and connectivity
- **Application Health**: Endpoint responsiveness and status codes

### Smoke Tests

Post-deployment validation includes:

- **Endpoint Testing**: All critical application endpoints
- **Response Time Validation**: Performance threshold checking
- **Service Integration**: ECS, ALB, and RDS integration
- **Error Handling**: Timeout and failure scenario testing

### Performance Metrics

- **Response Times**: Average and maximum response times
- **Throughput**: Requests per second handling
- **Error Rates**: 4xx and 5xx error percentages
- **Resource Utilization**: CPU, memory, and network usage

## 🚨 Rollback and Recovery

### Automatic Rollback

The pipeline includes automatic rollback mechanisms:

- **Health Check Failures**: Automatic rollback on health check failures
- **Performance Degradation**: Rollback on response time violations
- **Error Rate Thresholds**: Rollback on high error rates
- **Manual Rollback**: Manual rollback trigger capability

### Rollback Process

1. **Detection**: Automated failure detection
2. **Validation**: Pre-rollback health checks
3. **Traffic Switch**: Route traffic back to previous version
4. **Environment Cleanup**: Terminate failed deployment
5. **Notification**: Alert team of rollback event

## 📊 Pipeline Metrics

### Key Performance Indicators

- **Deployment Success Rate**: Percentage of successful deployments
- **Deployment Duration**: Time from commit to production
- **Rollback Rate**: Frequency of deployment rollbacks
- **Test Coverage**: Percentage of code covered by tests
- **Security Issues**: Number of vulnerabilities detected

### Monitoring and Alerting

- **GitHub Actions**: Real-time pipeline status
- **AWS CloudWatch**: Infrastructure metrics and alarms
- **Slack Notifications**: Deployment status and alerts
- **Custom Dashboards**: Pipeline performance visualization

## 🔧 Customization

### Environment-Specific Configuration

Each environment can have custom:
- **Deployment Strategies**: Different deployment types per environment
- **Testing Requirements**: Environment-specific test suites
- **Performance Thresholds**: Different performance expectations
- **Security Policies**: Environment-specific security requirements

### Pipeline Modifications

- **Additional Stages**: Custom validation steps
- **Integration Points**: Third-party service integration
- **Notification Channels**: Custom notification systems
- **Artifact Storage**: Custom artifact management

## 🆘 Troubleshooting

### Common Issues

#### Deployment Failures
```bash
# Check deployment status
aws deploy get-deployment --deployment-id d-1234567890

# View deployment logs
aws deploy get-deployment-target --deployment-id d-1234567890 --target-id target-id
```

#### Health Check Failures
```bash
# Run manual health check
python scripts/health-check.py --environment production

# Check specific component
python scripts/health-check.py --environment production --component ecs
```

#### Performance Issues
```bash
# Run smoke tests with detailed output
python scripts/smoke-tests.py --environment production --verbose

# Check response times
python scripts/performance-test.py --environment production
```

### Debug Mode

Enable debug logging:
```bash
# Set debug environment variable
export DEBUG=true

# Run scripts with debug output
python scripts/health-check.py --environment development --debug
```

## 🔮 Future Enhancements

### Planned Features

- **Multi-Region Deployment**: Cross-region deployment support
- **Advanced Testing**: Load testing and chaos engineering
- **Security Scanning**: Advanced security vulnerability detection
- **Cost Optimization**: Automated cost analysis and optimization

### Integration Possibilities

- **GitOps**: Automated deployments from Git changes
- **Feature Flags**: Dynamic feature toggling
- **A/B Testing**: Traffic splitting for feature validation
- **Canary Analysis**: Automated canary deployment analysis

## 📚 Best Practices

### Security

- **Secret Management**: Use GitHub Secrets for sensitive data
- **IAM Roles**: Implement least-privilege access
- **Vulnerability Scanning**: Regular security scanning
- **Access Control**: Restrict deployment permissions

### Reliability

- **Health Checks**: Comprehensive health validation
- **Rollback Strategy**: Automated rollback mechanisms
- **Testing**: Thorough pre and post-deployment testing
- **Monitoring**: Real-time deployment monitoring

### Performance

- **Parallel Execution**: Parallel environment deployments
- **Artifact Caching**: Efficient artifact management
- **Resource Optimization**: Optimize resource usage
- **Timeout Management**: Appropriate timeout configurations

---

**⚠️ Important**: Always test deployments in development environments before promoting to production. Monitor deployments closely and have rollback procedures ready.
