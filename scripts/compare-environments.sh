#!/bin/bash

# Environment Configuration Comparison Script
# Usage: ./compare-environments.sh [environment1] [environment2]
# Compares two environment configurations and highlights differences

set -e

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
PURPLE='\033[0;35m'
CYAN='\033[0;36m'
NC='\033[0m' # No Color

# Default environments to compare
DEFAULT_ENV1="development"
DEFAULT_ENV2="production"

# Get environments from arguments
ENV1=${1:-$DEFAULT_ENV1}
ENV2=${2:-$DEFAULT_ENV2}

# Validate environments
VALID_ENVIRONMENTS=("production" "development" "qa" "test")
if [[ ! " ${VALID_ENVIRONMENTS[@]} " =~ " ${ENV1} " ]] || [[ ! " ${VALID_ENVIRONMENTS[@]} " =~ " ${ENV2} " ]]; then
    echo -e "${RED}Error: Invalid environment specified${NC}"
    echo "Valid environments: ${VALID_ENVIRONMENTS[*]}"
    exit 1
fi

# Environment file paths
ENV1_FILE="environments/${ENV1}.tfvars"
ENV2_FILE="environments/${ENV2}.tfvars"

# Check if environment files exist
if [[ ! -f "$ENV1_FILE" ]]; then
    echo -e "${RED}Error: Environment file '${ENV1_FILE}' not found${NC}"
    exit 1
fi

if [[ ! -f "$ENV2_FILE" ]]; then
    echo -e "${RED}Error: Environment file '${ENV2_FILE}' not found${NC}"
    exit 1
fi

# Function to print colored output
print_header() {
    echo -e "${CYAN}================================${NC}"
    echo -e "${CYAN}  Environment Comparison${NC}"
    echo -e "${CYAN}================================${NC}"
    echo -e "Comparing: ${GREEN}${ENV1}${NC} vs ${GREEN}${ENV2}${NC}"
    echo ""
}

# Function to extract and parse tfvars file
parse_tfvars() {
    local file="$1"
    local env_name="$2"
    
    # Create temporary file for parsed values
    local temp_file=$(mktemp)
    
    # Parse the tfvars file and extract key-value pairs
    grep -E '^[[:space:]]*[a-zA-Z_][a-zA-Z0-9_]*[[:space:]]*=' "$file" | \
    sed 's/^[[:space:]]*//' | \
    sed 's/[[:space:]]*=[[:space:]]*/=/' | \
    sed 's/[[:space:]]*$//' > "$temp_file"
    
    echo "$temp_file"
}

# Function to compare values
compare_values() {
    local key="$1"
    local val1="$2"
    local val2="$3"
    
    if [[ "$val1" == "$val2" ]]; then
        echo -e "  ${GREEN}✓${NC} ${key}: ${val1}"
    else
        echo -e "  ${RED}✗${NC} ${key}: ${YELLOW}${val1}${NC} → ${YELLOW}${val2}${NC}"
    fi
}

# Function to compare environment configurations
compare_environments() {
    local temp1="$1"
    local temp2="$2"
    
    print_header
    
    echo -e "${BLUE}Configuration Differences:${NC}"
    echo ""
    
    # Get all unique keys from both files
    local all_keys=$(cat "$temp1" "$temp2" | cut -d'=' -f1 | sort -u)
    
    local differences_found=false
    
    for key in $all_keys; do
        local val1=$(grep "^${key}=" "$temp1" | cut -d'=' -f2- | sed 's/^"//;s/"$//' 2>/dev/null || echo "NOT_SET")
        local val2=$(grep "^${key}=" "$temp2" | cut -d'=' -f2- | sed 's/^"//;s/"$//' 2>/dev/null || echo "NOT_SET")
        
        if [[ "$val1" != "$val2" ]]; then
            differences_found=true
            compare_values "$key" "$val1" "$val2"
        fi
    done
    
    if [[ "$differences_found" == false ]]; then
        echo -e "${GREEN}No differences found between environments${NC}"
    fi
    
    echo ""
    
    # Clean up temporary files
    rm -f "$temp1" "$temp2"
}

# Function to show environment summary
show_environment_summary() {
    echo -e "${BLUE}Environment Summary:${NC}"
    echo ""
    
    # Show key metrics for each environment
    for env in "$ENV1" "$ENV2"; do
        local env_file="environments/${env}.tfvars"
        local env_color=$([ "$env" == "production" ] && echo "$RED" || echo "$GREEN")
        
        echo -e "${env_color}${env^^} Environment:${NC}"
        
        # Extract key metrics
        local rds_class=$(grep 'rds_instance_class' "$env_file" | cut -d'=' -f2 | tr -d ' "')
        local rds_storage=$(grep 'rds_allocated_storage' "$env_file" | cut -d'=' -f2 | tr -d ' "')
        local app_count=$(grep 'app_count' "$env_file" | cut -d'=' -f2 | tr -d ' "')
        local min_capacity=$(grep 'min_capacity' "$env_file" | cut -d'=' -f2 | tr -d ' "')
        local max_capacity=$(grep 'max_capacity' "$env_file" | cut -d'=' -f2 | tr -d ' "')
        local multi_az=$(grep 'multi_az' "$env_file" | cut -d'=' -f2 | tr -d ' "')
        local enable_waf=$(grep 'enable_waf' "$env_file" | cut -d'=' -f2 | tr -d ' "')
        
        echo -e "  RDS: ${rds_class} (${rds_storage}GB)"
        echo -e "  App Instances: ${app_count}"
        echo -e "  Auto-scaling: ${min_capacity}-${max_capacity}"
        echo -e "  Multi-AZ: ${multi_az}"
        echo -e "  WAF: ${enable_waf}"
        echo ""
    done
}

# Function to show cost implications
show_cost_implications() {
    echo -e "${BLUE}Cost Implications:${NC}"
    echo ""
    
    # Extract cost-related configurations
    local env1_file="environments/${ENV1}.tfvars"
    local env2_file="environments/${ENV2}.tfvars"
    
    # RDS costs
    local rds1_class=$(grep 'rds_instance_class' "$env1_file" | cut -d'=' -f2 | tr -d ' "')
    local rds2_class=$(grep 'rds_instance_class' "$env2_file" | cut -d'=' -f2 | tr -d ' "')
    local rds1_storage=$(grep 'rds_allocated_storage' "$env1_file" | cut -d'=' -f2 | tr -d ' "')
    local rds2_storage=$(grep 'rds_allocated_storage' "$env2_file" | cut -d'=' -f2 | tr -d ' "')
    
    # ECS costs
    local app1_count=$(grep 'app_count' "$env1_file" | cut -d'=' -f2 | tr -d ' "')
    local app2_count=$(grep 'app_count' "$env2_file" | cut -d'=' -f2 | tr -d ' "')
    local task1_cpu=$(grep 'task_cpu' "$env1_file" | cut -d'=' -f2 | tr -d ' "')
    local task2_cpu=$(grep 'task_cpu' "$env2_file" | cut -d'=' -f2 | tr -d ' "')
    
    echo -e "  ${YELLOW}RDS Instance:${NC}"
    echo -e "    ${ENV1}: ${rds1_class} (${rds1_storage}GB)"
    echo -e "    ${ENV2}: ${rds2_class} (${rds2_storage}GB)"
    echo ""
    
    echo -e "  ${YELLOW}ECS Resources:${NC}"
    echo -e "    ${ENV1}: ${app1_count} tasks × ${task1_cpu} CPU"
    echo -e "    ${ENV2}: ${app2_count} tasks × ${task2_cpu} CPU"
    echo ""
    
    echo -e "  ${PURPLE}Note:${NC} Actual costs depend on usage patterns and AWS pricing"
}

# Main execution
main() {
    # Parse environment files
    local temp1=$(parse_tfvars "$ENV1_FILE" "$ENV1")
    local temp2=$(parse_tfvars "$ENV2_FILE" "$ENV2")
    
    # Compare configurations
    compare_environments "$temp1" "$temp2"
    
    # Show environment summary
    show_environment_summary
    
    # Show cost implications
    show_cost_implications
    
    echo ""
    echo -e "${CYAN}Comparison completed successfully${NC}"
}

# Run main function
main "$@"
