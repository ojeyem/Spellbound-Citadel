# MysticHaven - Enchanted Realm Treasury Protocol

## Overview

MysticHaven is a fantasy-themed DeFi protocol built on Clarity smart contracts. The protocol implements a comprehensive treasury management system with staking mechanisms, governance features, and NFT rewards, all wrapped in an enchanted fantasy theme.

## Core Features

### Token System
- **Mystical Essence**: Fungible token representing the protocol's base currency
- **Enchanter Emblems**: Non-fungible tokens (NFTs) minted as proof of crystal chamber investments

### Crystal Chamber (Staking)
Users can channel their mystical essence tokens into crystal chambers to earn mana rewards over time.

- Minimum investment: 1,000,000 micro-units (1 essence token with 6 decimals)
- Mana generation rate: 1% per cycle (100 basis points)
- Automatic emblem minting upon successful channeling
- Flexible withdrawal system

### Governance System
The protocol features a Council of Elders governance mechanism where enchanters can propose and vote on decrees.

- Decree creation requires minimum crystal chamber investment
- Voting power weighted by staked amount (influence)
- Minimum deliberation time: 1,440 blocks (approximately 1 day)
- Majority threshold: 50% (5,000 basis points, adjustable)

### Administrative Controls
- Realm sealing mechanism for emergency pauses
- Multi-archmage authorization system
- Adjustable governance parameters

## Contract Functions

### Read-Only Functions

#### `get-realm-details`
Returns comprehensive protocol information including name, version, sealed status, and total crystals channeled.

#### `get-enchanter-chamber (enchanter principal)`
Retrieves chamber information for a specific enchanter including staked amount and timing data.

#### `get-essence-balance (enchanter principal)`
Returns the mystical essence token balance of an enchanter.

#### `get-total-essence`
Returns the total supply of mystical essence tokens.

#### `get-decree (decree-id uint)`
Retrieves detailed information about a specific decree.

#### `calculate-enchanter-mana (enchanter principal)`
Calculates pending mana rewards for an enchanter based on time elapsed and staked amount.

#### `get-enchanter-emblems (enchanter principal)`
Returns list of emblem IDs owned by an enchanter.

#### `get-emblem-record (emblem-id uint)`
Retrieves metadata for a specific enchanter emblem.

### Public Functions

#### Token Operations

**`conjure-essence (recipient principal) (amount uint)`**
- Mints new mystical essence tokens
- Restricted to Grand Archmage and authorized archmages
- Validates recipient and amount

**`transfer-essence (amount uint) (recipient principal)`**
- Transfers mystical essence between enchanters
- Requires realm to be unsealed
- Standard token transfer with validation

**`dissipate-essence (amount uint)`**
- Burns mystical essence tokens from sender's balance

#### Crystal Chamber Operations

**`channel-crystals (amount uint)`**
- Stakes essence tokens in crystal chamber
- Mints enchanter emblem NFT as proof
- Initializes or updates chamber state
- Returns emblem ID on success

**`release-crystals (amount uint)`**
- Withdraws staked essence from crystal chamber
- Partial or full withdrawal supported
- Updates or removes chamber state accordingly

**`harvest-mana`**
- Claims accumulated mana rewards
- Automatically mints new essence tokens as rewards
- Updates harvest timestamp

#### Governance Operations

**`proclaim-decree (title description deliberation-time spell-contract spell-incantation)`**
- Creates new governance proposal
- Requires minimum chamber investment
- Sets voting period based on deliberation-time parameter
- Links executable contract and function for enacted decrees

**`attest-decree (decree-id uint) (blessing bool)`**
- Casts vote on active decree
- Voting power equals staked amount (influence)
- One vote per enchanter per decree
- Must vote before expiration block

#### NFT Operations

**`transfer-emblem (emblem-id uint) (recipient principal)`**
- Transfers enchanter emblem NFT to another address
- Standard NFT transfer with validation

#### Administrative Operations

**`seal-realm (sealed bool)`**
- Emergency pause mechanism
- Restricted to Grand Archmage
- Prevents most protocol interactions when sealed

**`bestow-archmage-power (archmage principal)`**
- Grants archmage privileges to an address
- Allows minting tokens and administrative actions
- Restricted to Grand Archmage

**`revoke-archmage-power (archmage principal)`**
- Removes archmage privileges from an address
- Restricted to Grand Archmage

**`adjust-elder-majority (new-majority uint)`**
- Updates governance majority threshold
- Must be between 1,000 and 10,000 basis points (10% to 100%)
- Restricted to Grand Archmage and authorized archmages

## Constants

- `ESSENCE-PRECISION`: 8 (token decimal precision)
- `MIN-DELIBERATION-TIME`: 1,440 blocks
- `MANA-GENERATION-RATE`: 100 basis points (1%)
- `MIN-CRYSTAL-INVESTMENT`: 1,000,000 micro-units

## Error Codes

- `ERR-FORBIDDEN-SPELL (u100)`: Unauthorized access
- `ERR-ESSENCE-BOUND (u101)`: Essence already bound
- `ERR-ESSENCE-UNBOUND (u102)`: No essence found/not staked
- `ERR-INVALID-ENCHANTMENT (u103)`: Invalid parameter or operation
- `ERR-ESSENCE-DEPLETED (u104)`: Insufficient balance
- `ERR-INVALID-SIGIL (u105)`: Invalid principal address
- `ERR-REALM-SEALED (u106)`: Protocol is paused
- `ERR-INVALID-DECREE (u107)`: Invalid decree
- `ERR-DECREE-EXPIRED (u108)`: Voting period ended
- `ERR-DECREE-SEALED (u109)`: Already voted on decree
- `ERR-MIN-DELIBERATION (u110)`: Deliberation time too short

## Security Features

- Multi-signature administrative control through archmage system
- Emergency pause mechanism via realm sealing
- Voting power based on economic stake
- Time-locked governance with minimum deliberation periods
- Standard principal validation on all transfers
- Protected minting restricted to authorized entities

## Initialization

Upon deployment, the contract:
1. Mints 1,000,000 essence tokens to the Grand Archmage
2. Authorizes the deployer as Grand Archmage
3. Sets default governance parameters

## Usage Examples

### Staking Tokens
```clarity
(contract-call? .mystichaven channel-crystals u1000000)
```

### Harvesting Rewards
```clarity
(contract-call? .mystichaven harvest-mana)
```

### Creating Governance Proposal
```clarity
(contract-call? .mystichaven proclaim-decree 
  "Protocol Upgrade" 
  "Proposal to upgrade the mana generation rate" 
  u2880
  .upgrade-contract
  "execute-upgrade")
```

### Voting on Proposal
```clarity
(contract-call? .mystichaven attest-decree u1 true)
```

## Development

This contract is written in Clarity for the Stacks blockchain. Ensure you have the Clarity development environment set up for testing and deployment.