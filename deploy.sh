#!/bin/bash

# Terraform Deployment Script
# Usage: ./deploy.sh <environment> <action>
# Example: ./deploy.sh dev plan
#          ./deploy.sh prod apply
#          ./deploy.sh pre destroy

set -e  # Exit on any error

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Function to export MinIO credentials from .minio-credentials file
export_minio_credentials() {
    local minio_creds_file=".minio-credentials"
    
    if [ -f "$minio_creds_file" ]; then
        # Source the file to load credentials
        source "$minio_creds_file"
        
        if [ -n "$MINIO_ACCESS_KEY" ] && [ -n "$MINIO_SECRET_KEY" ]; then
            export AWS_ACCESS_KEY_ID="$MINIO_ACCESS_KEY"
            export AWS_SECRET_ACCESS_KEY="$MINIO_SECRET_KEY"
            print_status "MinIO credentials loaded from $minio_creds_file"
        else
            print_error "MinIO credentials not found in $minio_creds_file"
            exit 1
        fi
    else
        print_error "MinIO credentials file not found: $minio_creds_file"
        exit 1
    fi
}

# Function to print colored output
print_status() {
    echo -e "${BLUE}[INFO]${NC} $1"
}

print_success() {
    echo -e "${GREEN}[SUCCESS]${NC} $1"
}

print_warning() {
    echo -e "${YELLOW}[WARNING]${NC} $1"
}

print_error() {
    echo -e "${RED}[ERROR]${NC} $1"
}

# Check if required parameters are provided
if [ $# -lt 2 ]; then
    print_error "Usage: $0 <environment> <action>"
    echo "Environments: dev, prod, pre"
    echo "Actions: init, plan, apply, destroy, show, output"
    echo ""
    echo "Examples:"
    echo "  $0 dev plan"
    echo "  $0 prod apply"
    echo "  $0 pre destroy"
    exit 1
fi

ENVIRONMENT=$1
ACTION=$2

# Validate environment
case $ENVIRONMENT in
    dev|prod|pre)
        print_status "Environment: $ENVIRONMENT"
        ;;
    *)
        print_error "Invalid environment: $ENVIRONMENT"
        print_error "Valid environments: dev, prod, pre"
        exit 1
        ;;
esac

# Set file paths
TFVARS_FILE="${ENVIRONMENT}.tfvars"
CREDENTIALS_FILE="${ENVIRONMENT}-credentials.tfvars"

# Check if required files exist
if [ ! -f "$TFVARS_FILE" ]; then
    print_error "Configuration file not found: $TFVARS_FILE"
    exit 1
fi

if [ ! -f "$CREDENTIALS_FILE" ]; then
    print_error "Credentials file not found: $CREDENTIALS_FILE"
    exit 1
fi

print_status "Using configuration: $TFVARS_FILE"
print_status "Using credentials: $CREDENTIALS_FILE"

# Export MinIO credentials for backend
export_minio_credentials

# Function to select workspace
select_workspace() {
    print_status "Selecting workspace: $ENVIRONMENT"
    
    # Check if workspace exists, create if it doesn't
    if ! terraform workspace list | grep -q "$ENVIRONMENT"; then
        print_warning "Workspace '$ENVIRONMENT' doesn't exist. Creating it..."
        terraform workspace new "$ENVIRONMENT"
    else
        terraform workspace select "$ENVIRONMENT"
    fi
    
    print_success "Active workspace: $(terraform workspace show)"
}

# Main execution based on action
case $ACTION in
    init)
        print_status "Initializing Terraform..."
        terraform init
        select_workspace
        print_success "Initialization complete!"
        ;;
    
    plan)
        select_workspace
        print_status "Planning deployment for $ENVIRONMENT environment..."
        terraform plan -var-file="$TFVARS_FILE" -var-file="$CREDENTIALS_FILE"
        ;;
    
    apply)
        select_workspace
        print_status "Applying deployment for $ENVIRONMENT environment..."
        print_warning "This will make changes to your infrastructure!"
        
        # Ask for confirmation unless --auto-approve is passed
        if [[ "$*" != *"--auto-approve"* ]]; then
            read -p "Do you want to continue? (yes/no): " confirm
            if [[ $confirm != "yes" ]]; then
                print_error "Deployment cancelled."
                exit 1
            fi
        fi
        
        terraform apply -var-file="$TFVARS_FILE" -var-file="$CREDENTIALS_FILE" ${@:3}
        print_success "Deployment complete!"
        ;;
    
    destroy)
        select_workspace
        print_warning "This will DESTROY resources in $ENVIRONMENT environment!"
        print_error "This action cannot be undone!"
        
        read -p "Are you absolutely sure? Type 'yes' to confirm: " confirm
        if [[ $confirm != "yes" ]]; then
            print_error "Destroy cancelled."
            exit 1
        fi
        
        terraform destroy -var-file="$TFVARS_FILE" -var-file="$CREDENTIALS_FILE"
        print_success "Resources destroyed!"
        ;;
    
    show)
        select_workspace
        print_status "Showing current state for $ENVIRONMENT..."
        terraform show
        ;;
    
    output)
        select_workspace
        print_status "Showing outputs for $ENVIRONMENT..."
        terraform output
        ;;
    
    *)
        print_error "Invalid action: $ACTION"
        print_error "Valid actions: init, plan, apply, destroy, show, output"
        exit 1
        ;;
esac
