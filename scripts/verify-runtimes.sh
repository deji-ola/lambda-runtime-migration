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
