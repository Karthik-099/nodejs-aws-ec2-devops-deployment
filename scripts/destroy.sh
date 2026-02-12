#!/bin/bash

set -e

ENVIRONMENT=${1:-production}

echo "Destroying $ENVIRONMENT environment..."

cd terraform

terraform workspace select $ENVIRONMENT

terraform destroy -var-file=environments/$ENVIRONMENT/terraform.tfvars -auto-approve

echo "Environment $ENVIRONMENT destroyed successfully!"
