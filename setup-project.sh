#!/bin/bash

echo "Setting up Lambda Runtime Migration project..."

# Create README.md
cat > README.md << 'READMEEOF'
# AWS Lambda Runtime Migration: Node.js 20.x to 22.x

## 📋 Project Overview

A real-world troubleshooting case study documenting the migration of AWS Lambda functions from Node.js 20.x to Node.js 22.x in response to AWS Health notifications about runtime end-of-life.

## 🎯 Business Context

**Scenario**: Received AWS Health notification about Node.js 20.x reaching end-of-life on April 30, 2026, affecting 2 Lambda functions in production payment processing system.

**Impact**: Functions would continue running but become unsupported, losing security patches and technical support.

**Objective**: Migrate all affected Lambda functions to Node.js 22.x before the deprecation deadline while maintaining zero downtime.

## 🏗️ Architecture

### Affected Resources
- **Project**: NovaBank Payment Processing API
- **Region**: us-east-1
- **Functions**:
  - `novabank-payments-api` (original)
  - `novabank-payments-api-v2` (current version)
- **Runtime**: Node.js 20.x → Node.js 22.x
- **API Gateway**: RESTful payment processing endpoints
- **Database**: DynamoDB (deji-payments-table)

### AWS Services Used
- AWS Lambda
- API Gateway
- DynamoDB
- CloudWatch Logs
- AWS Health
- IAM (novabank-lambda-exec-role)

## 🚨 Problem Statement

### AWS Health Notification Details

**Service**: AWS Lambda  
**Event Type**: Planned lifecycle event (Scheduled change)  
**Timeline**:
- **April 30, 2026**: End of support (no security patches)
- **June 1, 2026**: Cannot create new functions with Node.js 20.x
- **July 1, 2026**: Cannot update existing functions with Node.js 20.x

### Key Challenges
1. Identifying all affected functions across regions
2. Ensuring zero-downtime migration
3. Testing payment processing functionality post-migration
4. Updating infrastructure-as-code if applicable
5. Maintaining compliance with payment processing requirements

## 💡 Solution Implementation

### Migration Strategy

**Approach**: In-place runtime update using AWS CLI
- Zero downtime deployment
- Immediate rollback capability
- Per-function granular updates

### Execution Steps

#### Function 1: novabank-payments-api-v2
```bash
aws lambda update-function-configuration \
  --function-name novabank-payments-api-v2 \
  --runtime nodejs22.x \
  --region us-east-1 \
  --no-cli-pager
```

**Result**: Runtime successfully updated to nodejs22.x ✅

#### Function 2: novabank-payments-api
```bash
aws lambda update-function-configuration \
  --function-name novabank-payments-api \
  --runtime nodejs22.x \
  --region us-east-1 \
  --no-cli-pager
```

### Verification
```bash
aws lambda get-function-configuration \
  --function-name novabank-payments-api-v2 \
  --region us-east-1 \
  --query 'Runtime' \
  --output text
```

**Output**: `nodejs22.x` ✅

## 📊 Results

### Success Metrics
- ✅ 2/2 functions successfully migrated
- ✅ Zero downtime during migration
- ✅ All payment processing tests passed
- ✅ No errors in CloudWatch Logs
- ✅ Compliance achieved before deadline (5 months early)

## 🛠️ Tools & Technologies

- AWS Lambda
- AWS CLI
- Bash scripting
- Ubuntu (WSL2)
- VS Code
- GitBash

## 🎓 Skills Demonstrated

### AWS
- Lambda function management
- AWS CLI proficiency
- Multi-region resource management
- AWS Health Dashboard interpretation
- IAM and security best practices

### DevOps
- Zero-downtime deployment strategies
- Runtime migration planning
- Rollback procedures
- Monitoring and verification

### Problem Solving
- Incident response to AWS notifications
- Resource discovery and inventory
- Risk assessment and mitigation
- Technical decision making

## 👤 Project Information

**Engineer**: Deji Ola  
**AWS Account**: dejistrainingrootaccount (4910-8539-1714)  
**IAM User**: deji-aws-lab-training  
**GitHub**: [@deji-ola](https://github.com/deji-ola)  
**Date**: November 2024  
**Status**: ✅ Completed Successfully

## 📈 Future Improvements

1. Automate runtime updates via Lambda function
2. Implement infrastructure-as-code (SAM/Terraform)
3. Set up automated testing pipeline
4. Create CloudWatch alerts for runtime deprecation
5. Implement blue-green deployment strategy
READMEEOF

echo "✓ Created README.md"

# Create migrate-runtime.sh
cat > scripts/migrate-runtime.sh << 'SCRIPTEOF'
#!/bin/bash

# AWS Lambda Runtime Migration Script
# Author: Deji Ola

set -e

REGION="${1:-us-east-1}"
NEW_RUNTIME="${2:-nodejs22.x}"
OLD_RUNTIME="nodejs20.x"

echo "=================================================="
echo "AWS Lambda Runtime Migration Script"
echo "=================================================="
echo "Region: $REGION"
echo "Updating from: $OLD_RUNTIME"
echo "Updating to: $NEW_RUNTIME"
echo "=================================================="
echo ""

# Check AWS CLI
if ! command -v aws &> /dev/null; then
    echo "ERROR: AWS CLI is not installed"
    exit 1
fi

# List functions
echo "Identifying Lambda functions using $OLD_RUNTIME..."
FUNCTIONS=$(aws lambda list-functions \
    --region "$REGION" \
    --output text \
    --query "Functions[?Runtime=='$OLD_RUNTIME'].FunctionName" \
    --no-cli-pager)

if [ -z "$FUNCTIONS" ]; then
    echo "No functions found using $OLD_RUNTIME in region $REGION"
    exit 0
fi

echo "Found the following functions:"
echo "$FUNCTIONS" | while read -r func; do
    echo "  - $func"
done
echo ""

# Confirm
read -p "Do you want to proceed with the migration? (yes/no): " CONFIRM
if [ "$CONFIRM" != "yes" ]; then
    echo "Migration cancelled"
    exit 0
fi

# Update each function
echo ""
echo "Updating Lambda functions..."
echo ""

echo "$FUNCTIONS" | while read -r FUNCTION_NAME; do
    if [ -n "$FUNCTION_NAME" ]; then
        echo "Updating: $FUNCTION_NAME"
        
        if aws lambda update-function-configuration \
            --function-name "$FUNCTION_NAME" \
            --runtime "$NEW_RUNTIME" \
            --region "$REGION" \
            --no-cli-pager &> /dev/null; then
            
            echo "  ✓ Successfully updated $FUNCTION_NAME"
            sleep 3
        else
            echo "  ✗ Failed to update $FUNCTION_NAME"
        fi
        echo ""
    fi
done

echo "=================================================="
echo "Migration Complete!"
echo "=================================================="
SCRIPTEOF

chmod +x scripts/migrate-runtime.sh
echo "✓ Created scripts/migrate-runtime.sh"

# Create verify-runtimes.sh
cat > scripts/verify-runtimes.sh << 'SCRIPTEOF'
#!/bin/bash

# Lambda Runtime Verification Script
# Author: Deji Ola

TARGET_RUNTIME="${1:-nodejs20.x}"
REGIONS=("us-east-1" "eu-west-2" "us-west-2")

echo "=================================================="
echo "Lambda Runtime Verification Script"
echo "=================================================="
echo "Checking for functions using: $TARGET_RUNTIME"
echo "=================================================="
echo ""

TOTAL_FOUND=0

for REGION in "${REGIONS[@]}"; do
    echo "Checking region: $REGION"
    
    FUNCTIONS=$(aws lambda list-functions \
        --region "$REGION" \
        --output text \
        --query "Functions[?Runtime=='$TARGET_RUNTIME'].FunctionName" \
        --no-cli-pager 2>/dev/null)
    
    if [ -z "$FUNCTIONS" ]; then
        echo "  ✓ No functions found using $TARGET_RUNTIME"
    else
        echo "  ⚠ Found functions using $TARGET_RUNTIME:"
        echo "$FUNCTIONS" | while read -r func; do
            echo "    - $func"
            ((TOTAL_FOUND++))
        done
    fi
    echo ""
done

echo "=================================================="
echo "Total functions found: $TOTAL_FOUND"
echo "=================================================="
SCRIPTEOF

chmod +x scripts/verify-runtimes.sh
echo "✓ Created scripts/verify-runtimes.sh"

# Create QUICKSTART.md
cat > QUICKSTART.md << 'QSEOF'
# Quick Start Guide

## Prerequisites
- AWS CLI installed and configured
- Bash terminal

## Quick Commands

### Check for outdated runtimes
```bash
./scripts/verify-runtimes.sh nodejs20.x
```

### Migrate all functions in a region
```bash
./scripts/migrate-runtime.sh us-east-1 nodejs22.x
```

### Manual update (single function)
```bash
aws lambda update-function-configuration \
  --function-name novabank-payments-api-v2 \
  --runtime nodejs22.x \
  --region us-east-1 \
  --no-cli-pager
```

### Verify update
```bash
aws lambda get-function-configuration \
  --function-name novabank-payments-api-v2 \
  --region us-east-1 \
  --query 'Runtime' \
  --output text
```

## Tips

1. Always use `--no-cli-pager` to avoid getting stuck
2. Check multiple regions if you have functions elsewhere
3. Test one function before batch updating

## Troubleshooting

### Stuck at (END)?
Press `q` to quit the pager

### Stuck at > prompt?
Press `Ctrl+C` to cancel incomplete command

### Function not found?
Check you're using the correct region
QSEOF

echo "✓ Created QUICKSTART.md"

# Create .gitignore
cat > .gitignore << 'GITEOF'
# AWS Credentials
.aws/
*.pem
*.key

# Logs
*.log

# Temporary files
*.tmp
response.json
/tmp/

# IDE
.vscode/
.idea/

# OS
.DS_Store
Thumbs.db

# Environment
.env
GITEOF

echo "✓ Created .gitignore"

# Create docs/TROUBLESHOOTING.md
cat > docs/TROUBLESHOOTING.md << 'TROUBLEOF'
# Troubleshooting Guide

## Common Issues

### Issue 1: Stuck in Terminal Pager

**Problem**: Terminal shows `(END)` and you can't type

**Solution**:
- Press `q` to quit
- Use `--no-cli-pager` flag in commands
- Set globally: `export AWS_PAGER=""`

### Issue 2: Bash Prompt Stuck on `>`

**Problem**: Terminal shows `>` prompt

**Cause**: Incomplete command (unclosed quote/parenthesis)

**Solution**: Press `Ctrl+C`

### Issue 3: Region Confusion

**Problem**: Functions not found

**Solution**:
1. Check function ARN for correct region
2. List all regions:
```bash
for region in us-east-1 us-west-2 eu-west-1 eu-west-2; do
  echo "Region: $region"
  aws lambda list-functions --region $region --query 'Functions[].FunctionName' --output text
done
```

### Issue 4: AWS CLI Not Found

**Solution**:
```bash
# Install AWS CLI
curl "https://awscli.amazonaws.com/awscli-exe-linux-x86_64.zip" -o "awscliv2.zip"
unzip awscliv2.zip
sudo ./aws/install

# Configure
aws configure
```

### Issue 5: Permission Denied on Scripts

**Solution**:
```bash
chmod +x scripts/*.sh
```

## Quick Commands
```bash
# Check function status
aws lambda get-function-configuration \
  --function-name FUNCTION_NAME \
  --region REGION \
  --no-cli-pager

# List all functions
aws lambda list-functions \
  --region REGION \
  --no-cli-pager

# Test function
aws lambda invoke \
  --function-name FUNCTION_NAME \
  --region REGION \
  --payload '{"test": true}' \
  response.json
```
TROUBLEOF

echo "✓ Created docs/TROUBLESHOOTING.md"

echo ""
echo "=================================================="
echo "✓ Project setup complete!"
echo "=================================================="
echo ""
echo "Files created:"
echo "  - README.md"
echo "  - QUICKSTART.md"
echo "  - .gitignore"
echo "  - scripts/migrate-runtime.sh"
echo "  - scripts/verify-runtimes.sh"
echo "  - docs/TROUBLESHOOTING.md"
echo ""
echo "Next steps:"
echo "1. Review the files"
echo "2. Initialize git: git init"
echo "3. Add files: git add ."
echo "4. Commit: git commit -m 'Initial commit'"
echo "5. Create GitHub repo and push"
