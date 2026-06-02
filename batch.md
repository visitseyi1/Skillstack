# Batch Wallet Operations

This reference covers executing operations across multiple wallets simultaneously — batch transfers, multi-signature operations, and synchronized actions.

---

## Overview

Skillstack enables batch operations across all registered wallets, useful for:
- **Airdrops**: Send tokens to multiple wallets
- **Sweeping**: Collect tokens from multiple wallets
- **Bulk transfers**: Send same amount to multiple addresses
- **Batch queries**: Check balances across many wallets at once

---

## Pre-Operation Checklist

### Required Checks

1. **Private Key Verification**
   ```bash
   [ -n "$PRIVATE_KEY" ] && echo "Ready" || echo "Configure PRIVATE_KEY"
   ```

2. **Network Confirmation**
   ```
   ⚠️ BATCH OPERATION — 3 WALLETS AFFECTED
   
   Network: Atlantic Testnet
   Operation: Batch Transfer
   
   Confirm [y/N]: _
   ```

3. **Preview All Operations**
   ```
   PREVIEW — 3 Transactions
   ┌────────────────┬────────────────┬────────────┐
   │ From           │ To             │ Amount     │
   ├────────────────┼────────────────┼────────────┤
   │ main-hodler    │ 0x742d...Eb1   │ 1.0 PHRS   │
   │ trading        │ 0x742d...Eb1   │ 0.5 PHRS   │
   │ savings        │ 0x742d...Eb1   │ 0.25 PHRS  │
   └────────────────┴────────────────┴────────────┘
   Total: 1.75 PHRS
   ```

---

## Batch Transfer Operations

### Batch Native Token Transfer

**Purpose**: Send native tokens to multiple recipients from one source.

```bash
# Read recipients from CSV or direct input
# Format: address,amount
# Example CSV: recipients.csv
# 0x742d...,1.0
# 0x5678...,0.5

# Execute each transfer
while IFS=, read -r ADDR AMOUNT; do
  echo "Sending $AMOUNT to $ADDR..."
  cast send "$ADDR" --value "$AMOUNT" ether --rpc-url $RPC_URL --private-key $PRIVATE_KEY
done < recipients.csv
```

### Batch ERC20 Transfer

**Purpose**: Transfer ERC20 tokens to multiple recipients.

```bash
# For each recipient
cast send "<TOKEN_ADDRESS>" "transfer(address,uint256)" <RECIPIENT> <AMOUNT_IN_WEI> \
  --rpc-url $RPC_URL --private-key $PRIVATE_KEY
```

### Sweep All Wallets to One Address

**Purpose**: Consolidate all tokens from multiple wallets to one address.

```bash
# Target address for consolidation
TARGET="0x742d35Cc6634C0532925a3b844Bc9e7595f0bEb1"

# For each wallet (requires private keys for each)
for WALLET_DATA in $(jq -r '.wallets[] | @base64' assets/wallets.json); do
  WALLET_KEY=$(echo $WALLET_DATA | base64 -d | jq -r '.privateKey')
  ADDR=$(echo $WALLET_DATA | base64 -d | jq -r '.address')
  
  echo "Sweeping from $ADDR..."
  BALANCE=$(cast balance $ADDR --rpc-url $RPC_URL --ether)
  
  # Calculate gas buffer (estimate gas first)
  GAS_ESTIMATE=$(cast estimate $ADDR --value $BALANCE --rpc-url $RPC_URL)
  SWEEP_AMOUNT=$(echo "$BALANCE - $GAS_BUFFER" | bc)
  
  if [ $(echo "$SWEEP_AMOUNT > 0" | bc) -eq 1 ]; then
    cast send $TARGET --value $SWEEP_AMOUNT ether \
      --rpc-url $RPC_URL --private-key $WALLET_KEY
  fi
done
```

---

## Batch Query Operations

### Batch Balance Check

**Purpose**: Query balances for all registered wallets at once.

```bash
echo "╔══════════════════════════════════════════════════════════╗"
echo "║          SKILLSTACK — BATCH BALANCE CHECK                ║"
echo "╚══════════════════════════════════════════════════════════╝"
echo ""

for WALLET_ENTRY in $(jq -r '.wallets[] | @base64' assets/wallets.json); do
  ALIAS=$(echo $WALLET_ENTRY | base64 -d | jq -r '.alias')
  ADDR=$(echo $WALLET_ENTRY | base64 -d | jq -r '.address')
  
  BALANCE=$(cast balance $ADDR --rpc-url $RPC_URL --ether)
  
  printf "%-15s %s %s\n" "$ALIAS" "$BALANCE" "$NATIVE_SYMBOL"
done

echo ""
echo "Checked $(jq '.wallets | length' assets/wallets.json) wallets"
```

**Output**:
```
╔══════════════════════════════════════════════════════════╗
║          SKILLSTACK — BATCH BALANCE CHECK                ║
╚══════════════════════════════════════════════════════════╝

main-hodler     100.000000000000000000 PHRS
trading          50.250000000000000000 PHRS
savings           0.000000000000000000 PHRS

Checked 3 wallets
```

---

### Batch Token Query

**Purpose**: Query specific ERC20 balance across all wallets.

```bash
TOKEN="0x..."  # Token contract address

echo "Token: $(cast call "$TOKEN" "symbol()(string)" --rpc-url $RPC_URL)"
echo ""
echo "┌─────────────────┬──────────────────────────┐"
echo "│ Wallet           │ Balance                   │"
echo "├─────────────────┼──────────────────────────┤"

for WALLET in $(jq -r '.wallets[].address' assets/wallets.json); do
  ALIAS=$(jq -r ".wallets[] | select(.address==\"$WALLET\") | .alias" assets/wallets.json)
  RAW=$(cast call "$TOKEN" "balanceOf(address)(uint256)" $WALLET --rpc-url $RPC_URL)
  # Convert using token decimals
  echo "│ $ALIAS │ $RAW │"
done

echo "└─────────────────┴──────────────────────────┘"
```

---

## CSV-Based Batch Operations

### Load Recipients from CSV

```bash
# CSV format: address,amount,tag
# Example: recipients.csv
# 0x742d...,1.0,investor1
# 0x5678...,0.5,investor2

# Validate CSV
validate_csv() {
  while IFS=, read -r ADDR AMOUNT TAG; do
    # Check address format
    if [[ ! $ADDR =~ ^0x[a-fA-F0-9]{40}$ ]]; then
      echo "Invalid address: $ADDR"
      return 1
    fi
  done < $1
}

# Execute with CSV
execute_batch_csv() {
  TOTAL=0
  COUNT=0
  
  while IFS=, read -r ADDR AMOUNT TAG; do
    echo "[$COUNT] Sending $AMOUNT to $ADDR ($TAG)..."
    TX_HASH=$(cast send $ADDR --value $AMOUNT ether --rpc-url $RPC_URL --private-key $PRIVATE_KEY | grep "transactionHash" | awk '{print $2}')
    echo "  TX: $TX_HASH"
    TOTAL=$(echo "$TOTAL + $AMOUNT" | bc)
    COUNT=$((COUNT + 1))
  done < $1
  
  echo ""
  echo "Batch complete: $COUNT transactions, $TOTAL total"
}
```

---

## Batch Transaction Safety

### Safety Features

1. **Dry Run Mode**: Preview all operations without executing
   ```bash
   DRY_RUN=true ./batch_operation.sh
   ```

2. **Gas Estimation**: Estimate total gas before execution
   ```bash
   ESTIMATED_GAS=0
   for TX in operations; do
     GAS=$(cast estimate ... 2>/dev/null)
     ESTIMATED_GAS=$((ESTIMATED_GAS + GAS))
   done
   echo "Estimated total gas: $ESTIMATED_GAS"
   ```

3. **Transaction Receipt Logging**: Save all receipts
   ```bash
   mkdir -p assets/batch-logs/$(date +%Y%m%d)
   cast send ... | tee "assets/batch-logs/$(date +%Y%m%d)/tx-001.log"
   ```

4. **Rollback Capability**: Track status for potential recovery
   ```bash
   # If a transaction fails, log and continue
   if ! TX_HASH=$(cast send ... 2>&1); then
     echo "FAILED: $TX_HASH" >> assets/batch-logs/failures.log
     continue
   fi
   ```

---

## Error Handling

| Error | Cause | Action |
|-------|-------|--------|
| Insufficient funds | Wallet can't cover transfer | Skip wallet, log warning |
| Nonce conflict | Concurrent operations | Wait and retry with new nonce |
| Gas estimation failed | Will fail on-chain | Skip this transaction |
| Invalid CSV row | Malformed input | Skip row, continue batch |

---

## Agent Guidelines

1. **Always dry run first**: Show preview before execution
2. **Warn about gas**: Batch ops can be expensive
3. **Log everything**: Save receipts to files
4. **Confirm mainnet**: Extra warning for mainnet batches
5. **Provide abort option**: Let user cancel mid-batch
6. **Summary after**: Show success/failure count
