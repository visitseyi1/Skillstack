#!/bin/bash
# Skillstack Configuration
# Source this file to load common variables

# Default network (change to "mainnet" for mainnet operations)
export SKILLSTACK_NETWORK="${SKILLSTACK_NETWORK:-atlantic-testnet}"

# Load network config
SKILLSTACK_RPC_URL=$(jq -r ".networks[] | select(.name==\"$SKILLSTACK_NETWORK\") | .rpcUrl" "$(dirname "$0")/networks.json")
SKILLSTACK_NATIVE_SYMBOL=$(jq -r ".networks[] | select(.name==\"$SKILLSTACK_NETWORK\") | .nativeToken" "$(dirname "$0")/networks.json")
SKILLSTACK_EXPLORER_URL=$(jq -r ".networks[] | select(.name==\"$SKILLSTACK_NETWORK\") | .explorerUrl" "$(dirname "$0")/networks.json")

# Alias for convenience
export RPC_URL="$SKILLSTACK_RPC_URL"
export NATIVE_SYMBOL="$SKILLSTACK_NATIVE_SYMBOL"
export EXPLORER_URL="$SKILLSTACK_EXPLORER_URL"

# Colors for output
export COLOR_RESET='\033[0m'
export COLOR_BOLD='\033[1m'
export COLOR_GREEN='\033[0;32m'
export COLOR_YELLOW='\033[0;33m'
export COLOR_RED='\033[0;31m'
export COLOR_BLUE='\033[0;34m'

# Emoji indicators
export EMOJI_CHECK="✓"
export EMOJI_CROSS="✗"
export EMOJI_WARN="⚠️"
export EMOJI_INFO="ℹ️"

# Helper functions
log_info() {
    echo -e "${COLOR_BLUE}${EMOJI_INFO}${COLOR_RESET} $1"
}

log_success() {
    echo -e "${COLOR_GREEN}${EMOJI_CHECK}${COLOR_RESET} $1"
}

log_error() {
    echo -e "${COLOR_RED}${EMOJI_CROSS}${COLOR_RESET} $1"
}

log_warn() {
    echo -e "${COLOR_YELLOW}${EMOJI_WARN}${COLOR_RESET} $1"
}

# Validate address format
validate_address() {
    local addr=$1
    if [[ $addr =~ ^0x[a-fA-F0-9]{40}$ ]]; then
        return 0
    else
        return 1
    fi
}

# Truncate address for display
truncate_address() {
    local addr=$1
    echo "${addr:0:6}...${addr: -4}"
}

# Get wallet count
get_wallet_count() {
    jq '.wallets | length' "$(dirname "$0")/wallets.json"
}

# Check if private key is configured
check_private_key() {
    if [ -z "$PRIVATE_KEY" ]; then
        log_error "PRIVATE_KEY environment variable not set"
        echo "Set it with: export PRIVATE_KEY=<your-private-key>"
        return 1
    fi
    return 0
}

# Confirm network
confirm_network() {
    log_info "Target network: $SKILLSTACK_NETWORK ($SKILLSTACK_NATIVE_SYMBOL)"
    if [ "$SKILLSTACK_NETWORK" = "mainnet" ]; then
        log_warn "Operating on MAINNET — please confirm with 'y'"
        read -p "Continue? " -n 1 -r
        echo
        if [[ ! $REPLY =~ ^[Yy]$ ]]; then
            return 1
        fi
    fi
    return 0
}
