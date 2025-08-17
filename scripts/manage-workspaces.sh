#!/bin/bash

# Terraform Workspace Management Script
# Usage: ./manage-workspaces.sh [environment] [action]
# Actions: create, select, list, delete
# Environments: production, development, qa, test

set -e

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Default values
DEFAULT_ENV="development"
DEFAULT_ACTION="list"

# Get environment and action from arguments
ENVIRONMENT=${1:-$DEFAULT_ENV}
ACTION=${2:-$DEFAULT_ACTION}

# Validate environment
VALID_ENVIRONMENTS=("production" "development" "qa" "test")
if [[ ! " ${VALID_ENVIRONMENTS[@]} " =~ " ${ENVIRONMENT} " ]]; then
    echo -e "${RED}Error: Invalid environment '${ENVIRONMENT}'${NC}"
    echo "Valid environments: ${VALID_ENVIRONMENTS[*]}"
    exit 1
fi

# Validate action
VALID_ACTIONS=("create" "select" "list" "delete" "show")
if [[ ! " ${VALID_ACTIONS[@]} " =~ " ${ACTION} " ]]; then
    echo -e "${RED}Error: Invalid action '${ACTION}'${NC}"
    echo "Valid actions: ${VALID_ACTIONS[*]}"
    exit 1
fi

# Function to print colored output
print_status() {
    echo -e "${BLUE}[WORKSPACE]${NC} $1"
}

# Function to check prerequisites
check_prerequisites() {
    print_status "Checking prerequisites..."
    
    # Check if Terraform is installed
    if ! command -v terraform &> /dev/null; then
        echo -e "${RED}Error: Terraform is not installed${NC}"
        exit 1
    fi
    
    # Check if we're in a Terraform directory
    if [[ ! -f "main.tf" ]]; then
        echo -e "${RED}Error: Not in a Terraform directory (main.tf not found)${NC}"
        exit 1
    fi
    
    print_status "Prerequisites check passed"
}

# Function to create workspace
create_workspace() {
    local workspace_name="$1"
    
    print_status "Creating workspace '${workspace_name}'..."
    
    # Check if workspace already exists
    if terraform workspace list | grep -q "^\\*\\? ${workspace_name}$"; then
        print_status "Workspace '${workspace_name}' already exists"
        return 0
    fi
    
    # Create new workspace
    if terraform workspace new "${workspace_name}"; then
        print_status "Workspace '${workspace_name}' created successfully"
    else
        echo -e "${RED}Error: Failed to create workspace '${workspace_name}'${NC}"
        exit 1
    fi
}

# Function to select workspace
select_workspace() {
    local workspace_name="$1"
    
    print_status "Selecting workspace '${workspace_name}'..."
    
    # Check if workspace exists
    if ! terraform workspace list | grep -q "^\\*\\? ${workspace_name}$"; then
        echo -e "${YELLOW}Warning: Workspace '${workspace_name}' does not exist${NC}"
        print_status "Creating workspace '${workspace_name}'..."
        create_workspace "${workspace_name}"
    fi
    
    # Select workspace
    if terraform workspace select "${workspace_name}"; then
        print_status "Workspace '${workspace_name}' selected successfully"
    else
        echo -e "${RED}Error: Failed to select workspace '${workspace_name}'${NC}"
        exit 1
    fi
}

# Function to delete workspace
delete_workspace() {
    local workspace_name="$1"
    
    print_status "Deleting workspace '${workspace_name}'..."
    
    # Check if workspace exists
    if ! terraform workspace list | grep -q "^\\*\\? ${workspace_name}$"; then
        print_status "Workspace '${workspace_name}' does not exist"
        return 0
    fi
    
    # Check if it's the current workspace
    if [[ "$(terraform workspace show)" == "${workspace_name}" ]]; then
        echo -e "${YELLOW}Warning: Cannot delete current workspace${NC}"
        print_status "Please select another workspace first"
        return 1
    fi
    
    # Delete workspace
    if terraform workspace delete "${workspace_name}"; then
        print_status "Workspace '${workspace_name}' deleted successfully"
    else
        echo -e "${RED}Error: Failed to delete workspace '${workspace_name}'${NC}"
        exit 1
    fi
}

# Function to list workspaces
list_workspaces() {
    print_status "Listing all workspaces..."
    echo ""
    terraform workspace list
    echo ""
    print_status "Current workspace: $(terraform workspace show)"
}

# Function to show workspace info
show_workspace() {
    local workspace_name="$1"
    
    print_status "Showing information for workspace '${workspace_name}'..."
    
    # Check if workspace exists
    if ! terraform workspace list | grep -q "^\\*\\? ${workspace_name}$"; then
        echo -e "${YELLOW}Warning: Workspace '${workspace_name}' does not exist${NC}"
        return 1
    fi
    
    echo ""
    echo "Workspace: ${workspace_name}"
    echo "Status: $(terraform workspace list | grep "${workspace_name}" | grep -q "^*" && echo "ACTIVE" || echo "INACTIVE")"
    echo ""
    
    # Show workspace outputs if available
    if [[ "$(terraform workspace show)" == "${workspace_name}" ]]; then
        print_status "Workspace outputs:"
        terraform output 2>/dev/null || echo "No outputs available"
    else
        print_status "Switch to workspace to see outputs"
    fi
}

# Main execution
main() {
    echo -e "${BLUE}================================${NC}"
    echo -e "${BLUE}  Terraform Workspace Manager${NC}"
    echo -e "${BLUE}================================${NC}"
    echo -e "Environment: ${ENVIRONMENT}"
    echo -e "Action: ${ACTION}"
    echo ""
    
    # Check prerequisites
    check_prerequisites
    
    # Execute based on action
    case $ACTION in
        "create")
            create_workspace "${ENVIRONMENT}"
            ;;
        "select")
            select_workspace "${ENVIRONMENT}"
            ;;
        "delete")
            delete_workspace "${ENVIRONMENT}"
            ;;
        "list")
            list_workspaces
            ;;
        "show")
            show_workspace "${ENVIRONMENT}"
            ;;
    esac
    
    echo ""
    print_status "Workspace management completed successfully"
}

# Run main function
main "$@"
