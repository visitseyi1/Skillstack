# Skillstack — Pharos Agent Center Skill

**Skillstack** is a comprehensive multi-wallet portfolio management and skill orchestration skill for the Pharos Agent Center. It extends the core `pharos-skill-engine` with advanced capabilities for tracking, analyzing, and managing multiple wallets and DeFi positions.

---

## Features

- 📊 **Multi-Wallet Portfolio Tracking** — Monitor unlimited wallet addresses in a unified view
- 💼 **Cross-Wallet Analytics** — Compare performance, activity, and asset distribution
- 🌊 **DeFi Position Aggregation** — Consolidate staking, lending, and LP positions
- ⚙️ **Skill Orchestration** — Chain multiple skills for automated workflows
- 📦 **Batch Operations** — Execute transfers and queries across multiple wallets
- 📈 **Portfolio Reports** — Generate comprehensive portfolio snapshots and reports

---

## Installation

### Option 1: Via Pharos Agent Center

```bash
npx skills add https://github.com/visitseyi1/Skillstack
```

### Option 2: Manual Installation

1. Clone or download this repository
2. Place the `skillstack` folder in your skills directory:
   - **OpenClaw**: `~/.openclaw/skills/skillstack/`
   - **Claude Code**: `~/.claude/skills/skillstack/`
   - **Codex**: `~/.codex/skills/skillstack/`

### Option 3: Download ZIP

Download from: `https://github.com/visitseyi1/Skillstack/archive/refs/heads/main.zip`

---

## Usage

### Prerequisites

1. **Install Foundry** (required):
   ```bash
   curl -L https://foundry.paradigm.xyz | bash
   foundryup
   ```

2. **Configure Private Key** for write operations:
   ```bash
   export PRIVATE_KEY=<your-private-key>
   ```

---

### Basic Commands

| Task | Command |
|------|---------|
| Add a wallet | "Add wallet 0x... as my-trading-wallet" |
| View all portfolios | "Show my combined portfolio across all wallets" |
| Compare wallets | "Compare my main wallet vs trading wallet" |
| Check DeFi positions | "Show all my DeFi positions" |
| Generate report | "Generate a full portfolio report" |
| Batch balance check | "Check balances for all my wallets" |

---

## File Structure

```
skillstack/
├── SKILL.md                      # Main skill definition
├── README.md                     # This file
├── assets/
│   ├── config.sh                # Configuration and helper functions
│   ├── networks.json             # Network configuration (shared with pharos-skill-engine)
│   ├── wallets.json              # Wallet registry (add wallets here)
│   ├── tokens.json               # Known token list
│   └── protocols.json            # Known DeFi protocols
└── references/
    ├── wallet-registry.md        # Wallet management documentation
    ├── multi-wallet.md           # Multi-wallet portfolio view
    ├── analytics.md              # Cross-wallet analytics & reports
    ├── defi.md                   # DeFi position aggregation
    ├── batch.md                  # Batch operations
    └── orchestration.md          # Skill orchestration workflows
```

---

## Configuration

### Adding Wallets

Edit `assets/wallets.json`:

```json
{
  "wallets": [
    {
      "alias": "main-hodler",
      "address": "0x742d35Cc6634C0532925a3b844Bc9e7595f0bEb1",
      "tags": ["hodl", "long-term"],
      "addedAt": "2025-06-02",
      "notes": "My primary holding wallet"
    },
    {
      "alias": "trading",
      "address": "0x5678...efgh",
      "tags": ["trading", "active"],
      "addedAt": "2025-06-02"
    }
  ]
}
```

### Network Configuration

Default network is **Atlantic Testnet**. To use mainnet, set:

```bash
export SKILLSTACK_NETWORK=mainnet
```

Or modify `assets/networks.json` to change the default.

---

## Security

- **Never share your private key** — store in `$PRIVATE_KEY` environment variable
- **Always verify addresses** before executing transactions
- **Confirm network** (testnet/mainnet) before write operations
- **Review batch operations** before executing

---

## Integration with pharos-skill-engine

Skillstack works alongside `pharos-skill-engine`. For basic blockchain operations (balance queries, transfers, contract calls), the agent will delegate to the core skill. Skillstack provides the orchestration layer for multi-wallet scenarios.

---

## Campaign Submission

This skill was created for the **Pharos Agent Center Skill Builder Campaign**.

**Timeline**:
- Start: 25/05/26
- End: 08/06/26
- Winners: 15/06/26

**Reward**: $500 for exceptional skills!

**Submit**: Post in `#skill-submission` on [Pharos Discord](https://discord.com/invite/pharos)

---

## License

MIT-0 — Free to use, modify, and redistribute.

---

## Author

Built for the Pharos Agent Center ecosystem.
