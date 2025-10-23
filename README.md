# 🌱 Local Carbon Credit Marketplace

A decentralized marketplace for generating, verifying, and trading carbon credits from local environmental projects built on Stacks blockchain.

## 🌟 Features

- 🏭 **Project Registration**: Register local environmental projects (tree planting, renewable energy, etc.)
- ✅ **Verification System**: Verified third-party validation of environmental projects
- 🪙 **Credit Minting**: Generate verifiable carbon credits from completed projects
- 🛒 **P2P Marketplace**: Direct peer-to-peer trading of carbon credits
- 🔒 **Carbon Credit Staking**: Stake credits to earn rewards and support long-term sustainability
- 🔥 **Credit Retirement**: Permanently retire credits to offset carbon footprint
- 📊 **Analytics**: Track project stats and user portfolios

## 🚀 Quick Start

### Prerequisites
- [Clarinet](https://github.com/hirosystems/clarinet) installed
- [Node.js](https://nodejs.org/) for testing

### Installation

```bash
git clone https://github.com/jamesakon/Local-Carbon-Credit-Marketplace
cd Local-Carbon-Credit-Marketplace
npm install
```

### Testing

```bash
npm run test
```

### Deployment

```bash
clarinet integrate
```

## 📖 Usage Guide

### 1. Register a Project 🌳

```clarity
(contract-call? .Carboncredit register-project 
  u"Urban Tree Planting Initiative"
  u"Planting 1000 trees in downtown area to improve air quality"
  u"Downtown Seattle, WA"
  u"Reforestation"
  u1000)
```

### 2. Verify Project ✅

Only verified verifiers can approve projects:

```clarity
(contract-call? .Carboncredit verify-project u1)
```

### 3. Mint Carbon Credits 🪙

Project owners can mint credits after verification:

```clarity
(contract-call? .Carboncredit mint-credits u1 u100)
```

### 4. Create Marketplace Listing 🏪

List credits for sale (price in microSTX per credit):

```clarity
(contract-call? .Carboncredit create-listing u1 u50 u1000000)
```

### 5. Buy Credits 💰

Purchase credits from marketplace:

```clarity
(contract-call? .Carboncredit buy-credits u1 u10)
```

### 6. Stake Credits 🔒

Stake credits to earn rewards:

```clarity
(contract-call? .CarbonStaking stake-credits u1 u100)
```

### 7. Claim Staking Rewards 💰

Claim accumulated staking rewards:

```clarity
(contract-call? .CarbonStaking claim-rewards u1)
```

### 8. Compound Staking Rewards 📈

Reinvest rewards back into staking:

```clarity
(contract-call? .CarbonStaking compound-rewards u1)
```

### 9. Unstake Credits 🔓

Withdraw staked credits after lock period:

```clarity
(contract-call? .CarbonStaking unstake-credits u1 u50)
```

### 10. Retire Credits 🔥

Permanently retire credits to offset emissions:

```clarity
(contract-call? .Carboncredit retire-credits u1 u25)
```

## 🔍 Read-Only Functions

### Project Information
- `get-project(project-id)` - Get project details
- `get-project-stats(project-id)` - Get project statistics
- `get-total-projects()` - Total number of registered projects

### Credit Information
- `get-project-credits(project-id, owner)` - Get user's credits for specific project
- `get-balance(account)` - Get total carbon credit balance
- `get-total-supply()` - Total carbon credits in circulation

### Marketplace
- `get-listing(listing-id)` - Get marketplace listing details
- `get-total-listings()` - Total number of listings created

### User Portfolio
- `get-user-portfolio(user)` - Get user's complete portfolio

### Staking Pools
- `get-pool-info(pool-id)` - Get staking pool details
- `get-pool-stats(pool-id)` - Get pool statistics and metrics
- `get-user-position(pool-id, user)` - Get user's position in specific pool
- `get-user-stats(pool-id, user)` - Get comprehensive user staking stats
- `calculate-pending-rewards(pool-id, user)` - Calculate pending reward amount
- `get-total-pools()` - Get total number of staking pools

## 🏗️ Smart Contract Architecture

### Core Components

1. **Projects**: Environmental initiatives that generate carbon credits
2. **Verifiers**: Trusted third parties who validate projects
3. **Credits**: Fungible tokens representing verified carbon offsets
4. **Marketplace**: P2P trading platform for credit exchange
5. **Staking Pools**: Time-locked reward pools for long-term credit holders
6. **Retirement**: Permanent burning of credits for offset claims

### Token Standard

Implements SIP-010 fungible token standard for seamless integration with Stacks ecosystem.

## 🔐 Security Features

- Owner-only functions for critical operations
- Verification requirement before credit minting
- Balance checks to prevent overselling
- Anti-self-trading protection
- Immutable project verification records

## 🌍 Environmental Impact

Each carbon credit represents one metric ton of CO2 equivalent removed or prevented from entering the atmosphere through verified local environmental projects.

## 📈 Project Types Supported

- 🌲 Reforestation and afforestation
- ⚡ Renewable energy installations
- 🏢 Energy efficiency improvements
- 🌾 Sustainable agriculture practices
- 💧 Water conservation projects
- ♻️ Waste reduction initiatives

## 🤝 Contributing

1. Fork the repository
2. Create a feature branch
3. Write tests for new functionality
4. Ensure all tests pass
5. Submit a pull request

## 📄 License

MIT License - see LICENSE file for details

## 🔗 Links

- [Stacks Blockchain](https://stacks.org)
- [Clarinet Documentation](https://docs.hiro.so/clarinet)
- [Carbon Credit Standards](https://verra.org)
