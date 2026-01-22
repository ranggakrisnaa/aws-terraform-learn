#!/bin/bash

# Script untuk deploy VPC ke environment tertentu
# Usage: ./deploy.sh [dev|staging|prod]

set -e

ENVIRONMENT=$1

if [ -z "$ENVIRONMENT" ]; then
    echo "Usage: ./deploy.sh [dev|staging|prod]"
    exit 1
fi

if [[ ! "$ENVIRONMENT" =~ ^(dev|staging|prod)$ ]]; then
    echo "Error: Environment must be dev, staging, or prod"
    exit 1
fi

echo "========================================="
echo "Deploying to $ENVIRONMENT environment"
echo "========================================="

cd "environments/$ENVIRONMENT"

# Check if terraform.tfvars exists
if [ ! -f "terraform.tfvars" ]; then
    echo "Warning: terraform.tfvars not found!"
    echo "Please copy terraform.tfvars.example to terraform.tfvars and customize it."
    exit 1
fi

# Initialize Terraform
echo ""
echo "Step 1: Initializing Terraform..."
terraform init

# Validate configuration
echo ""
echo "Step 2: Validating configuration..."
terraform validate

# Format check
echo ""
echo "Step 3: Checking format..."
terraform fmt -check -recursive || true

# Plan
echo ""
echo "Step 4: Creating execution plan..."
terraform plan -out=tfplan

# Confirm before apply
echo ""
read -p "Do you want to apply these changes? (yes/no): " CONFIRM

if [ "$CONFIRM" == "yes" ]; then
    echo ""
    echo "Step 5: Applying changes..."
    terraform apply tfplan
    
    echo ""
    echo "========================================="
    echo "Deployment completed successfully!"
    echo "========================================="
    
    # Show outputs
    echo ""
    echo "Outputs:"
    terraform output
else
    echo "Deployment cancelled."
    rm -f tfplan
fi

cd ../..
