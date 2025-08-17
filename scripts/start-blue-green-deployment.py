#!/usr/bin/env python3
"""
Blue/Green Deployment Script using AWS CodeDeploy
Manages blue/green deployments for ECS services
"""

import argparse
import boto3
import json
import time
import sys
from typing import Dict, Optional
from botocore.exceptions import ClientError, NoCredentialsError


class BlueGreenDeployer:
    def __init__(self, environment: str, region: str = "us-east-1"):
        self.environment = environment
        self.region = region
        self.codedeploy_client = boto3.client('codedeploy', region_name=region)
        self.ecs_client = boto3.client('ecs', region_name=region)
        self.ec2_client = boto3.client('ec2', region_name=region)
        
    def get_environment_config(self) -> Dict:
        """Get environment-specific configuration"""
        configs = {
            'development': {
                'application_name': 'my-app',
                'deployment_group_name': 'my-app-development',
                'cluster_name': 'my-app-development',
                'service_name': 'my-app-development',
                'deployment_config': 'CodeDeployDefault.ECSAllAtOnce',
                'auto_scaling_group': None
            },
            'qa': {
                'application_name': 'my-app',
                'deployment_group_name': 'my-app-qa',
                'cluster_name': 'my-app-qa',
                'service_name': 'my-app-qa',
                'deployment_config': 'CodeDeployDefault.ECSAllAtOnce',
                'auto_scaling_group': None
            },
            'production': {
                'application_name': 'my-app',
                'deployment_group_name': 'my-app-production',
                'cluster_name': 'my-app-production',
                'service_name': 'my-app-production',
                'deployment_config': 'CodeDeployDefault.ECSAllAtOnce',
                'auto_scaling_group': 'my-app-production-asg'
            }
        }
        return configs.get(self.environment, {})
    
    def create_or_update_deployment_group(self) -> bool:
        """Create or update CodeDeploy deployment group"""
        config = self.get_environment_config()
        
        try:
            # Check if deployment group exists
            try:
                response = self.codedeploy_client.get_deployment_group(
                    applicationName=config['application_name'],
                    deploymentGroupName=config['deployment_group_name']
                )
                print(f"✅ Deployment group '{config['deployment_group_name']}' already exists")
                return True
            except ClientError as e:
                if e.response['Error']['Code'] == 'DeploymentGroupDoesNotExistException':
                    print(f"📝 Creating deployment group '{config['deployment_group_name']}'...")
                else:
                    raise
            
            # Create deployment group
            deployment_group_config = {
                'applicationName': config['application_name'],
                'deploymentGroupName': config['deployment_group_name'],
                'deploymentConfigName': config['deployment_config'],
                'ecsServices': [{
                    'serviceName': config['service_name'],
                    'clusterName': config['cluster_name']
                }]
            }
            
            # Add auto scaling group for production
            if config['auto_scaling_group']:
                deployment_group_config['autoScalingGroups'] = [config['auto_scaling_group']]
            
            response = self.codedeploy_client.create_deployment_group(**deployment_group_config)
            print(f"✅ Deployment group '{config['deployment_group_name']}' created successfully")
            return True
            
        except ClientError as e:
            print(f"❌ Failed to create deployment group: {e}")
            return False
    
    def get_current_task_definition(self) -> Optional[str]:
        """Get current task definition ARN"""
        config = self.get_environment_config()
        
        try:
            response = self.ecs_client.describe_services(
                cluster=config['cluster_name'],
                services=[config['service_name']]
            )
            
            if response['services'] and response['services'][0]['taskDefinition']:
                return response['services'][0]['taskDefinition']
            
            return None
            
        except ClientError as e:
            print(f"❌ Failed to get current task definition: {e}")
            return None
    
    def create_app_spec_content(self, task_definition_arn: str) -> str:
        """Create AppSpec content for CodeDeploy"""
        config = self.get_environment_config()
        
        app_spec = {
            "version": 0.1,
            "Resources": [{
                "TargetService": {
                    "Type": "AWS::ECS::Service",
                    "Properties": {
                        "TaskDefinition": task_definition_arn,
                        "LoadBalancerInfo": {
                            "ContainerName": "my-app",
                            "ContainerPort": 8080
                        }
                    }
                }
            }]
        }
        
        return json.dumps(app_spec)
    
    def start_deployment(self, deployment_type: str = "blue-green", 
                        rollback_on_failure: bool = True) -> Optional[str]:
        """Start blue/green deployment"""
        config = self.get_environment_config()
        
        try:
            # Ensure deployment group exists
            if not self.create_or_update_deployment_group():
                return None
            
            # Get current task definition
            current_task_def = self.get_current_task_definition()
            if not current_task_def:
                print("❌ No current task definition found")
                return None
            
            print(f"📋 Current task definition: {current_task_def}")
            
            # Create AppSpec content
            app_spec_content = self.create_app_spec_content(current_task_def)
            
            # Start deployment
            deployment_config = {
                'applicationName': config['application_name'],
                'deploymentGroupName': config['deployment_group_name'],
                'revision': {
                    'revisionType': 'AppSpecContent',
                    'appSpecContent': {
                        'content': app_spec_content
                    }
                },
                'deploymentConfigName': config['deployment_config'],
                'autoRollbackConfiguration': {
                    'enabled': rollback_on_failure,
                    'events': ['DEPLOYMENT_FAILURE']
                }
            }
            
            # Add deployment type specific configuration
            if deployment_type == "canary":
                deployment_config['deploymentStyle'] = {
                    'deploymentType': 'IN_PLACE',
                    'deploymentOption': 'WITH_TRAFFIC_CONTROL'
                }
            elif deployment_type == "linear":
                deployment_config['deploymentStyle'] = {
                    'deploymentType': 'IN_PLACE',
                    'deploymentOption': 'WITH_TRAFFIC_CONTROL'
                }
            
            print(f"🚀 Starting {deployment_type} deployment...")
            response = self.codedeploy_client.create_deployment(**deployment_config)
            
            deployment_id = response['deploymentId']
            print(f"✅ Deployment started successfully")
            print(f"   Deployment ID: {deployment_id}")
            print(f"   Status: {response.get('deploymentStatus', 'Unknown')}")
            
            return deployment_id
            
        except ClientError as e:
            print(f"❌ Failed to start deployment: {e}")
            return None
    
    def wait_for_deployment(self, deployment_id: str, timeout_minutes: int = 30) -> bool:
        """Wait for deployment to complete"""
        print(f"⏳ Waiting for deployment {deployment_id} to complete...")
        
        start_time = time.time()
        timeout_seconds = timeout_minutes * 60
        
        while time.time() - start_time < timeout_seconds:
            try:
                response = self.codedeploy_client.get_deployment(
                    deploymentId=deployment_id
                )
                
                status = response['deploymentInfo']['status']
                print(f"   Current status: {status}")
                
                if status in ['Succeeded', 'Failed', 'Stopped']:
                    if status == 'Succeeded':
                        print("✅ Deployment completed successfully!")
                        return True
                    else:
                        print(f"❌ Deployment {status.lower()}")
                        return False
                
                time.sleep(30)  # Wait 30 seconds before checking again
                
            except ClientError as e:
                print(f"❌ Error checking deployment status: {e}")
                return False
        
        print(f"⏰ Deployment timed out after {timeout_minutes} minutes")
        return False


def main():
    parser = argparse.ArgumentParser(description='Start Blue/Green Deployment with AWS CodeDeploy')
    parser.add_argument('--environment', '-e', required=True,
                       choices=['development', 'qa', 'production'],
                       help='Environment to deploy to')
    parser.add_argument('--deployment-type', '-t', default='blue-green',
                       choices=['blue-green', 'canary', 'linear'],
                       help='Deployment type (default: blue-green)')
    parser.add_argument('--rollback-on-failure', '-r', type=bool, default=True,
                       help='Enable automatic rollback on failure (default: True)')
    parser.add_argument('--region', default='us-east-1',
                       help='AWS region (default: us-east-1)')
    parser.add_argument('--wait', '-w', action='store_true',
                       help='Wait for deployment to complete')
    parser.add_argument('--timeout', type=int, default=30,
                       help='Timeout in minutes for deployment completion (default: 30)')
    
    args = parser.parse_args()
    
    try:
        # Initialize deployer
        deployer = BlueGreenDeployer(args.environment, args.region)
        
        # Start deployment
        deployment_id = deployer.start_deployment(
            deployment_type=args.deployment_type,
            rollback_on_failure=args.rollback_on_failure
        )
        
        if not deployment_id:
            print("❌ Failed to start deployment")
            sys.exit(1)
        
        # Wait for completion if requested
        if args.wait:
            success = deployer.wait_for_deployment(deployment_id, args.timeout)
            if not success:
                sys.exit(1)
        
        print(f"🎉 Deployment process completed successfully!")
        print(f"   Deployment ID: {deployment_id}")
        print(f"   Environment: {args.environment}")
        print(f"   Type: {args.deployment_type}")
        
    except NoCredentialsError:
        print("❌ AWS credentials not configured")
        sys.exit(1)
    except Exception as e:
        print(f"❌ Unexpected error: {e}")
        sys.exit(1)


if __name__ == "__main__":
    main()
