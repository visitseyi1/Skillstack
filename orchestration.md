# Skill Orchestration

This reference covers orchestrating multiple skills together for automated workflows — chaining operations, conditional logic, and multi-step pipelines.

---

## Overview

Skillstack enables **skill stacking** — combining multiple skills and operations into automated workflows that execute sequentially or conditionally.

### Use Cases

- **Portfolio refresh**: Query all balances → update portfolio → generate report
- **Daily standup**: Check balances → compare to yesterday → alert on changes
- **Portfolio rebalancing**: Read current allocation → calculate target → execute swaps
- **Multi-step DeFi**: Check approval → approve → deposit → stake
- **Automated DCA**: Schedule deposits across wallets

---

## Orchestration Framework

### Basic Orchestration Pattern

```bash
#!/bin/bash
# skillstack-orchestrate.sh

# Step 1: Query current state
echo "=== Step 1: Portfolio Snapshot ==="
./query-all-wallets.sh

# Step 2: Analyze and decide
echo "=== Step 2: Analysis ==="
./analyze-allocation.sh

# Step 3: Execute if needed
echo "=== Step 3: Execution ==="
./execute-if-needed.sh

# Step 4: Report results
echo "=== Step 4: Report ==="
./generate-report.sh
```

---

## Workflow Templates

### Daily Portfolio Check

```bash
# daily-check.sh — Run daily portfolio health check

# Load network config
source assets/config.sh

echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo "  SKILLSTACK — Daily Portfolio Check"
echo "  $(date)"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo ""

# 1. Get current balances
echo "📊 BALANCE CHECK"
echo "────────────────────────────────────────────────────────────"
WALLETS=$(jq '.wallets | length' assets/wallets.json)
echo "Wallets tracked: $WALLETS"
echo ""

for WALLET in $(jq -r '.wallets[].address' assets/wallets.json); do
  ALIAS=$(jq -r ".wallets[] | select(.address==\"$WALLET\") | .alias" assets/wallets.json)
  BAL=$(cast balance $WALLET --rpc-url $RPC_URL --ether)
  printf "  %-12s %s %s\n" "$ALIAS:" "$BAL" "$NATIVE_SYMBOL"
done

# 2. Check for significant changes
echo ""
echo "📈 ACTIVITY CHECK"
echo "────────────────────────────────────────────────────────────"
# Compare with last snapshot
if [ -f assets/last-snapshot.json ]; then
  echo "Comparing with previous snapshot..."
  # Add comparison logic
else
  echo "No previous snapshot found. Creating baseline..."
fi

# 3. Generate alerts
echo ""
echo "⚠️ ALERTS"
echo "────────────────────────────────────────────────────────────"
LOW_BALANCE=0.01  # Alert if below 0.01
for WALLET in $(jq -r '.wallets[].address' assets/wallets.json); do
  BAL=$(cast balance $WALLET --rpc-url $RPC_URL --ether)
  IS_LOW=$(echo "$BAL < $LOW_BALANCE" | bc)
  if [ "$IS_LOW" -eq 1 ]; then
    ALIAS=$(jq -r ".wallets[] | select(.address==\"$WALLET\") | .alias" assets/wallets.json)
    echo "  ⚠️ $ALIAS balance low: $BAL $NATIVE_SYMBOL"
  fi
done

# 4. Save snapshot
echo ""
echo "💾 Saving snapshot..."
cp assets/wallets.json assets/last-snapshot.json

echo ""
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo "  Check complete"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
```

---

### Automated Rebalancing

```bash
# rebalance.sh — Rebalance portfolio to target allocation

# Target allocation (configurable)
TARGET_PHRS=0.6      # 60% PHRS
TARGET_USDC=0.3      # 30% USDC
TARGET_OTHER=0.1     # 10% other

# Get current values
TOTAL_PORTFOLIO=0
declare -A WALLET_VALUES

for WALLET in $(jq -r '.wallets[].address' assets/wallets.json); do
  PHRS_BAL=$(cast balance $WALLET --rpc-url $RPC_URL --ether)
  # Calculate USD value (simplified)
  USD_VALUE=$PHRS_BAL  # Assume 1:1 for native token
  WALLET_VALUES[$WALLET]=$USD_VALUE
  TOTAL_PORTFOLIO=$(echo "$TOTAL_PORTFOLIO + $USD_VALUE" | bc)
done

# Calculate target per wallet
TARGET_PER_WALLET=$(echo "scale=18; $TOTAL_PORTFOLIO / $WALLET_COUNT" | bc)

# Calculate deviations
echo "REBALANCING ANALYSIS"
echo "────────────────────────────────────────────────────────────"
for WALLET in $(jq -r '.wallets[].address' assets/wallets.json); do
  ALIAS=$(jq -r ".wallets[] | select(.address==\"$WALLET\") | .alias" assets/wallets.json)
  CURRENT=${WALLET_VALUES[$WALLET]}
  DEVIATION=$(echo "scale=18; $CURRENT - $TARGET_PER_WALLET" | bc)
  
  if (( $(echo "$DEVIATION > 0.1" | bc -l) )); then
    echo "  $ALIAS: OVER by $DEVIATION (send to underweight wallet)"
  elif (( $(echo "$DEVIATION < -0.1" | bc -l) )); then
    echo "  $ALIAS: UNDER by ${DEVIATION#-} (receive from overweight)"
  else
    echo "  $ALIAS: OK (+-$DEVIATION)"
  fi
done
```

---

### Multi-Wallet Sweep to Treasury

```bash
# sweep-to-treasury.sh — Consolidate all wallets to treasury

TREASURY="0x742d35Cc6634C0532925a3b844Bc9e7595f0bEb1"
GAS_BUFFER="0.001"  # Keep 0.001 for gas

echo "════════════════════════════════════════════════════════════"
echo "  SWEEP TO TREASURY"
echo "════════════════════════════════════════════════════════════"
echo ""
echo "Target: $TREASURY"
echo ""

# Calculate totals first (read-only)
TOTAL_TO_SWEEP=0
for WALLET in $(jq -r '.wallets[].address' assets/wallets.json); do
  ALIAS=$(jq -r ".wallets[] | select(.address==\"$WALLET\") | .alias" assets/wallettes.json)
  BAL=$(cast balance $WALLET --rpc-url $RPC_URL --ether)
  SWEEPABLE=$(echo "$BAL - $GAS_BUFFER" | bc)
  
  if (( $(echo "$SWEEPABLE > 0" | bc) )); then
    TOTAL_TO_SWEEP=$(echo "$TOTAL_TO_SWEEP + $SWEEPABLE" | bc)
    echo "  $ALIAS: $SWEEPABLE $NATIVE_SYMBOL"
  fi
done

echo ""
echo "Total to sweep: $TOTAL_TO_SWEEP $NATIVE_SYMBOL"
echo ""
read -p "Proceed with sweep? (type 'sweep' to confirm): " CONFIRM

if [ "$CONFIRM" = "sweep" ]; then
  # Execute sweeps
  for WALLET in $(jq -r '.wallets[].address' assets/wallets.json); do
    ALIAS=$(jq -r ".wallets[] | select(.address==\"$WALLET\") | .alias" assets/wallets.json)
    # ... execute sweep for each wallet
  done
  echo "Sweep complete!"
fi
```

---

## Conditional Workflows

### If-This-Then-That Logic

```bash
# conditional-execute.sh

# Check condition
BALANCE=$(cast balance $WALLET --rpc-url $RPC_URL --ether)
THRESHOLD=1.0

if (( $(echo "$BALANCE > $THRESHOLD" | bc -l) )); then
  echo "Balance above threshold. Executing action..."
  # Execute action
else
  echo "Balance below threshold. Skipping."
fi
```

### Multi-Condition Workflow

```bash
# Complex condition: Alert if ALL met
# - Total portfolio > 100 PHRS
# - Any single wallet < 0.01 PHRS
# - More than 3 wallets tracked

ALERT=false

# Check total
if (( $(echo "$TOTAL > 100" | bc -l) )); then
  echo "Portfolio healthy"
else
  echo "⚠️ Portfolio below threshold"
  ALERT=true
fi

# Check individual
for WALLET in $(jq -r '.wallets[].address' assets/wallets.json); do
  BAL=$(cast balance $WALLET --rpc-url $RPC_URL --ether)
  if (( $(echo "$BAL < 0.01" | bc -l) )); then
    ALIAS=$(jq -r ".wallets[] | select(.address==\"$WALLET\") | .alias" assets/wallets.json)
    echo "⚠️ $ALIAS has low balance"
    ALERT=true
  fi
done

# Final decision
if [ "$ALERT" = true ]; then
  echo "Sending alert..."
  # Alert logic
fi
```

---

## Scheduling

### Cron-Based Scheduling

```bash
# Add to crontab
# Run daily portfolio check at 9 AM UTC
0 9 * * * /path/to/skillstack/daily-check.sh >> /path/to/skillstack/logs/daily.log 2>&1

# Run weekly report on Mondays at 8 AM
0 8 * * 1 /path/to/skillstack/weekly-report.sh >> /path/to/skillstack/logs/weekly.log 2>&1
```

---

## Workflow Output Format

```
╔══════════════════════════════════════════════════════════════╗
║           SKILLSTACK WORKFLOW — COMPLETE                     ║
╠══════════════════════════════════════════════════════════════╣
║  Workflow:     Daily Portfolio Check                         ║
║  Started:      2025-06-02 09:00 UTC                         ║
║  Completed:    2025-06-02 09:00 UTC                         ║
║  Duration:    2.3 seconds                                    ║
╠══════════════════════════════════════════════════════════════╣
║  STEPS                                                        ║
║  ───────────────────────────────────────────────────────────  ║
║  ✓ [1/4] Query wallet balances         0.8s                  ║
║  ✓ [2/4] Compare with snapshot           0.5s                  ║
║  ✓ [3/4] Generate alerts                0.3s                  ║
║  ✓ [4/4] Save snapshot                   0.7s                  ║
╠══════════════════════════════════════════════════════════════╣
║  RESULT                                                       ║
║  ───────────────────────────────────────────────────────────  ║
║  Wallets checked:    3                                       ║
║  Alerts generated:   1 (low balance)                         ║
║  Snapshot saved:    assets/last-snapshot.json               ║
╚══════════════════════════════════════════════════════════════╝
```

---

## Error Handling in Workflows

| Error | Handling |
|-------|----------|
| RPC timeout | Retry 3x with exponential backoff |
| Wallet empty | Log and continue to next |
| Script failure | Halt and report step that failed |
| Network switch | Pause, confirm, resume |

---

## Agent Guidelines

1. **Always log** workflow execution
2. **Provide step-by-step output** for transparency
3. **Offer abort** at decision points
4. **Save state** for resume capability
5. **Notify on completion** with summary
