#!/usr/bin/env python3
"""
Health Check Script for Multi-Environment Deployments
Checks the health of deployed applications across different environments
"""

import argparse
import boto3
import json
import requests
import time
import sys
from typing import Dict, List, Optional
from botocore.exceptions import ClientError, NoCredentialsError


class HealthChecker:
    def __init__(self, environment: str, region: str = "us-east-1"):
        self.environment = environment
        self.region = region
        self.ecs_client = boto3.client('ecs', region_name=region)
        self.alb_client = boto3.client('elbv2', region_name=region)
        self.rds_client = boto3.client('rds', region_name=region)
        
    def get_environment_config(self) -> Dict:
        """Get environment-specific configuration"""
        configs = {
            'development': {
                'cluster_name': 'my-app-development',
                'service_name': 'my-app-development',
                'alb_name': 'my-app-development-alb',
                'health_check_path': '/health',
                'expected_status': 200
            },
            'qa': {
                'cluster_name': 'my-app-qa',
                'service_name': 'my-app-qa',
                'alb_name': 'my-app-qa-alb',
                'health_check_path': '/health',
                'expected_status': 200
            },
            'production': {
                'cluster_name': 'my-app-production',
                'service_name': 'my-app-production',
                'alb_name': 'my-app-production-alb',
                'health_check_path': '/health',
                'expected_status': 200
            }
        }
        return configs.get(self.environment, {})
    
    def check_ecs_service_health(self) -> Dict:
        """Check ECS service health"""
        config = self.get_environment_config()
        try:
            response = self.ecs_client.describe_services(
                cluster=config['cluster_name'],
                services=[config['service_name']]
            )
            
            if not response['services']:
                return {'status': 'error', 'message': 'Service not found'}
            
            service = response['services'][0]
            desired_count = service['desiredCount']
            running_count = service['runningCount']
            pending_count = service['pendingCount']
            
            if running_count == desired_count and pending_count == 0:
                return {
                    'status': 'healthy',
                    'desired_count': desired_count,
                    'running_count': running_count,
                    'pending_count': pending_count
                }
            else:
                return {
                    'status': 'unhealthy',
                    'desired_count': desired_count,
                    'running_count': running_count,
                    'pending_count': pending_count
                }
                
        except ClientError as e:
            return {'status': 'error', 'message': str(e)}
    
    def check_alb_health(self) -> Dict:
        """Check Application Load Balancer health"""
        config = self.get_environment_config()
        try:
            # Get ALB by name
            response = self.alb_client.describe_load_balancers()
            alb = None
            for lb in response['LoadBalancers']:
                if config['alb_name'] in lb['LoadBalancerName']:
                    alb = lb
                    break
            
            if not alb:
                return {'status': 'error', 'message': 'ALB not found'}
            
            # Get target group health
            target_groups = self.alb_client.describe_target_groups(
                LoadBalancerArn=alb['LoadBalancerArn']
            )
            
            healthy_targets = 0
            total_targets = 0
            
            for tg in target_groups['TargetGroups']:
                health_response = self.alb_client.describe_target_health(
                    TargetGroupArn=tg['TargetGroupArn']
                )
                
                for target in health_response['TargetHealthDescriptions']:
                    total_targets += 1
                    if target['TargetHealth']['State'] == 'healthy':
                        healthy_targets += 1
            
            if healthy_targets == total_targets and total_targets > 0:
                return {
                    'status': 'healthy',
                    'healthy_targets': healthy_targets,
                    'total_targets': total_targets
                }
            else:
                return {
                    'status': 'unhealthy',
                    'healthy_targets': healthy_targets,
                    'total_targets': total_targets
                }
                
        except ClientError as e:
            return {'status': 'error', 'message': str(e)}
    
    def check_rds_health(self) -> Dict:
        """Check RDS database health"""
        try:
            response = self.rds_client.describe_db_instances()
            
            for instance in response['DBInstances']:
                if self.environment in instance['DBInstanceIdentifier']:
                    status = instance['DBInstanceStatus']
                    if status == 'available':
                        return {
                            'status': 'healthy',
                            'db_status': status,
                            'instance_id': instance['DBInstanceIdentifier']
                        }
                    else:
                        return {
                            'status': 'unhealthy',
                            'db_status': status,
                            'instance_id': instance['DBInstanceIdentifier']
                        }
            
            return {'status': 'error', 'message': 'RDS instance not found'}
            
        except ClientError as e:
            return {'status': 'error', 'message': str(e)}
    
    def check_application_endpoint(self) -> Dict:
        """Check application endpoint health"""
        config = self.get_environment_config()
        try:
            # Get ALB DNS name
            response = self.alb_client.describe_load_balancers()
            alb_dns = None
            for lb in response['LoadBalancers']:
                if config['alb_name'] in lb['LoadBalancerName']:
                    alb_dns = lb['DNSName']
                    break
            
            if not alb_dns:
                return {'status': 'error', 'message': 'ALB DNS not found'}
            
            # Check health endpoint
            url = f"http://{alb_dns}{config['health_check_path']}"
            response = requests.get(url, timeout=10)
            
            if response.status_code == config['expected_status']:
                return {
                    'status': 'healthy',
                    'status_code': response.status_code,
                    'response_time': response.elapsed.total_seconds()
                }
            else:
                return {
                    'status': 'unhealthy',
                    'status_code': response.status_code,
                    'expected_status': config['expected_status']
                }
                
        except requests.exceptions.RequestException as e:
            return {'status': 'error', 'message': str(e)}
    
    def run_comprehensive_health_check(self) -> Dict:
        """Run comprehensive health check for all components"""
        print(f"🔍 Running health checks for {self.environment} environment...")
        
        results = {
            'environment': self.environment,
            'timestamp': time.strftime('%Y-%m-%d %H:%M:%S'),
            'checks': {}
        }
        
        # ECS Service Health
        print("📦 Checking ECS service health...")
        ecs_health = self.check_ecs_service_health()
        results['checks']['ecs'] = ecs_health
        self._print_check_result('ECS Service', ecs_health)
        
        # ALB Health
        print("🌐 Checking Application Load Balancer health...")
        alb_health = self.check_alb_health()
        results['checks']['alb'] = alb_health
        self._print_check_result('ALB', alb_health)
        
        # RDS Health
        print("🗄️  Checking RDS database health...")
        rds_health = self.check_rds_health()
        results['checks']['rds'] = rds_health
        self._print_check_result('RDS', rds_health)
        
        # Application Endpoint
        print("🚀 Checking application endpoint...")
        app_health = self.check_application_endpoint()
        results['checks']['application'] = app_health
        self._print_check_result('Application', app_health)
        
        # Overall health status
        overall_healthy = all(
            check['status'] == 'healthy' 
            for check in results['checks'].values()
        )
        
        results['overall_status'] = 'healthy' if overall_healthy else 'unhealthy'
        
        print(f"\n📊 Overall Health Status: {results['overall_status'].upper()}")
        
        return results
    
    def _print_check_result(self, component: str, result: Dict):
        """Print formatted check result"""
        status_emoji = {
            'healthy': '✅',
            'unhealthy': '❌',
            'error': '⚠️'
        }
        
        emoji = status_emoji.get(result['status'], '❓')
        print(f"  {emoji} {component}: {result['status']}")
        
        if result['status'] == 'error':
            print(f"     Error: {result['message']}")
        elif result['status'] == 'unhealthy':
            if 'message' in result:
                print(f"     Issue: {result['message']}")
            else:
                print(f"     Details: {result}")


def main():
    parser = argparse.ArgumentParser(description='Health Check for Multi-Environment Deployments')
    parser.add_argument('--environment', '-e', required=True, 
                       choices=['development', 'qa', 'production'],
                       help='Environment to check')
    parser.add_argument('--region', '-r', default='us-east-1',
                       help='AWS region (default: us-east-1)')
    parser.add_argument('--output', '-o', choices=['json', 'text'], default='text',
                       help='Output format (default: text)')
    
    args = parser.parse_args()
    
    try:
        # Initialize health checker
        checker = HealthChecker(args.environment, args.region)
        
        # Run health checks
        results = checker.run_comprehensive_health_check()
        
        # Output results
        if args.output == 'json':
            print(json.dumps(results, indent=2))
        
        # Exit with appropriate code
        if results['overall_status'] == 'healthy':
            sys.exit(0)
        else:
            sys.exit(1)
            
    except NoCredentialsError:
        print("❌ AWS credentials not configured")
        sys.exit(1)
    except Exception as e:
        print(f"❌ Unexpected error: {e}")
        sys.exit(1)


if __name__ == "__main__":
    main()
