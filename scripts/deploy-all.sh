#!/bin/bash

set -e

RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m'

echo -e "${GREEN}╔════════════════════════════════════════════════════════════╗${NC}"
echo -e "${GREEN}║   Node.js AWS EC2 DevOps - One-Click Deployment           ║${NC}"
echo -e "${GREEN}╚════════════════════════════════════════════════════════════╝${NC}"
echo ""

ENVIRONMENT=${1:-production}

echo -e "${YELLOW}📋 Deployment Configuration:${NC}"
echo "   Environment: $ENVIRONMENT"
echo "   Region: us-east-1"
echo ""

read -p "Continue with deployment? (yes/no): " CONFIRM
if [ "$CONFIRM" != "yes" ]; then
    echo "Deployment cancelled"
    exit 1
fi

echo -e "\n${GREEN}Step 1/7: Installing dependencies...${NC}"
npm install

echo -e "\n${GREEN}Step 2/7: Running tests...${NC}"
npm test

echo -e "\n${GREEN}Step 3/7: Running security audit...${NC}"
npm audit --audit-level=moderate || true

echo -e "\n${GREEN}Step 4/7: Building Docker image...${NC}"
docker build -t nodejs-devops-app:latest .

echo -e "\n${GREEN}Step 5/7: Setting up AWS infrastructure...${NC}"
if [ ! -f ~/.aws/credentials ]; then
    echo -e "${RED}AWS credentials not found. Please run 'aws configure' first.${NC}"
    exit 1
fi

./scripts/setup-infrastructure.sh us-east-1

echo -e "\n${YELLOW}⚠️  IMPORTANT: Update terraform/main.tf with the S3 bucket name shown above${NC}"
read -p "Press enter after updating the bucket name..."

echo -e "\n${GREEN}Step 6/7: Deploying infrastructure with Terraform...${NC}"
cd terraform
terraform init
terraform workspace select $ENVIRONMENT || terraform workspace new $ENVIRONMENT
terraform plan -var-file=environments/$ENVIRONMENT/terraform.tfvars
terraform apply -var-file=environments/$ENVIRONMENT/terraform.tfvars -auto-approve
cd ..

echo -e "\n${GREEN}Step 7/7: Getting deployment information...${NC}"
cd terraform
ALB_DNS=$(terraform output -raw alb_dns_name)
cd ..

echo -e "\n${GREEN}╔════════════════════════════════════════════════════════════╗${NC}"
echo -e "${GREEN}║              Deployment Completed Successfully!            ║${NC}"
echo -e "${GREEN}╚════════════════════════════════════════════════════════════╝${NC}"
echo ""
echo -e "${YELLOW}🌐 Application URL:${NC} http://$ALB_DNS"
echo -e "${YELLOW}📊 Dashboard:${NC} http://$ALB_DNS"
echo -e "${YELLOW}❤️  Health Check:${NC} http://$ALB_DNS/health"
echo -e "${YELLOW}📈 Metrics:${NC} http://$ALB_DNS/metrics"
echo ""
echo -e "${GREEN}Next Steps:${NC}"
echo "1. Access your application at the URL above"
echo "2. Setup GitHub Actions for CI/CD"
echo "3. Configure custom domain with Route53"
echo "4. Add SSL certificate with ACM"
echo ""
echo -e "${YELLOW}To destroy this deployment:${NC}"
echo "   make destroy ENV=$ENVIRONMENT"
echo ""
