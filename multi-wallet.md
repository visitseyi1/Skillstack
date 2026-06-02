# Multi-Wallet Portfolio View

This reference covers querying and displaying combined portfolio data across multiple tracked wallets.

## Overview

Skillstack can aggregate portfolio data from multiple wallets into a unified view, showing total holdings, asset distribution, and per-wallet breakdowns.

---

## Agent Execution Flow

### Step 1: Read Registry

```bash
# Read all tracked wallets
WALLETS=$(cat assets/wallets.json)
WALLET_COUNT=$(echo "$WALLETS" | jq '.wallets | length')

# Exit if no wallets
if [ "$WALLET_COUNT" -eq 0 ]; then
  echo "No wallets in registry. Add wallets first."
  exit 1
fi
```

### Step 2: Read Network Config

```bash
# Read network configuration
RPC_URL=$(jq -r '.networks[] | select(.name=="'$NETWORK'") | .rpcUrl' assets/networks.json)
NATIVE_SYMBOL=$(jq -r '.networks[] | select(.name=="'$NETWORK'") | .nativeToken' assets/networks.json)
EXPLORER_URL=$(jq -r '.networks[] | select(.name=="'$NETWORK'") | .explorerUrl' assets/networks.json)
```

### Step 3: Query Each Wallet

For each wallet in registry, execute:

```bash
# Native token balance
NATIVE_BALANCE=$(cast balance <ADDRESS> --rpc-url $RPC_URL --ether)

# ERC20 token balances (for each known token in assets/tokens.json)
for TOKEN in $(jq -r '.tokens[] | select(.network=="'$NETWORK'") | .address' assets/tokens.json 2>/dev/null); do
  RAW_BALANCE=$(cast call "$TOKEN" "balanceOf(address)(uint256)" <ADDRESS> --rpc-url $RPC_URL)
  DECIMALS=$(jq -r '.tokens[] | select(.address=="'$TOKEN'") | .decimals' assets/tokens.json)
  # Convert to readable: raw / 10^decimals
  echo "$TOKEN: $RAW_BALANCE (decimals: $DECIMALS)"
done
```

### Step 4: Aggregate Results

Collect and aggregate:
- Total native token across all wallets
- Total per ERC20 token
- Per-wallet breakdowns
- Percentage distribution

### Step 5: Display Portfolio

```
╔══════════════════════════════════════════════════════════════╗
║           SKILLSTACK PORTFOLIO — Multi-Wallet View            ║
╠══════════════════════════════════════════════════════════════╣
║  Network: Atlantic Testnet (atlantic-testnet)                ║
║  Wallets Tracked: 3                                          ║
║  Generated: 2025-06-02 12:00 UTC                             ║
╚══════════════════════════════════════════════════════════════╝

📊 TOTAL PORTFOLIO VALUE
┌──────────────────────────────────────────────────────────────┐
│  Native Token (PHRS):  150.25                               │
│  USDC:                  1,000.00                             │
│  USDT:                    50.00                              │
│  WETH:                    0.50                               │
└──────────────────────────────────────────────────────────────┘

📈 ASSET DISTRIBUTION
PHRS  ████████████████████████░░░░░░░░░░░  62.5%
USDC  ████████░░░░░░░░░░░░░░░░░░░░░░░░░░░  27.5%
USDT  ███░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░  2.5%
WETH  ██░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░  2.5%

💼 PER-WALLET BREAKDOWN
┌─────────────────┬──────────┬─────────────────────────────────┐
│ Wallet          │ PHRS     │ ERC20 Holdings                  │
├─────────────────┼──────────┼─────────────────────────────────┤
│ main-hodler     │ 100.00   │ USDC: 500, WETH: 0.25          │
│ trading         │  50.25   │ USDC: 500, USDT: 50, WETH: 0.25│
│ savings         │   0.00   │ —                               │
└─────────────────┴──────────┴─────────────────────────────────┘

🔗 VIEW ON EXPLORER
• main-hodler: https://atlantic.pharosscan.xyz/address/0x1234...abcd
• trading:     https://atlantic.pharosscan.xyz/address/0x5678...efgh
• savings:     https://atlantic.pharosscan.xyz/address/0x9abc...ijkl

💡 TIP: Use "skillstack compare" to compare wallet performance
```

---

## View Options

### All Wallets Combined (Default)

Aggregates all wallets into single portfolio view.

### Single Wallet Detail

```bash
# Query specific wallet by alias or address
WALLET_ADDR=$(jq -r '.wallets[] | select(.alias=="trading") | .address' assets/wallets.json)

# Query balance
cast balance $WALLET_ADDR --rpc-url $RPC_URL --ether
```

### Wallets with Specific Tag

```bash
# Filter wallets by tag
jq -r '.wallets[] | select(.tags | contains(["defi"])) | .address' assets/wallets.json
```

### Top N Wallets by Balance

Sort and display top wallets.

---

## CLI Reference

```bash
# Get all wallet addresses
jq -r '.wallets[].address' assets/wallets.json

# Get wallet by alias
jq -r '.wallets[] | select(.alias=="trading") | .address' assets/wallets.json

# Count wallets
jq '.wallets | length' assets/wallets.json

# Get wallet metadata
jq '.wallets[] | {alias, tags}' assets/wallets.json
```

---

## Error Handling

| Error | Cause | Action |
|-------|-------|--------|
| No wallets in registry | Empty registry | Prompt user to add wallets first |
| RPC connection failed | Network unreachable | Check RPC URL, try again |
| Empty balance | Wallet never used | Show 0 balance, note as fresh wallet |
| Token query failed | Non-standard token | Skip token, note in output |

---

## Agent Guidelines

1. **Always state network** when displaying portfolio
2. **Sort tokens** by value (highest first)
3. **Hide zero balances** for cleaner display
4. **Include explorer links** for each wallet
5. **State total count** of tracked wallets
6. **Note stale data** if RPC is slow
7. **Suggest next actions**: compare, send, track
