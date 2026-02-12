#!/bin/bash

set -e

ENVIRONMENT=${1:-production}
REGION=${2:-us-east-1}

echo "Deploying to $ENVIRONMENT environment in $REGION region"

cd terraform

terraform init

terraform workspace select $ENVIRONMENT || terraform workspace new $ENVIRONMENT

terraform plan -var-file=environments/$ENVIRONMENT/terraform.tfvars

read -p "Do you want to apply these changes? (yes/no): " CONFIRM

if [ "$CONFIRM" = "yes" ]; then
    terraform apply -var-file=environments/$ENVIRONMENT/terraform.tfvars -auto-approve
    echo "Deployment completed successfully!"
else
    echo "Deployment cancelled"
    exit 1
fi
