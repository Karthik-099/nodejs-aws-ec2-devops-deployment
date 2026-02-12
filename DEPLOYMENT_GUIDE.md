# Complete Deployment Guide

## Step-by-Step Instructions to Deploy

### Phase 1: Local Setup (5 minutes)

#### Step 1: Clone and Install
```bash
git clone <your-repo-url>
cd nodejs-aws-ec2-devops-deployment
npm install
```

#### Step 2: Test Locally
```bash
npm run dev
```
Open browser: `http://localhost:3000`

#### Step 3: Run Tests
```bash
npm test
```

#### Step 4: Test with Docker
```bash
docker-compose up -d
```
Access:
- App: `http://localhost:3000`
- Prometheus: `http://localhost:9090`
- Grafana: `http://localhost:3001`

Stop containers:
```bash
docker-compose down
```

---

### Phase 2: AWS Setup (10 minutes)

#### Step 1: Install AWS CLI
```bash
curl "https://awscli.amazonaws.com/awscli-exe-linux-x86_64.zip" -o "awscliv2.zip"
unzip awscliv2.zip
sudo ./aws/install
```

#### Step 2: Configure AWS Credentials
```bash
aws configure
```
Enter:
- AWS Access Key ID
- AWS Secret Access Key
- Default region: `us-east-1`
- Default output format: `json`

#### Step 3: Verify AWS Access
```bash
aws sts get-caller-identity
```

---

### Phase 3: Infrastructure Prerequisites (15 minutes)

#### Step 1: Run Setup Script
```bash
chmod +x scripts/setup-infrastructure.sh
./scripts/setup-infrastructure.sh us-east-1
```

This creates:
- S3 bucket for Terraform state
- DynamoDB table for locking
- ECR repositories (dev, staging, production)
- SSH key pairs

#### Step 2: Note the S3 Bucket Name
The script outputs a bucket name like: `terraform-state-nodejs-devops-1234567890`

#### Step 3: Update Terraform Backend
Edit `terraform/main.tf` line 10:
```hcl
bucket = "terraform-state-nodejs-devops-1234567890"
```

---

### Phase 4: Deploy to AWS (20 minutes)

#### Option A: Using Make (Recommended)

**Deploy to Development:**
```bash
make deploy-dev
```

**Deploy to Staging:**
```bash
make deploy-staging
```

**Deploy to Production:**
```bash
make deploy-prod
```

#### Option B: Using Scripts

```bash
./scripts/deploy.sh dev
./scripts/deploy.sh staging
./scripts/deploy.sh production
```

#### Option C: Manual Terraform

```bash
cd terraform
terraform init
terraform workspace new production
terraform plan -var-file=environments/production/terraform.tfvars
terraform apply -var-file=environments/production/terraform.tfvars
```

---

### Phase 5: Verify Deployment (5 minutes)

#### Step 1: Get Load Balancer URL
```bash
cd terraform
terraform output alb_dns_name
```

#### Step 2: Test Endpoints
```bash
ALB_URL="<your-alb-dns-name>"

curl http://$ALB_URL/
curl http://$ALB_URL/health
curl http://$ALB_URL/metrics
curl http://$ALB_URL/api/data
```

#### Step 3: Access Dashboard
Open browser: `http://<alb-dns-name>`

---

### Phase 6: Setup CI/CD (10 minutes)

#### Step 1: Create GitHub Repository
```bash
git init
git add .
git commit -m "Initial commit"
git branch -M main
git remote add origin <your-github-repo>
git push -u origin main
```

#### Step 2: Create Branches
```bash
git checkout -b dev
git push -u origin dev

git checkout -b staging
git push -u origin staging

git checkout main
```

#### Step 3: Add GitHub Secrets
Go to: Repository → Settings → Secrets and variables → Actions

Add secrets:
- `AWS_ACCESS_KEY_ID`: Your AWS access key
- `AWS_SECRET_ACCESS_KEY`: Your AWS secret key
- `SNYK_TOKEN`: (Optional) Snyk API token

#### Step 4: Enable GitHub Actions
Push to any branch to trigger workflows:
```bash
git checkout dev
echo "test" >> test.txt
git add test.txt
git commit -m "Test CI/CD"
git push
```

---

### Phase 7: Monitoring Setup (5 minutes)

#### Step 1: Access CloudWatch
```bash
aws cloudwatch describe-alarms --region us-east-1
```

#### Step 2: View Logs
```bash
aws logs tail /aws/ec2/production/app --follow
```

#### Step 3: Setup Grafana
1. Access: `http://<alb-dns>:3001`
2. Login: admin/admin
3. Add Prometheus data source: `http://prometheus:9090`
4. Import dashboard ID: 1860

---

## Complete One-Click Deployment

### Prerequisites Checklist
- [ ] AWS account with admin access
- [ ] AWS CLI installed and configured
- [ ] Docker installed
- [ ] Node.js 18+ installed
- [ ] Terraform installed
- [ ] Git installed

### Single Command Deployment

Create `deploy-all.sh`:
```bash
#!/bin/bash
set -e

echo "🚀 Starting complete deployment..."

echo "📦 Installing dependencies..."
npm install

echo "🧪 Running tests..."
npm test

echo "🏗️  Setting up AWS infrastructure..."
./scripts/setup-infrastructure.sh us-east-1

echo "📝 Update terraform/main.tf with the S3 bucket name shown above"
read -p "Press enter after updating the bucket name..."

echo "🌍 Deploying to AWS..."
./scripts/deploy.sh production

echo "✅ Deployment complete!"
echo "🌐 Access your application at the ALB DNS name shown above"
```

Run:
```bash
chmod +x deploy-all.sh
./deploy-all.sh
```

---

## Environment-Specific Deployments

### Development Environment
```bash
make deploy-dev
```
- Instance: t3.micro
- Cost: ~$7/month
- Auto-scaling: 1-2 instances

### Staging Environment
```bash
make deploy-staging
```
- Instance: t3.small
- Cost: ~$15/month
- Auto-scaling: 1-3 instances

### Production Environment
```bash
make deploy-prod
```
- Instance: t3.medium
- Cost: ~$30/month
- Auto-scaling: 2-6 instances

---

## Troubleshooting

### Issue: Terraform state lock
```bash
aws dynamodb delete-item \
  --table-name terraform-lock \
  --key '{"LockID":{"S":"terraform-state-nodejs-devops/terraform.tfstate"}}'
```

### Issue: ECR authentication
```bash
aws ecr get-login-password --region us-east-1 | \
  docker login --username AWS --password-stdin <account-id>.dkr.ecr.us-east-1.amazonaws.com
```

### Issue: SSH to EC2
```bash
ssh -i ~/.ssh/production-key.pem ec2-user@<instance-ip>
```

### Issue: View application logs
```bash
aws logs tail /aws/ec2/production/app --follow --region us-east-1
```

---

## Cleanup/Destroy

### Destroy Specific Environment
```bash
make destroy ENV=dev
make destroy ENV=staging
make destroy ENV=production
```

### Manual Cleanup
```bash
cd terraform
terraform workspace select production
terraform destroy -var-file=environments/production/terraform.tfvars
```

### Delete All Resources
```bash
./scripts/destroy.sh production
./scripts/destroy.sh staging
./scripts/destroy.sh dev

aws s3 rb s3://terraform-state-nodejs-devops-<timestamp> --force
aws dynamodb delete-table --table-name terraform-lock
aws ecr delete-repository --repository-name nodejs-devops-production --force
aws ecr delete-repository --repository-name nodejs-devops-staging --force
aws ecr delete-repository --repository-name nodejs-devops-dev --force
```

---

## Cost Estimation

### Development
- EC2 t3.micro: $7/month
- ALB: $16/month
- Data transfer: $5/month
- **Total: ~$28/month**

### Staging
- EC2 t3.small: $15/month
- ALB: $16/month
- Data transfer: $10/month
- **Total: ~$41/month**

### Production
- EC2 t3.medium (2x): $60/month
- ALB: $16/month
- NAT Gateway (3x): $97/month
- Data transfer: $20/month
- **Total: ~$193/month**

---

## Security Best Practices

1. **Rotate AWS credentials regularly**
2. **Enable MFA on AWS account**
3. **Use AWS Secrets Manager for sensitive data**
4. **Enable CloudTrail for audit logs**
5. **Regular security scans with Snyk/Trivy**
6. **Keep dependencies updated**
7. **Use HTTPS with ACM certificates**
8. **Implement WAF rules**

---

## Next Steps

1. **Add SSL Certificate**: Use AWS ACM
2. **Setup Custom Domain**: Route53
3. **Add Database**: RDS PostgreSQL
4. **Add Caching**: ElastiCache Redis
5. **Add CDN**: CloudFront
6. **Add Backup**: AWS Backup
7. **Add Monitoring**: Datadog/New Relic
8. **Add Secrets**: AWS Secrets Manager

---

## Support

- Documentation: See README.md
- Issues: GitHub Issues
- AWS Support: AWS Console
- Community: Stack Overflow

---

## Quick Reference

### Useful Commands
```bash
make help                    # Show all commands
make install                 # Install dependencies
make test                    # Run tests
make docker-build            # Build Docker image
make docker-run              # Run locally
make setup-infra             # Setup AWS
make deploy-dev              # Deploy to dev
make deploy-staging          # Deploy to staging
make deploy-prod             # Deploy to production
make destroy ENV=<env>       # Destroy environment
make clean                   # Clean artifacts
```

### AWS Commands
```bash
aws ec2 describe-instances
aws elbv2 describe-load-balancers
aws autoscaling describe-auto-scaling-groups
aws cloudwatch describe-alarms
aws logs tail /aws/ec2/production/app --follow
```

### Terraform Commands
```bash
terraform init
terraform plan
terraform apply
terraform destroy
terraform output
terraform workspace list
terraform workspace select <env>
```

---

**Deployment Time**: ~50 minutes total
**Difficulty**: Intermediate
**Cost**: Starting at $28/month

🎉 **Congratulations! Your production-ready DevOps deployment is complete!**
