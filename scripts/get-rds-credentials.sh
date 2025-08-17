#!/bin/bash

# Script to retrieve RDS credentials from AWS Secrets Manager
# Usage: ./get-rds-credentials.sh [secret-name] [region]

set -e

# Default values
DEFAULT_REGION="us-east-1"
DEFAULT_SECRET_NAME="my-app-production-rds-credentials"

# Get secret name from argument or use default
SECRET_NAME=${1:-$DEFAULT_SECRET_NAME}

# Get region from argument or use default
REGION=${2:-$DEFAULT_REGION}

echo "Retrieving RDS credentials from AWS Secrets Manager..."
echo "Secret Name: $SECRET_NAME"
echo "Region: $REGION"
echo ""

# Check if AWS CLI is installed
if ! command -v aws &> /dev/null; then
    echo "Error: AWS CLI is not installed. Please install it first."
    exit 1
fi

# Check if jq is installed (for JSON parsing)
if ! command -v jq &> /dev/null; then
    echo "Warning: jq is not installed. Installing JSON parsing manually..."
    JQ_AVAILABLE=false
else
    JQ_AVAILABLE=true
fi

# Function to parse JSON without jq
parse_json_manual() {
    local json="$1"
    local key="$2"
    
    # Simple regex-based extraction (basic implementation)
    case $key in
        "username")
            echo "$json" | grep -o '"username"[[:space:]]*:[[:space:]]*"[^"]*"' | cut -d'"' -f4
            ;;
        "password")
            echo "$json" | grep -o '"password"[[:space:]]*:[[:space:]]*"[^"]*"' | cut -d'"' -f4
            ;;
        "host")
            echo "$json" | grep -o '"host"[[:space:]]*:[[:space:]]*"[^"]*"' | cut -d'"' -f4
            ;;
        "port")
            echo "$json" | grep -o '"port"[[:space:]]*:[[:space:]]*"[^"]*"' | cut -d'"' -f4
            ;;
        "dbname")
            echo "$json" | grep -o '"dbname"[[:space:]]*:[[:space:]]*"[^"]*"' | cut -d'"' -f4
            ;;
        "engine")
            echo "$json" | grep -o '"engine"[[:space:]]*:[[:space:]]*"[^"]*"' | cut -d'"' -f4
            ;;
        *)
            echo "Unknown key: $key"
            ;;
    esac
}

# Retrieve the secret
echo "Retrieving secret value..."
SECRET_VALUE=$(aws secretsmanager get-secret-value \
    --secret-id "$SECRET_NAME" \
    --region "$REGION" \
    --query 'SecretString' \
    --output text 2>/dev/null)

if [ $? -ne 0 ]; then
    echo "Error: Failed to retrieve secret '$SECRET_NAME' from region '$REGION'"
    echo "Please check:"
    echo "1. Secret name is correct"
    echo "2. Region is correct"
    echo "3. AWS credentials are configured"
    echo "4. You have permission to access this secret"
    exit 1
fi

echo "Secret retrieved successfully!"
echo ""

# Parse and display the credentials
if [ "$JQ_AVAILABLE" = true ]; then
    echo "Database Credentials:"
    echo "====================="
    echo "Username: $(echo "$SECRET_VALUE" | jq -r '.username')"
    echo "Password: $(echo "$SECRET_VALUE" | jq -r '.password')"
    echo "Host: $(echo "$SECRET_VALUE" | jq -r '.host')"
    echo "Port: $(echo "$SECRET_VALUE" | jq -r '.port')"
    echo "Database: $(echo "$SECRET_VALUE" | jq -r '.dbname')"
    echo "Engine: $(echo "$SECRET_VALUE" | jq -r '.engine')"
else
    echo "Database Credentials:"
    echo "====================="
    echo "Username: $(parse_json_manual "$SECRET_VALUE" "username")"
    echo "Password: $(parse_json_manual "$SECRET_VALUE" "password")"
    echo "Host: $(parse_json_manual "$SECRET_VALUE" "host")"
    echo "Port: $(parse_json_manual "$SECRET_VALUE" "port")"
    echo "Database: $(parse_json_manual "$SECRET_VALUE" "dbname")"
    echo "Engine: $(parse_json_manual "$SECRET_VALUE" "engine")"
fi

echo ""
echo "Connection String Examples:"
echo "=========================="

# Extract values for connection strings
if [ "$JQ_AVAILABLE" = true ]; then
    USERNAME=$(echo "$SECRET_VALUE" | jq -r '.username')
    PASSWORD=$(echo "$SECRET_VALUE" | jq -r '.password')
    HOST=$(echo "$SECRET_VALUE" | jq -r '.host')
    PORT=$(echo "$SECRET_VALUE" | jq -r '.port')
    DBNAME=$(echo "$SECRET_VALUE" | jq -r '.dbname')
    ENGINE=$(echo "$SECRET_VALUE" | jq -r '.engine')
else
    USERNAME=$(parse_json_manual "$SECRET_VALUE" "username")
    PASSWORD=$(parse_json_manual "$SECRET_VALUE" "password")
    HOST=$(parse_json_manual "$SECRET_VALUE" "host")
    PORT=$(parse_json_manual "$SECRET_VALUE" "port")
    DBNAME=$(parse_json_manual "$SECRET_VALUE" "dbname")
    ENGINE=$(parse_json_manual "$SECRET_VALUE" "engine")
fi

# Display connection strings based on engine
case $ENGINE in
    "mysql")
        echo "MySQL: mysql://$USERNAME:$PASSWORD@$HOST:$PORT/$DBNAME"
        echo "MySQL Command Line: mysql -h $HOST -P $PORT -u $USERNAME -p$PASSWORD $DBNAME"
        ;;
    "postgres")
        echo "PostgreSQL: postgresql://$USERNAME:$PASSWORD@$HOST:$PORT/$DBNAME"
        echo "PostgreSQL Command Line: psql -h $HOST -p $PORT -U $USERNAME -d $DBNAME"
        ;;
    "mariadb")
        echo "MariaDB: mariadb://$USERNAME:$PASSWORD@$HOST:$PORT/$DBNAME"
        echo "MariaDB Command Line: mysql -h $HOST -P $PORT -u $USERNAME -p$PASSWORD $DBNAME"
        ;;
    *)
        echo "Unknown engine: $ENGINE"
        echo "Generic: $ENGINE://$USERNAME:$PASSWORD@$HOST:$PORT/$DBNAME"
        ;;
esac

echo ""
echo "Note: Keep these credentials secure and never share them!"
echo "For production use, consider using IAM roles and temporary credentials."
