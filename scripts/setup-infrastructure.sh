#!/bin/bash

set -e

echo "Setting up AWS infrastructure prerequisites..."

AWS_REGION=${1:-us-east-1}
BUCKET_NAME="terraform-state-nodejs-devops-$(date +%s)"

echo "Creating S3 bucket for Terraform state: $BUCKET_NAME"
aws s3api create-bucket --bucket $BUCKET_NAME --region $AWS_REGION

aws s3api put-bucket-versioning \
    --bucket $BUCKET_NAME \
    --versioning-configuration Status=Enabled

aws s3api put-bucket-encryption \
    --bucket $BUCKET_NAME \
    --server-side-encryption-configuration '{
        "Rules": [{
            "ApplyServerSideEncryptionByDefault": {
                "SSEAlgorithm": "AES256"
            }
        }]
    }'

echo "Creating DynamoDB table for state locking..."
aws dynamodb create-table \
    --table-name terraform-lock \
    --attribute-definitions AttributeName=LockID,AttributeType=S \
    --key-schema AttributeName=LockID,KeyType=HASH \
    --billing-mode PAY_PER_REQUEST \
    --region $AWS_REGION

echo "Creating ECR repositories..."
for env in dev staging production; do
    aws ecr create-repository \
        --repository-name nodejs-devops-$env \
        --region $AWS_REGION || echo "Repository already exists"
done

echo "Generating SSH key pairs..."
for env in dev staging production; do
    if [ ! -f ~/.ssh/${env}-key.pem ]; then
        aws ec2 create-key-pair \
            --key-name ${env}-key \
            --query 'KeyMaterial' \
            --output text \
            --region $AWS_REGION > ~/.ssh/${env}-key.pem
        chmod 400 ~/.ssh/${env}-key.pem
        echo "Created key pair: ${env}-key"
    fi
done

echo "Update terraform/main.tf with bucket name: $BUCKET_NAME"
echo "Infrastructure setup completed!"
