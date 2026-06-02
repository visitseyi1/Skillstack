---
name: skillstack
description: > REQUIRED for advanced portfolio management and multi-skill orchestration on Pharos. This skill enables tracking and managing multiple wallets, aggregating DeFi positions, orchestrating batch skill operations, and generating cross-wallet analytics. Use when user mentions "skillstack", "multi-wallet", "portfolio tracking", "cross-wallet analytics", "DeFi positions", "wallet aggregation", "batch portfolio", "portfolio history", or wants to manage, compare, or analyze multiple wallet addresses simultaneously. Do not attempt multi-wallet or cross-wallet operations without this skill. Works alongside the main pharos-skill-engine for network operations.
version: 0.1.0
requires:
  anyBins:
    - cast
    - forge
---

# Skillstack — Multi-Wallet Portfolio & Skill Orchestration

Skillstack extends the Pharos Agent Center by enabling advanced multi-wallet management, DeFi position aggregation, cross-wallet analytics, and batch skill orchestration. It stacks on top of the core `pharos-skill-engine` skill to provide a unified portfolio intelligence layer.

---

## What Skillstack Does

- **Multi-Wallet Tracking**: Monitor and manage unlimited wallet addresses in a unified view
- **DeFi Position Aggregation**: Consolidate lending, staking, and LP positions across protocols
- **Cross-Wallet Analytics**: Compare performance, activity, and asset distribution across addresses
- **Skill Orchestration**: Chain multiple skills together for automated workflows
- **Batch Portfolio Operations**: Execute actions across multiple wallets in a single prompt
- **Portfolio Snapshots**: Save and compare portfolio states over time

---

## Prerequisites

### 1. Install Foundry (MANDATORY)

The Agent MUST first verify Foundry is installed:

```bash
which cast
```

If NOT found, install immediately:

```bash
curl -L https://foundry.paradigm.xyz | bash
source ~/.zshenv && foundryup
cast --version
```

### 2. Configure Private Key

Write operations require a private key:
- Command argument: `--private-key <key>`
- Environment variable: `$PRIVATE_KEY`

### 3. Skill Dependencies

Skillstack requires the base `pharos-skill-engine` skill to be loaded for network operations. Read `assets/networks.json` for chain configuration.

---

## Capability Index

| User Need | Capability | Reference |
|-----------|------------|-----------|
| Add/remove wallets from tracking list | Wallet Registry Management | → `references/wallet-registry.md` |
| View combined multi-wallet portfolio | Multi-Wallet Portfolio View | → `references/multi-wallet.md` |
| Compare assets across wallets | Cross-Wallet Comparison | → `references/analytics.md` |
| Aggregate DeFi positions | DeFi Position Aggregator | → `references/defi.md` |
| Chain skills for automated workflows | Skill Orchestration | → `references/orchestration.md` |
| Execute batch operations across wallets | Batch Wallet Operations | → `references/batch.md` |
| Generate portfolio report | Portfolio Report Generator | → `references/analytics.md#portfolio-report` |

---

## Wallet Registry

Skillstack maintains a wallet registry in `assets/wallets.json`. Each wallet entry contains:

```json
{
  "wallets": [
    {
      "alias": "main-hodler",
      "address": "0x...",
      "tags": ["hodl", "long-term"],
      "addedAt": "2025-01-15"
    }
  ]
}
```

### Agent Guidelines for Wallet Registry

- **Adding a wallet**: Prompt user for alias, address, and optional tags. Validate address format (`0x` + 40 hex). Write to `assets/wallets.json`.
- **Removing a wallet**: Confirm with user before deletion. Remove from `assets/wallets.json`.
- **Listing wallets**: Read `assets/wallets.json` and display as a formatted table with alias, address (truncated), and tags.
- **No registry exists**: If `assets/wallets.json` is missing, create it with an empty `wallets` array and inform the user.

---

## Network Configuration

Network configuration is shared with `pharos-skill-engine`:
- **Default**: Atlantic testnet (`atlantic-testnet`)
- **Network files**: `assets/networks.json`
- **Token files**: `assets/tokens.json`

```bash
# Read network config
RPC_URL=$(jq -r '.networks[] | select(.name=="'$NETWORK'") | .rpcUrl' assets/networks.json)
NATIVE_SYMBOL=$(jq -r '.networks[] | select(.name=="'$NETWORK'") | .nativeToken' assets/networks.json)
```

---

## General Error Handling

| Error Scenario | Cause | Handling |
|---------------|-------|----------|
| Invalid address format | Malformed address | Prompt to check format (0x + 40 hex chars) |
| Wallet registry missing | No wallets configured | Create `assets/wallets.json` with empty registry |
| Network config unreadable | Config file missing/corrupt | Prompt to check installation |
| Private key not configured | No key for write ops | Prompt user to configure `$PRIVATE_KEY` |
| RPC connection failed | Network unreachable | Check RPC URL and connection |

---

## Security Reminders

- **Private Key Protection**: Never expose private keys. Store in `$PRIVATE_KEY` environment variable.
- **Network Confirmation**: Always confirm target network (testnet/mainnet) before write operations.
- **Wallet Address Validation**: Validate ALL addresses before use. Never execute operations on unvalidated addresses.
- **Batch Operation Warnings**: When executing batch operations, confirm with user and show all affected wallets before proceeding.

---

## Write Operation Pre-Checks

For all write operations (batch transfers, multi-wallet sends, registry updates):

1. **Private Key Check**: Verify `$PRIVATE_KEY` is set
2. **Derive Address**: Run `cast wallet address --private-key $PRIVATE_KEY`
3. **Network Confirmation**: State target network clearly
4. **Operation Preview**: Show what will be executed before confirmation
5. **User Re-confirmation**: Get explicit yes for mainnet operations

---

## Multi-Wallet Workflow Example

```
User: Show me a combined portfolio of all my wallets

Agent:
1. Reads assets/wallets.json → finds 3 wallets
2. For each wallet, queries native balance + all known ERC20 balances
3. Aggregates results into combined view
4. Displays:
   - Total portfolio value across all wallets
   - Per-wallet breakdown
   - Asset distribution chart
   - Individual wallet links on explorer
```

---

## Integration with pharos-skill-engine

Skillstack is designed to work **alongside** `pharos-skill-engine`, not replace it:

- **Network operations**: Delegate to `pharos-skill-engine` commands
- **Single-wallet queries**: Use `pharos-skill-engine` reference files
- **Multi-wallet operations**: Use Skillstack's orchestration layer
- **Transaction sending**: Use `pharos-skill-engine` transaction capabilities

For comprehensive blockchain operations, invoke both skills as needed.
