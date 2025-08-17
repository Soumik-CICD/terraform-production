#!/usr/bin/env python3
"""
Script to retrieve RDS credentials from AWS Secrets Manager
Usage: python get-rds-credentials.py [secret-name] [region]
"""

import boto3
import json
import sys
import argparse
from botocore.exceptions import ClientError, NoCredentialsError


def get_secret(secret_name, region_name):
    """
    Retrieve a secret from AWS Secrets Manager
    """
    try:
        # Create a Secrets Manager client
        session = boto3.session.Session()
        client = session.client(
            service_name='secretsmanager',
            region_name=region_name
        )
        
        # Get the secret value
        response = client.get_secret_value(SecretId=secret_name)
        
        # Parse the secret string
        if 'SecretString' in response:
            secret = json.loads(response['SecretString'])
            return secret
        else:
            print("Error: Secret is not a string")
            return None
            
    except ClientError as e:
        error_code = e.response['Error']['Code']
        if error_code == 'DecryptionFailureException':
            print(f"Error: Could not decrypt the secret '{secret_name}'")
        elif error_code == 'InternalServiceErrorException':
            print(f"Error: An error occurred on the server side")
        elif error_code == 'InvalidParameterException':
            print(f"Error: You provided an invalid value for a parameter")
        elif error_code == 'InvalidRequestException':
            print(f"Error: You provided a parameter value that is not valid for the current state of the resource")
        elif error_code == 'ResourceNotFoundException':
            print(f"Error: Secret '{secret_name}' not found")
        else:
            print(f"Error: {e}")
        return None
        
    except NoCredentialsError:
        print("Error: AWS credentials not found. Please configure your AWS credentials.")
        return None
        
    except Exception as e:
        print(f"Unexpected error: {e}")
        return None


def display_credentials(secret):
    """
    Display the retrieved credentials in a formatted way
    """
    if not secret:
        return
        
    print("Database Credentials:")
    print("=====================")
    
    # Display basic credentials
    for key in ['username', 'password', 'host', 'port', 'dbname', 'engine']:
        if key in secret:
            value = secret[key]
            if key == 'password':
                # Mask password for security
                masked_password = '*' * min(len(value), 8)
                print(f"{key.capitalize()}: {masked_password}")
            else:
                print(f"{key.capitalize()}: {value}")
    
    print()


def display_connection_strings(secret):
    """
    Display connection strings for different database engines
    """
    if not secret:
        return
        
    print("Connection String Examples:")
    print("==========================")
    
    username = secret.get('username', '')
    password = secret.get('password', '')
    host = secret.get('host', '')
    port = secret.get('port', '')
    dbname = secret.get('dbname', '')
    engine = secret.get('engine', '').lower()
    
    # Generate connection strings based on engine
    if engine == 'mysql':
        print(f"MySQL: mysql://{username}:{password}@{host}:{port}/{dbname}")
        print(f"MySQL Command Line: mysql -h {host} -P {port} -u {username} -p{password} {dbname}")
    elif engine == 'postgres':
        print(f"PostgreSQL: postgresql://{username}:{password}@{host}:{port}/{dbname}")
        print(f"PostgreSQL Command Line: psql -h {host} -p {port} -U {username} -d {dbname}")
    elif engine == 'mariadb':
        print(f"MariaDB: mariadb://{username}:{password}@{host}:{port}/{dbname}")
        print(f"MariaDB Command Line: mysql -h {host} -P {port} -u {username} -p{password} {dbname}")
    else:
        print(f"Generic: {engine}://{username}:{password}@{host}:{port}/{dbname}")
    
    print()


def main():
    """
    Main function
    """
    parser = argparse.ArgumentParser(
        description='Retrieve RDS credentials from AWS Secrets Manager'
    )
    parser.add_argument(
        'secret_name',
        nargs='?',
        default='my-app-production-rds-credentials',
        help='Name of the secret in Secrets Manager (default: my-app-production-rds-credentials)'
    )
    parser.add_argument(
        '--region',
        '-r',
        default='us-east-1',
        help='AWS region (default: us-east-1)'
    )
    parser.add_argument(
        '--show-password',
        '-p',
        action='store_true',
        help='Show the actual password (use with caution)'
    )
    
    args = parser.parse_args()
    
    print(f"Retrieving RDS credentials from AWS Secrets Manager...")
    print(f"Secret Name: {args.secret_name}")
    print(f"Region: {args.region}")
    print()
    
    # Get the secret
    secret = get_secret(args.secret_name, args.region)
    
    if not secret:
        print("Failed to retrieve secret. Please check your configuration and try again.")
        sys.exit(1)
    
    print("Secret retrieved successfully!")
    print()
    
    # Display credentials
    display_credentials(secret)
    
    # Display connection strings
    display_connection_strings(secret)
    
    # Show full password if requested
    if args.show_password and 'password' in secret:
        print("Full Password (use with caution):")
        print(f"Password: {secret['password']}")
        print()
    
    print("Note: Keep these credentials secure and never share them!")
    print("For production use, consider using IAM roles and temporary credentials.")
    
    # Return the secret for programmatic use
    return secret


if __name__ == "__main__":
    main()
