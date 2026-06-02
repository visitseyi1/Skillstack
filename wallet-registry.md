# Wallet Registry Management

This reference covers managing the Skillstack wallet registry — adding, removing, listing, and organizing tracked wallet addresses.

## Overview

The wallet registry is stored in `assets/wallets.json`. It tracks multiple wallet addresses with custom aliases and tags for easy identification.

## Registry File Structure

```json
{
  "wallets": [
    {
      "alias": "string",
      "address": "0x... (42 chars)",
      "tags": ["string"],
      "addedAt": "ISO date string",
      "notes": "optional string"
    }
  ]
}
```

---

## Operations

### List All Wallets

**Purpose**: Display all tracked wallets in a formatted table.

**Agent Steps**:
1. Read `assets/wallets.json`
2. If file doesn't exist, create with empty `wallets` array
3. Format as table:

| Alias | Address | Tags | Added |
|-------|---------|------|-------|
| main-hodler | 0x1234...abcd | [hodl, long] | 2025-01-15 |
| trading | 0x5678...efgh | [trading] | 2025-02-20 |

**CLI Command** (validation only):
```bash
# Validate address format (do not query on-chain)
cast chain-id --rpc-url <RPC_URL> 2>/dev/null && echo "RPC reachable"
```

---

### Add a Wallet

**Purpose**: Register a new wallet for tracking.

**Agent Steps**:
1. Prompt user for:
   - Wallet address (required)
   - Alias (required, e.g., "trading-wallet")
   - Tags (optional, e.g., "defi", "nft", "hodl")
   - Notes (optional)
2. Validate address format: must be `0x` + 40 hex characters
3. Check for duplicates (same address already in registry)
4. Add to `assets/wallets.json` with `addedAt` timestamp
5. Confirm addition to user

**Validation Script**:
```bash
# Check if address is valid EVM format
cast wallet address --private-key <DUMMY_KEY> 2>/dev/null || echo "invalid"
# Use a dummy key just for format validation, not for actual operations
```

**Example Add Operation**:
```
User: Add 0x742d35Cc6634C0532925a3b844Bc9e7595f0bEb1 as my savings wallet

Agent:
✓ Validating address format... 0x742d35Cc6634C0532925a3b844Bc9e7595f0bEb1
✓ Checking for duplicates... none found
Adding to registry...
✓ Wallet added successfully

| Field | Value |
|-------|-------|
| Alias | savings |
| Address | 0x742d...bEb1 |
| Tags | [] |
| Added | 2025-06-02 |

Total wallets tracked: 4
```

---

### Remove a Wallet

**Purpose**: Remove a wallet from the tracking registry.

**Agent Steps**:
1. Confirm which wallet to remove (by alias or address)
2. Show current registry entry
3. Get explicit user confirmation
4. Remove from `assets/wallets.json`
5. Confirm removal

**Safety Check**:
```
⚠️ Confirm wallet removal:
  Alias: savings
  Address: 0x742d...bEb1
  
Type 'REMOVE' to confirm deletion: _
```

---

### Update Wallet Metadata

**Purpose**: Update alias, tags, or notes for an existing wallet.

**Agent Steps**:
1. Identify wallet by alias or address
2. Prompt user for fields to update
3. Validate changes
4. Write updated entry to `assets/wallets.json`

**Updatable Fields**:
- `alias`: New friendly name
- `tags`: Replace or add tags
- `notes`: Update notes

---

### Search Wallets

**Purpose**: Find wallets by alias, tag, or address substring.

**Agent Steps**:
1. Read `assets/wallets.json`
2. Filter by search criteria
3. Display matching wallets

**Search Examples**:
- "Show me wallets tagged as defi"
- "Find wallet with address 0x742d..."
- "List all trading wallets"

---

## Tag System

### Recommended Tags

| Tag | Use Case |
|-----|----------|
| `hodl` | Long-term holding wallets |
| `trading` | Active trading addresses |
| `defi` | DeFi protocol interactions |
| `nft` | NFT purchases and collections |
| `cold` | Cold storage / hardware wallet |
| `hot` | Hot wallets / frequent access |
| `business` | Business/treasury wallets |
| `personal` | Personal use wallets |

### Tag Operations

**Add tag to wallet**:
```json
// Before
{ "alias": "trading", "tags": ["trading"] }

// After (user adds "defi" tag)
{ "alias": "trading", "tags": ["trading", "defi"] }
```

**Remove tag from wallet**:
```json
// Remove "hot" tag
{ "alias": "trading", "tags": ["trading", "defi"] }
```

---

## Error Handling

| Error | Cause | Action |
|-------|-------|--------|
| Invalid address format | Not 0x + 40 hex | Prompt user to check address |
| Duplicate address | Already in registry | Show existing entry, ask if update needed |
| Wallet not found | Alias/address doesn't exist | Show closest matches |
| Registry file missing | First-time setup | Create with empty wallets array |
| JSON parse error | Corrupt registry file | Backup corrupt file, create new |

---

## CLI Reference

```bash
# Read registry
cat assets/wallets.json

# Validate JSON
jq . assets/wallets.json

# Count wallets
jq '.wallets | length' assets/wallets.json

# List all addresses
jq -r '.wallets[].address' assets/wallets.json

# Find by tag
jq '.wallets[] | select(.tags | contains(["defi"]))' assets/wallets.json
```

---

## Agent Guidelines

1. **Always validate addresses** before adding to registry
2. **Suggest aliases** if user doesn't provide one (e.g., derive from tags)
3. **Default tags** to empty array `[]` if not specified
4. **Sort display** alphabetically by alias by default
5. **Truncate addresses** in display: show first 6 + last 4 characters
6. **Provide explorer links** for each wallet when showing registry
