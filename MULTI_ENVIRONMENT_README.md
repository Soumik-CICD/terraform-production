# Multi-Environment Terraform Infrastructure

This repository now supports multiple environments (production, development, qa, and test) with environment-specific configurations and deployment scripts.

## 🏗️ Environment Architecture

### Environment Tiers

| Environment | Purpose | Resources | Cost | Security |
|-------------|---------|-----------|------|----------|
| **Production** | Live production workload | Full-scale, Multi-AZ | High | Maximum |
| **Development** | Developer testing | Minimal, Single-AZ | Low | Standard |
| **QA** | Quality assurance testing | Medium-scale, Single-AZ | Medium | Standard |
| **Test** | Automated testing | Minimal, Single-AZ | Low | Standard |

### Resource Scaling by Environment

```
Production:  db.t3.large (200GB) + 3-15 ECS tasks + Multi-AZ + WAF
QA:         db.t3.small (50GB)  + 2-5 ECS tasks  + Single-AZ
Development: db.t3.micro (20GB) + 1-3 ECS tasks  + Single-AZ
Test:        db.t3.micro (20GB) + 1-2 ECS tasks  + Single-AZ
```

## 📁 Environment Configuration Files

### File Structure
```
environments/
├── common.tfvars          # Shared configuration across environments
├── production.tfvars      # Production-specific settings
├── development.tfvars     # Development-specific settings
├── qa.tfvars             # QA-specific settings
└── test.tfvars           # Test-specific settings
```

### Configuration Inheritance
- **Base Configuration**: `common.tfvars` contains shared values
- **Environment Overrides**: Each environment file overrides specific values
- **No Duplication**: Common settings are defined once and inherited

## 🚀 Deployment Scripts

### PowerShell (Windows)
```powershell
# Plan development environment
.\scripts\deploy-env.ps1 development plan

# Apply production environment
.\scripts\deploy-env.ps1 production apply

# Destroy test environment
.\scripts\deploy-env.ps1 test destroy
```

### Bash (Linux/macOS)
```bash
# Plan development environment
./scripts/deploy-env.sh development plan

# Apply production environment
./scripts/deploy-env.sh production apply

# Destroy test environment
./scripts/deploy-env.sh test destroy
```

### Available Actions
- `init` - Initialize Terraform
- `plan` - Plan changes (default)
- `apply` - Apply changes
- `destroy` - Destroy resources
- `validate` - Validate configuration
- `output` - Show outputs
- `refresh` - Refresh state

## 🔧 Environment Management

### Workspace Management
```bash
# List all workspaces
./scripts/manage-workspaces.sh list

# Create and select development workspace
./scripts/manage-workspaces.sh development create
./scripts/manage-workspaces.sh development select

# Show workspace information
./scripts/manage-workspaces.sh production show
```

### Environment Comparison
```bash
# Compare development vs production
./scripts/compare-environments.sh development production

# Compare QA vs test
./scripts/compare-environments.sh qa test
```

## 📊 Environment-Specific Configurations

### Production Environment
- **RDS**: `db.t3.large` with 200GB storage, Multi-AZ enabled
- **ECS**: 3-15 tasks with auto-scaling
- **Security**: WAF enabled, SSL termination, deletion protection
- **Monitoring**: Full CloudWatch monitoring, X-Ray tracing
- **Backup**: 35-day retention, automated backups

### Development Environment
- **RDS**: `db.t3.micro` with 20GB storage, Single-AZ
- **ECS**: 1-3 tasks with basic auto-scaling
- **Security**: Basic encryption, no WAF
- **Monitoring**: Minimal monitoring, no X-Ray
- **Backup**: 1-day retention, no automated backups

### QA Environment
- **RDS**: `db.t3.small` with 50GB storage, Single-AZ
- **ECS**: 2-5 tasks with auto-scaling
- **Security**: Basic encryption, no WAF
- **Monitoring**: Basic CloudWatch monitoring
- **Backup**: 7-day retention, automated backups

### Test Environment
- **RDS**: `db.t3.micro` with 20GB storage, Single-AZ
- **ECS**: 1-2 tasks with basic auto-scaling
- **Security**: Basic encryption, no WAF
- **Monitoring**: Minimal monitoring
- **Backup**: 1-day retention, no automated backups

## 🔐 Secrets Manager Integration

### Environment-Specific Secrets
Each environment creates its own Secrets Manager secret:
- **Production**: `my-app-production-rds-credentials`
- **Development**: `my-app-development-rds-credentials`
- **QA**: `my-app-qa-rds-credentials`
- **Test**: `my-app-test-rds-credentials`

### Secret Retrieval
```bash
# Get development credentials
./scripts/get-rds-credentials.sh "my-app-development-rds-credentials" "us-east-1"

# Get production credentials
./scripts/get-rds-credentials.sh "my-app-production-rds-credentials" "us-east-1"
```

## 💰 Cost Optimization

### Environment Cost Profiles
```
Production: ~$500-1000/month (full-scale, high-availability)
QA:         ~$150-300/month  (medium-scale, testing)
Development: ~$50-100/month   (minimal-scale, development)
Test:        ~$30-80/month    (minimal-scale, automated testing)
```

### Cost-Saving Features
- **Development/Test**: Single-AZ deployments
- **Resource Scaling**: Smaller instance types for non-production
- **Monitoring**: Reduced monitoring for development environments
- **Backup**: Minimal backup retention for development

## 🚨 Safety Features

### Production Protection
- **Confirmation Prompts**: Double-confirmation for production changes
- **Deletion Protection**: RDS deletion protection enabled
- **Multi-AZ**: High availability configuration
- **WAF**: Web Application Firewall protection

### Environment Isolation
- **Separate State Files**: Each environment has its own Terraform state
- **VPC Isolation**: Different CIDR ranges for each environment
- **Resource Naming**: Clear environment prefixes on all resources

## 📋 Deployment Workflow

### 1. Environment Setup
```bash
# Create and select environment workspace
./scripts/manage-workspaces.sh development create
./scripts/manage-workspaces.sh development select
```

### 2. Configuration Review
```bash
# Compare with production to understand differences
./scripts/compare-environments.sh development production
```

### 3. Deployment
```bash
# Plan changes
./scripts/deploy-env.sh development plan

# Apply changes
./scripts/deploy-env.sh development apply
```

### 4. Validation
```bash
# Check outputs
./scripts/deploy-env.sh development output

# Validate configuration
./scripts/deploy-env.sh development validate
```

## 🔄 Environment Promotion

### Development → QA → Production
1. **Development**: Test new features and configurations
2. **QA**: Validate changes in a production-like environment
3. **Production**: Deploy validated changes

### Promotion Process
```bash
# 1. Deploy to development
./scripts/deploy-env.sh development apply

# 2. Test and validate
./scripts/deploy-env.sh development output

# 3. Deploy to QA
./scripts/deploy-env.sh qa apply

# 4. Final testing
./scripts/deploy-env.sh qa output

# 5. Deploy to production
./scripts/deploy-env.sh production apply
```

## 🛠️ Customization

### Adding New Environments
1. **Create Environment File**: `environments/new-env.tfvars`
2. **Update Scripts**: Add new environment to deployment scripts
3. **Configure Resources**: Set environment-specific values
4. **Test Deployment**: Validate the new environment

### Environment Variables
```bash
# Set environment-specific variables
export TF_VAR_environment="development"
export TF_VAR_rds_password="dev-password"

# Deploy with custom variables
./scripts/deploy-env.sh development apply
```

## 📚 Best Practices

### Environment Management
- **Never share state files** between environments
- **Use consistent naming** conventions across environments
- **Regular cleanup** of development/test environments
- **Monitor costs** for each environment separately

### Security
- **Production credentials** should be different from development
- **Access control** should be environment-specific
- **Audit logs** should be enabled for production
- **Regular rotation** of secrets and credentials

### Deployment
- **Always plan** before applying changes
- **Test in development** before promoting to production
- **Use workspaces** to manage multiple environments
- **Backup state files** before major changes

## 🆘 Troubleshooting

### Common Issues

#### Environment Not Found
```bash
# Check if environment file exists
ls -la environments/

# Verify environment name in script
./scripts/deploy-env.sh --help
```

#### State File Conflicts
```bash
# Check current workspace
terraform workspace show

# List all workspaces
./scripts/manage-workspaces.sh list

# Select correct workspace
./scripts/manage-workspaces.sh development select
```

#### Configuration Errors
```bash
# Validate configuration
./scripts/deploy-env.sh development validate

# Check for syntax errors
terraform fmt -check
terraform validate
```

### Getting Help
1. **Check Scripts**: Review deployment and management scripts
2. **Compare Environments**: Use comparison script to identify differences
3. **Validate Configuration**: Run validation commands
4. **Check Logs**: Review Terraform and AWS CloudTrail logs

## 🔮 Future Enhancements

### Planned Features
- **Environment Templates**: Pre-built environment configurations
- **Automated Testing**: Integration with CI/CD pipelines
- **Cost Monitoring**: Real-time cost tracking per environment
- **Policy Enforcement**: Automated compliance checking

### Integration Possibilities
- **GitOps**: Automated deployments from Git changes
- **Infrastructure as Code**: Version-controlled environment configurations
- **Multi-Region**: Support for multiple AWS regions
- **Hybrid Cloud**: Integration with on-premises resources

---

**⚠️ Important**: Always review and test changes in development environments before promoting to production. Use the provided scripts and follow the established workflows for safe deployments.
