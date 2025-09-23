# 🔒 Carbon Credit Staking

## Overview

The Carbon Credit Staking system allows users to lock their carbon credits for specified periods to earn rewards, promoting long-term environmental commitment and creating economic incentives for sustainable behavior.

## Key Features

- ⏰ **Time-locked Staking**: Credits are locked for predetermined periods
- 💰 **Reward Distribution**: Earn rewards proportional to stake size and duration  
- 🔄 **Compounding**: Automatically reinvest rewards to maximize returns
- 🎯 **Multiple Pools**: Different reward rates and lock periods available
- 📊 **Real-time Analytics**: Track performance and pending rewards

## How It Works

### Staking Pools

Each staking pool has the following parameters:
- **Name**: Descriptive identifier for the pool
- **Reward Rate**: Annual percentage return (APR) 
- **Lock Period**: Minimum staking duration in blocks
- **Total Staked**: Combined credits from all participants
- **Rewards Fund**: Available rewards for distribution

### Reward Calculation

Rewards are calculated using the formula:
```
Pending Rewards = (blocks_since_claim * reward_per_block * user_share) / 10000

Where:
- reward_per_block = reward_rate / 144 (assuming ~144 blocks/day)
- user_share = (user_staked * 10000) / total_staked
```

## Step-by-Step Implementation

### 1. Create a Staking Pool (Contract Owner Only)

```clarity
(contract-call? .CarbonStaking create-staking-pool 
  u"Green Future Pool"     ;; Pool name
  u1000                    ;; Reward rate (10% APR)
  u1440                    ;; Lock period (10 days in blocks)
  u10000                   ;; Initial rewards
)
```

### 2. Stake Your Credits

```clarity
(contract-call? .CarbonStaking stake-credits u1 u100)
```

### 3. Monitor Your Position

```clarity
(contract-call? .CarbonStaking get-user-stats u1 'ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM)
```

Returns:
```clarity
{
  amount-staked: u100,
  pending-rewards: u5,
  total-claimed: u0,
  can-unstake: false,
  blocks-until-unlock: u720
}
```

### 4. Claim or Compound Rewards

**Claim rewards to wallet:**
```clarity
(contract-call? .CarbonStaking claim-rewards u1)
```

**Compound rewards (reinvest):**
```clarity
(contract-call? .CarbonStaking compound-rewards u1)
```

### 5. Unstake After Lock Period

```clarity
(contract-call? .CarbonStaking unstake-credits u1 u50)
```

## API Reference

### Public Functions

#### `create-staking-pool`
Creates a new staking pool (owner only)
- **Parameters**: name, reward-rate, lock-period, initial-rewards
- **Returns**: pool-id

#### `stake-credits`  
Stakes carbon credits in a specific pool
- **Parameters**: pool-id, amount
- **Returns**: staked amount

#### `claim-rewards`
Claims pending rewards to user's wallet
- **Parameters**: pool-id
- **Returns**: claimed amount

#### `compound-rewards`
Reinvests rewards back into staking position
- **Parameters**: pool-id  
- **Returns**: compounded amount

#### `unstake-credits`
Withdraws staked credits after lock period expires
- **Parameters**: pool-id, amount
- **Returns**: unstaked amount

#### `add-pool-rewards`
Adds more rewards to pool (pool creator only)
- **Parameters**: pool-id, amount
- **Returns**: added amount

#### `toggle-pool-status`
Activates or deactivates a pool (owner only)
- **Parameters**: pool-id
- **Returns**: new status

### Read-Only Functions

#### `get-pool-info`
Returns complete pool information
```clarity
{
  name: "Green Future Pool",
  reward-rate: u1000,
  lock-period: u1440,
  total-staked: u5000,
  active: true,
  created-at: u1000,
  creator: 'ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM
}
```

#### `get-pool-stats`
Returns pool statistics and metrics
```clarity
{
  total-staked: u5000,
  rewards-available: u2500,
  apr: u1000,
  lock-period-blocks: u1440,
  active: true
}
```

#### `get-user-position`
Returns user's raw position data
```clarity
{
  amount-staked: u100,
  stake-timestamp: u1000,
  last-claim-timestamp: u1000,
  total-rewards-claimed: u0
}
```

#### `get-user-stats`
Returns comprehensive user statistics
```clarity
{
  amount-staked: u100,
  pending-rewards: u5,
  total-claimed: u0,
  can-unstake: false,
  blocks-until-unlock: u720
}
```

#### `calculate-pending-rewards`
Calculates pending rewards for a user
- **Parameters**: pool-id, user-principal
- **Returns**: pending reward amount

#### `get-total-user-staked`
Returns total credits staked by user across all pools
- **Parameters**: user-principal
- **Returns**: total staked amount

## Error Codes

- `u200` - `ERR-OWNER-ONLY`: Only contract owner can perform this action
- `u201` - `ERR-POOL-NOT-FOUND`: Staking pool does not exist  
- `u202` - `ERR-INSUFFICIENT-BALANCE`: Not enough credits available
- `u203` - `ERR-INVALID-AMOUNT`: Amount must be greater than zero
- `u204` - `ERR-POSITION-NOT-FOUND`: User has no position in this pool
- `u205` - `ERR-POOL-INACTIVE`: Pool is currently disabled
- `u206` - `ERR-MINIMUM-LOCK-PERIOD`: Credits still locked
- `u207` - `ERR-INVALID-POOL-PARAMS`: Invalid pool parameters

## Best Practices

### For Users

1. **Diversify Stakes**: Spread credits across multiple pools to minimize risk
2. **Monitor Regularly**: Check pending rewards and pool performance frequently  
3. **Compound Early**: Reinvest rewards when amounts justify gas costs
4. **Plan Lock Periods**: Only stake credits you won't need during lock period

### For Pool Creators

1. **Fund Adequately**: Ensure sufficient rewards for expected participation
2. **Balance Parameters**: Set appropriate reward rates vs lock periods
3. **Monitor Health**: Track pool utilization and refill rewards as needed
4. **Communicate**: Keep stakers informed about pool changes or updates

## Integration Examples

### Frontend Integration

```javascript
// Check user's staking positions
const userStats = await stacksApi.callReadOnlyFunction({
  contractAddress: 'ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM',
  contractName: 'CarbonStaking',
  functionName: 'get-user-stats',
  functionArgs: [uintCV(1), principalCV(userAddress)]
})

// Stake credits
const stakeTransaction = await makeContractCall({
  contractAddress: 'ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM',
  contractName: 'CarbonStaking', 
  functionName: 'stake-credits',
  functionArgs: [uintCV(poolId), uintCV(amount)],
  senderKey: privateKey
})
```

### Analytics Queries

```clarity
;; Get total value locked across all pools
(fold + (map get-total-staked-by-pool (list u1 u2 u3 u4 u5)) u0)

;; Calculate pool utilization rates  
(map calculate-pool-utilization (list u1 u2 u3))
```

## Security Considerations

- Staked credits are held by the contract and can only be withdrawn by the original staker
- Pool creators can only add rewards, not withdraw user stakes
- Contract owner can only create pools and toggle status, not access user funds
- All arithmetic operations use safe math to prevent overflow/underflow
- Lock periods are enforced at the blockchain level and cannot be bypassed

## Future Enhancements

- **Dynamic Rewards**: Adjust rates based on total staked amounts
- **Governance Integration**: Allow stakers to vote on environmental initiatives  
- **NFT Rewards**: Issue unique certificates for long-term stakers
- **Cross-chain Staking**: Extend to other blockchain networks
- **Delegation**: Allow users to delegate staking decisions to experts