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
