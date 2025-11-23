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
