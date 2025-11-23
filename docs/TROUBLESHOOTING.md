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
