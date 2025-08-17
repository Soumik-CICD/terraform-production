#!/usr/bin/env python3
"""
Smoke Tests Script for Multi-Environment Deployments
Runs basic functionality tests to ensure deployment was successful
"""

import argparse
import boto3
import json
import requests
import time
import sys
from typing import Dict, List
from botocore.exceptions import ClientError, NoCredentialsError


class SmokeTester:
    def __init__(self, environment: str, region: str = "us-east-1"):
        self.environment = environment
        self.region = region
        self.alb_client = boto3.client('elbv2', region_name=region)
        self.ecs_client = boto3.client('ecs', region_name=region)
        
    def get_environment_config(self) -> Dict:
        """Get environment-specific configuration"""
        configs = {
            'development': {
                'cluster_name': 'my-app-development',
                'service_name': 'my-app-development',
                'alb_name': 'my-app-development-alb',
                'test_endpoints': ['/health', '/api/status', '/'],
                'expected_status_codes': [200, 200, 200],
                'timeout': 10
            },
            'qa': {
                'cluster_name': 'my-app-qa',
                'service_name': 'my-app-qa',
                'alb_name': 'my-app-qa-alb',
                'test_endpoints': ['/health', '/api/status', '/', '/api/version'],
                'expected_status_codes': [200, 200, 200, 200],
                'timeout': 15
            },
            'production': {
                'cluster_name': 'my-app-production',
                'service_name': 'my-app-production',
                'alb_name': 'my-app-production-alb',
                'test_endpoints': ['/health', '/api/status', '/', '/api/version', '/api/health'],
                'expected_status_codes': [200, 200, 200, 200, 200],
                'timeout': 20
            }
        }
        return configs.get(self.environment, {})
    
    def get_alb_dns_name(self) -> str:
        """Get Application Load Balancer DNS name"""
        config = self.get_environment_config()
        
        try:
            response = self.alb_client.describe_load_balancers()
            
            for lb in response['LoadBalancers']:
                if config['alb_name'] in lb['LoadBalancerName']:
                    return lb['DNSName']
            
            raise Exception(f"ALB '{config['alb_name']}' not found")
            
        except ClientError as e:
            raise Exception(f"Failed to get ALB DNS name: {e}")
    
    def test_endpoint(self, base_url: str, endpoint: str, expected_status: int, 
                     timeout: int) -> Dict:
        """Test a specific endpoint"""
        url = f"{base_url}{endpoint}"
        
        try:
            start_time = time.time()
            response = requests.get(url, timeout=timeout)
            response_time = time.time() - start_time
            
            success = response.status_code == expected_status
            
            return {
                'endpoint': endpoint,
                'url': url,
                'status_code': response.status_code,
                'expected_status': expected_status,
                'success': success,
                'response_time': response_time,
                'error': None
            }
            
        except requests.exceptions.Timeout:
            return {
                'endpoint': endpoint,
                'url': url,
                'status_code': None,
                'expected_status': expected_status,
                'success': False,
                'response_time': None,
                'error': 'Timeout'
            }
        except requests.exceptions.RequestException as e:
            return {
                'endpoint': endpoint,
                'url': url,
                'status_code': None,
                'expected_status': expected_status,
                'success': False,
                'response_time': None,
                'error': str(e)
            }
    
    def test_ecs_service_health(self) -> Dict:
        """Test ECS service health"""
        config = self.get_environment_config()
        
        try:
            response = self.ecs_client.describe_services(
                cluster=config['cluster_name'],
                services=[config['service_name']]
            )
            
            if not response['services']:
                return {
                    'success': False,
                    'error': 'Service not found',
                    'details': None
                }
            
            service = response['services'][0]
            desired_count = service['desiredCount']
            running_count = service['runningCount']
            pending_count = service['pendingCount']
            
            # Check if service is healthy
            healthy = (running_count == desired_count and 
                      pending_count == 0 and 
                      service['status'] == 'ACTIVE')
            
            return {
                'success': healthy,
                'error': None,
                'details': {
                    'desired_count': desired_count,
                    'running_count': running_count,
                    'pending_count': pending_count,
                    'status': service['status']
                }
            }
            
        except ClientError as e:
            return {
                'success': False,
                'error': str(e),
                'details': None
            }
    
    def run_smoke_tests(self) -> Dict:
        """Run comprehensive smoke tests"""
        config = self.get_environment_config()
        
        print(f"🚬 Running smoke tests for {self.environment} environment...")
        
        results = {
            'environment': self.environment,
            'timestamp': time.strftime('%Y-%m-%d %H:%M:%S'),
            'tests': {},
            'overall_success': True
        }
        
        # Test 1: ECS Service Health
        print("📦 Testing ECS service health...")
        ecs_test = self.test_ecs_service_health()
        results['tests']['ecs_service'] = ecs_test
        
        if ecs_test['success']:
            print("  ✅ ECS service is healthy")
            if ecs_test['details']:
                print(f"     Running: {ecs_test['details']['running_count']}/{ecs_test['details']['desired_count']}")
        else:
            print(f"  ❌ ECS service health check failed: {ecs_test['error']}")
            results['overall_success'] = False
        
        # Test 2: Endpoint Tests
        print("🌐 Testing application endpoints...")
        
        try:
            alb_dns = self.get_alb_dns_name()
            base_url = f"http://{alb_dns}"
            print(f"  ALB DNS: {alb_dns}")
            
            endpoint_results = []
            for i, endpoint in enumerate(config['test_endpoints']):
                expected_status = config['expected_status_codes'][i]
                timeout = config['timeout']
                
                print(f"    Testing {endpoint} (expected: {expected_status})...")
                result = self.test_endpoint(base_url, endpoint, expected_status, timeout)
                endpoint_results.append(result)
                
                if result['success']:
                    print(f"      ✅ {endpoint} - {result['status_code']} ({result['response_time']:.2f}s)")
                else:
                    print(f"      ❌ {endpoint} - {result['error']}")
                    results['overall_success'] = False
            
            results['tests']['endpoints'] = endpoint_results
            
        except Exception as e:
            print(f"  ❌ Failed to test endpoints: {e}")
            results['tests']['endpoints'] = []
            results['overall_success'] = False
        
        # Test 3: Response Time Validation
        print("⏱️  Validating response times...")
        if 'endpoints' in results['tests'] and results['tests']['endpoints']:
            response_times = [r['response_time'] for r in results['tests']['endpoints'] if r['response_time']]
            
            if response_times:
                avg_response_time = sum(response_times) / len(response_times)
                max_response_time = max(response_times)
                
                # Define acceptable response times based on environment
                acceptable_avg = 2.0 if self.environment == 'production' else 5.0
                acceptable_max = 5.0 if self.environment == 'production' else 10.0
                
                avg_ok = avg_response_time <= acceptable_avg
                max_ok = max_response_time <= acceptable_max
                
                response_time_test = {
                    'success': avg_ok and max_ok,
                    'avg_response_time': avg_response_time,
                    'max_response_time': max_response_time,
                    'acceptable_avg': acceptable_avg,
                    'acceptable_max': acceptable_max
                }
                
                results['tests']['response_times'] = response_time_test
                
                if response_time_test['success']:
                    print(f"  ✅ Response times acceptable")
                    print(f"     Average: {avg_response_time:.2f}s (max: {acceptable_avg}s)")
                    print(f"     Maximum: {max_response_time:.2f}s (max: {acceptable_max}s)")
                else:
                    print(f"  ❌ Response times exceed acceptable limits")
                    print(f"     Average: {avg_response_time:.2f}s (max: {acceptable_avg}s)")
                    print(f"     Maximum: {max_response_time:.2f}s (max: {acceptable_max}s)")
                    results['overall_success'] = False
            else:
                print("  ⚠️  No response time data available")
        
        # Summary
        print(f"\n📊 Smoke Test Summary")
        print(f"   Environment: {self.environment}")
        print(f"   Overall Success: {'✅ PASSED' if results['overall_success'] else '❌ FAILED'}")
        print(f"   Tests Run: {len(results['tests'])}")
        
        return results


def main():
    parser = argparse.ArgumentParser(description='Run Smoke Tests for Multi-Environment Deployments')
    parser.add_argument('--environment', '-e', required=True,
                       choices=['development', 'qa', 'production'],
                       help='Environment to test')
    parser.add_argument('--region', '-r', default='us-east-1',
                       help='AWS region (default: us-east-1)')
    parser.add_argument('--output', '-o', choices=['json', 'text'], default='text',
                       help='Output format (default: text)')
    
    args = parser.parse_args()
    
    try:
        # Initialize smoke tester
        tester = SmokeTester(args.environment, args.region)
        
        # Run smoke tests
        results = tester.run_smoke_tests()
        
        # Output results
        if args.output == 'json':
            print(json.dumps(results, indent=2))
        
        # Exit with appropriate code
        if results['overall_success']:
            print("\n🎉 All smoke tests passed!")
            sys.exit(0)
        else:
            print("\n💥 Some smoke tests failed!")
            sys.exit(1)
            
    except NoCredentialsError:
        print("❌ AWS credentials not configured")
        sys.exit(1)
    except Exception as e:
        print(f"❌ Unexpected error: {e}")
        sys.exit(1)


if __name__ == "__main__":
    main()
