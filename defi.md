# DeFi Position Aggregator

This reference covers tracking and aggregating DeFi positions across wallets — including staking, lending, liquidity pools, and yield farming.

---

## Overview

Skillstack's DeFi aggregator helps track positions across protocols by:

1. **Staking Positions**: Locked tokens, rewards pending
2. **Lending Positions**: Supplied assets, borrow balances
3. **LP Positions**: Liquidity pool tokens, underlying assets
4. **Yield Farming**: Farm token rewards, multipliers

---

## Known Protocol Registry

Store known protocols in `assets/protocols.json`:

```json
{
  "protocols": [
    {
      "name": "ExampleSwap",
      "type": "DEX",
      "routerAddress": "0x...",
      "factoryAddress": "0x...",
      "lpTokenSymbol": "EX-LP",
      "chainId": 688689
    }
  ]
}
```

---

## DeFi Query Templates

### Check LP Token Balance

**Purpose**: Check if wallet holds LP tokens from a DEX.

```bash
# Query LP token balance
LP_BALANCE=$(cast call "<LP_TOKEN_ADDRESS>" "balanceOf(address)(uint256)" <WALLET> --rpc-url $RPC_URL)

# Get LP token total supply
LP_SUPPLY=$(cast call "<LP_TOKEN_ADDRESS>" "totalSupply()(uint256)" --rpc-url $RPC_URL)

# Get token0 and token1 reserves
RESERVES=$(cast call "<LP_TOKEN_ADDRESS>" "getReserves()(uint112,uint112,uint32)" --rpc-url $RPC_URL)
TOKEN0_RESERVE=$(echo $RESERVES | awk '{print $1}')
TOKEN1_RESERVE=$(echo $RESERVES | awk '{print $2}')
```

---

### Calculate LP Position Value

**Purpose**: Calculate USD value of LP position.

```bash
# Get token decimals
TOKEN0_DECIMALS=$(cast call "<TOKEN0_ADDRESS>" "decimals()(uint8)" --rpc-url $RPC_URL)
TOKEN1_DECIMALS=$(cast call "<TOKEN1_ADDRESS>" "decimals()(uint8)" --rpc-url $RPC_URL)

# Calculate share of pool
# share = lp_balance / lp_total_supply
LP_SHARE=$(echo "scale=18; $LP_BALANCE / $LP_SUPPLY" | bc)

# Calculate token amounts
TOKEN0_AMOUNT=$(echo "scale=18; $LP_SHARE * $TOKEN0_RESERVE / 10^$TOKEN0_DECIMALS" | bc)
TOKEN1_AMOUNT=$(echo "scale=18; $LP_SHARE * $TOKEN1_RESERVE / 10^$TOKEN1_DECIMALS" | bc)
```

---

### Check Staking Rewards

**Purpose**: Query pending staking rewards.

```bash
# Common staking contract calls
REWARD_PER_TOKEN=$(cast call "<STAKING_ADDRESS>" "rewardPerToken()(uint256)" --rpc-url $RPC_URL)
USER_STAKED=$(cast call "<STAKING_ADDRESS>" "balanceOf(address)(uint256)" <WALLET> --rpc-url $RPC_URL)
PENDING_REWARDS=$(cast call "<STAKING_ADDRESS>" "earned(address)(uint256)" <WALLET> --rpc-url $RPC_URL)
```

---

### Lending Position Check

**Purpose**: Check supplied and borrowed amounts in lending protocols.

```bash
# Aave-style
SUPPLIED=$(cast call "<POOL_ADDRESS>" "getUserAccountData(address)(uint256,uint256,uint256,uint256,uint256,uint256)" <WALLET> --rpc-url $RPC_URL)
# Returns: totalCollateralBase, totalDebtBase, availableBorrowsBase, currentLiquidationThreshold, ltv, healthFactor

# Compound-style
SUPPLIED_BALANCE=$(cast call "<C_TOKEN_ADDRESS>" "balanceOfUnderlying(address)(uint256)" <WALLET> --rpc-url $RPC_URL)
BORROW_BALANCE=$(cast call "<C_TOKEN_ADDRESS>" "borrowBalanceCurrent(address)(uint256)" <WALLET> --rpc-url $RPC_URL)
```

---

## Multi-Wallet DeFi Aggregation

### Aggregate All Positions

```bash
# For each wallet, check known protocols
for WALLET in $(jq -r '.wallets[].address' assets/wallets.json); do
  echo "=== $WALLET ==="
  
  # Check LP positions
  for PROTOCOL in $(jq -r '.protocols[] | select(.type=="DEX") | .name' assets/protocols.json); do
    LP_ADDR=$(jq -r '.protocols[] | select(.name=="'$PROTOCOL'") | .lpTokenAddress' assets/protocols.json)
    BALANCE=$(cast call "$LP_ADDR" "balanceOf(address)(uint256)" $WALLET --rpc-url $RPC_URL)
    if [ "$BALANCE" -gt 0 ]; then
      echo "$PROTOCOL LP: $BALANCE"
    fi
  done
done
```

---

## DeFi Portfolio Display

```
╔══════════════════════════════════════════════════════════════╗
║               DEFI POSITIONS — All Wallets                    ║
╠══════════════════════════════════════════════════════════════╣
║  Network: Atlantic Testnet | Protocol Count: 3               ║
╚══════════════════════════════════════════════════════════════╝

🏦 LENDING
┌─────────────────┬────────────────┬────────────┬──────────────┐
│ Wallet          │ Supplied       │ Borrowed   │ APY          │
├─────────────────┼────────────────┼────────────┼──────────────┤
│ main-hodler     │ 500 USDC       │ 0 USDC     │ 4.2%         │
│ trading         │ 0 USDC         │ 100 USDC   │ 6.8%         │
└─────────────────┴────────────────┴────────────┴──────────────┘

🌊 LIQUIDITY POOLS
┌─────────────────┬────────────────┬──────────────────────────┐
│ Wallet          │ Pool           │ Position Value          │
├─────────────────┼────────────────┼──────────────────────────┤
│ main-hodler     │ PHRS/USDC      │ $250.00 (2.5 LP)        │
│ trading         │ PHRS/WETH      │ $125.00 (1.2 LP)        │
└─────────────────┴────────────────┴──────────────────────────┘

🎯 STAKING
┌─────────────────┬────────────────┬────────────┬──────────────┐
│ Wallet          │ Staked         │ Rewards    │ APY          │
├─────────────────┼────────────────┼────────────┼──────────────┤
│ trading         │ 100 PHRS       │ 2.5 PHRS   │ 12.0%        │
└─────────────────┴────────────────┴────────────┴──────────────┘

📊 DEFI SUMMARY
─────────────────────────────────────────────────────────────
Total Supplied:      $500.00
Total Borrowed:      $100.00
Total in LP:         $375.00
Total Staked:        $100.00
──────────────────────────────
Net DeFi Exposure:   $875.00
```

---

## Adding Custom Protocols

### Protocol Registration

```bash
# Add to assets/protocols.json
cat >> assets/protocols.json << 'EOF'
{
  "name": "MyProtocol",
  "type": "STAKING",
  "stakingAddress": "0x...",
  "rewardToken": "0x...",
  "chainId": 688689
}
EOF
```

### Required Fields by Type

| Type | Required Fields |
|------|-----------------|
| DEX | `factoryAddress`, `routerAddress`, `lpTokenAddress` |
| Lending | `poolAddress`, `aTokenAddress` |
| Staking | `stakingAddress`, `rewardToken` |
| Yield | `farmAddress`, `rewardToken`, `wantToken` |

---

## Error Handling

| Error | Cause | Action |
|-------|-------|--------|
| Call reverted | Not a pool member | Show 0 balance |
| Empty reserves | New LP pool | Note as minimal liquidity |
| Unknown protocol | Not in registry | Prompt to add manually |

---

## Agent Guidelines

1. **Note estimates**: DeFi values are estimates based on on-chain data
2. **Mark unsupported**: Mark positions from unknown protocols
3. **Include rewards**: Always show pending rewards
4. **Warn about approximations**: LP values use spot prices, may vary
5. **Suggest actions**: "Claim rewards", "Add liquidity", etc.
