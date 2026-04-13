# AWS App Runner Deployment

This directory contains AWS App Runner configuration for deploying the haikus project.

## Prerequisites

- AWS CLI v2 installed and configured
- An AWS account with App Runner permissions
- An ECR repository (or use source-based deployment)
- RDS PostgreSQL instance for the database
- ElastiCache Redis instance for caching

## Architecture

- **Frontend**: App Runner service serving the built Vite/React app via a static file server
- **Backend**: App Runner service running Django with gunicorn
- **Database**: Amazon RDS PostgreSQL 17
- **Cache**: Amazon ElastiCache Redis 7.4

## Setup Steps

### 1. Store secrets in SSM Parameter Store

```bash
aws ssm put-parameter \
  --name "/haikus/django-secret-key" \
  --type SecureString \
  --value "your-secret-key-here"

aws ssm put-parameter \
  --name "/haikus/database-url" \
  --type SecureString \
  --value "postgresql://user:pass@your-rds-host:5432/haikus"

aws ssm put-parameter \
  --name "/haikus/redis-url" \
  --type SecureString \
  --value "redis://your-elasticache-host:6379/0"

aws ssm put-parameter \
  --name "/haikus/sentry-dsn" \
  --type SecureString \
  --value "your-sentry-dsn"
```

### 2. Create an App Runner access role

App Runner needs an IAM role to pull secrets from SSM. Create a role with the `AWSAppRunnerServicePolicyForECRAccess` managed policy and a custom inline policy granting `ssm:GetParameters` on the `/haikus/*` path.

### 3. Deploy the backend

**Option A: Source-based (connect a GitHub repo)**

```bash
aws apprunner create-service \
  --service-name haikus-backend \
  --source-configuration '{
    "CodeRepository": {
      "RepositoryUrl": "https://github.com/YOUR_ORG/haikus",
      "SourceCodeVersion": {"Type": "BRANCH", "Value": "main"},
      "CodeConfiguration": {
        "ConfigurationSource": "REPOSITORY",
        "CodeConfigurationValues": {
          "Runtime": "PYTHON_313",
          "BuildCommand": "pip install uv && uv sync --no-dev --no-install-project",
          "StartCommand": ".venv/bin/gunicorn config.wsgi:application --bind 0.0.0.0:8000 --workers 3",
          "Port": "8000"
        }
      },
      "SourceDirectory": "/backend"
    },
    "AutoDeploymentsEnabled": true
  }'
```

**Option B: Image-based (push to ECR)**

```bash
# Build and push the image
aws ecr get-login-password | docker login --username AWS --password-stdin ACCOUNT_ID.dkr.ecr.REGION.amazonaws.com
docker build -t haikus-backend ./backend
docker tag haikus-backend:latest ACCOUNT_ID.dkr.ecr.REGION.amazonaws.com/haikus-backend:latest
docker push ACCOUNT_ID.dkr.ecr.REGION.amazonaws.com/haikus-backend:latest

# Create the service
aws apprunner create-service \
  --service-name haikus-backend \
  --source-configuration '{
    "ImageRepository": {
      "ImageIdentifier": "ACCOUNT_ID.dkr.ecr.REGION.amazonaws.com/haikus-backend:latest",
      "ImageRepositoryType": "ECR",
      "ImageConfiguration": {"Port": "8000"}
    },
    "AutoDeploymentsEnabled": true,
    "AuthenticationConfiguration": {
      "AccessRoleArn": "arn:aws:iam::ACCOUNT_ID:role/AppRunnerECRAccessRole"
    }
  }'
```

### 4. Deploy the frontend

```bash
aws apprunner create-service \
  --service-name haikus-frontend \
  --source-configuration '{
    "CodeRepository": {
      "RepositoryUrl": "https://github.com/YOUR_ORG/haikus",
      "SourceCodeVersion": {"Type": "BRANCH", "Value": "main"},
      "CodeConfiguration": {
        "ConfigurationSource": "REPOSITORY",
        "CodeConfigurationValues": {
          "Runtime": "NODEJS_22",
          "BuildCommand": "npm ci && npm run build",
          "StartCommand": "npx serve dist -l 8080",
          "Port": "8080",
          "RuntimeEnvironmentVariables": {
            "VITE_API_URL": "https://YOUR_BACKEND_SERVICE_URL"
          }
        }
      },
      "SourceDirectory": "/frontend"
    },
    "AutoDeploymentsEnabled": true
  }'
```

### 5. Configure networking

For the backend to reach RDS and ElastiCache, associate the App Runner service with a VPC connector:

```bash
aws apprunner create-vpc-connector \
  --vpc-connector-name haikus-vpc-connector \
  --subnets subnet-xxx subnet-yyy \
  --security-groups sg-xxx

aws apprunner update-service \
  --service-arn SERVICE_ARN \
  --network-configuration '{
    "EgressConfiguration": {
      "EgressType": "VPC",
      "VpcConnectorArn": "arn:aws:apprunner:REGION:ACCOUNT_ID:vpcconnector/haikus-vpc-connector/1/..."
    }
  }'
```

### 6. Custom domain (optional)

```bash
aws apprunner associate-custom-domain \
  --service-arn SERVICE_ARN \
  --domain-name app.yourdomain.com
```

Follow the CNAME validation instructions returned by the command.

## Cost Estimate

App Runner charges per vCPU-hour and GB-hour of memory while active. For a low-traffic app:
- ~$5/month per service at minimum provisioning (0.25 vCPU, 0.5 GB)
- Pauses automatically when idle (pay only for provisioned instances)
- RDS and ElastiCache billed separately

## Updating the App Runner config

Edit `apprunner-backend.yaml` or `apprunner-frontend.yaml`, then replace `REGION` and `ACCOUNT_ID` with your actual values before deploying.
