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
