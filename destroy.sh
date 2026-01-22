#!/bin/bash

# Script untuk destroy VPC dari environment tertentu
# Usage: ./destroy.sh [dev|staging|prod]

set -e

ENVIRONMENT=$1

if [ -z "$ENVIRONMENT" ]; then
    echo "Usage: ./destroy.sh [dev|staging|prod]"
    exit 1
fi

if [[ ! "$ENVIRONMENT" =~ ^(dev|staging|prod)$ ]]; then
    echo "Error: Environment must be dev, staging, or prod"
    exit 1
fi

echo "========================================="
echo "WARNING: Destroying $ENVIRONMENT environment"
echo "========================================="

cd "environments/$ENVIRONMENT"

# Show what will be destroyed
echo ""
echo "Step 1: Planning destruction..."
terraform plan -destroy

# Confirm before destroy
echo ""
echo "========================================="
echo "WARNING: This will permanently delete all resources!"
echo "========================================="
read -p "Are you absolutely sure you want to destroy $ENVIRONMENT? (yes/no): " CONFIRM

if [ "$CONFIRM" == "yes" ]; then
    read -p "Type the environment name '$ENVIRONMENT' to confirm: " CONFIRM_ENV
    
    if [ "$CONFIRM_ENV" == "$ENVIRONMENT" ]; then
        echo ""
        echo "Destroying resources..."
        terraform destroy -auto-approve
        
        echo ""
        echo "========================================="
        echo "Environment destroyed successfully!"
        echo "========================================="
    else
        echo "Environment name mismatch. Destruction cancelled."
    fi
else
    echo "Destruction cancelled."
fi

cd ../..
