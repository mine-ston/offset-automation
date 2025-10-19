# Offset Automation

A Stacks blockchain smart contract that enables automated carbon offset purchasing based on user-defined environmental impact triggers. This contract provides a decentralized solution for tracking carbon emissions and automatically purchasing offsets when emission thresholds are reached.

## Overview

Offset Automation allows users to:
- Set customizable emission thresholds that trigger automatic carbon offset purchases
- Track their carbon footprint on-chain
- Maintain a prepaid balance for automated offset purchases
- Configure what percentage of emissions to offset (1-100%)
- View complete transaction history of all offset purchases

## Features

- **Automated Offset Purchasing**: Set triggers that automatically purchase carbon offsets when emission thresholds are met
- **Flexible Configuration**: Customize emission thresholds, auto-purchase settings, and offset percentages
- **Emission Tracking**: Record and track carbon emissions in kilograms of CO2
- **Prepaid Balance System**: Deposit funds in advance for seamless automated purchases
- **Transaction History**: Complete on-chain history of all offset transactions
- **Manual Override**: Purchase offsets manually at any time
- **Global Statistics**: Track total offsets purchased and emissions across all users
- **Cost Calculation**: Transparent pricing model with configurable offset costs

## Technical Specifications

- **Blockchain**: Stacks
- **Language**: Clarity (version 3)
- **Contract Name**: offset-automation
- **Version**: 1.0.0
- **Minimum Offset Amount**: 10,000 kg CO2 (0.01 units)
- **Default Offset Price**: 1,000,000 micro-STX per ton of CO2

### Data Structures

**User Triggers**
- `threshold`: Emission threshold in kg CO2
- `auto-purchase`: Boolean flag for automatic purchases
- `offset-percentage`: Percentage of emissions to offset (1-100)
- `balance`: User's prepaid balance in micro-STX

**User Emissions**
- `total-emissions`: Cumulative emissions in kg CO2
- `last-offset-amount`: Amount of last offset purchase
- `last-offset-block`: Block height of last offset

**Offset History**
- `amount`: Amount of CO2 offset in kg
- `cost`: Cost in micro-STX
- `block-height`: When offset was purchased
- `trigger-type`: "auto" or "manual"

## Installation

### Prerequisites

- [Clarinet](https://github.com/hirosystems/clarinet) installed
- Node.js (v14 or higher)
- Git

### Setup

1. Clone the repository:
```bash
git clone <repository-url>
cd offset-automation
```

2. Navigate to the contract directory:
```bash
cd offset-automation_contract
```

3. Install dependencies:
```bash
npm install
```

4. Check contract syntax:
```bash
clarinet check
```

5. Run tests:
```bash
clarinet test
```

## Usage Examples

### Setting Up Automated Offsets

Configure your trigger to automatically purchase offsets when you emit 1000 kg of CO2, offsetting 100% of emissions:

```clarity
(contract-call? .offset-automation set-trigger u1000 true u100)
```

### Depositing Funds

Add 10 STX to your offset balance:

```clarity
(contract-call? .offset-automation deposit-funds u10000000)
```

### Recording Emissions

Record 250 kg of CO2 emissions (this will trigger automatic purchase if threshold is met):

```clarity
(contract-call? .offset-automation record-emissions u250)
```

### Manual Offset Purchase

Manually purchase offsets for 500 kg of CO2:

```clarity
(contract-call? .offset-automation purchase-offset u500)
```

### Checking Your Configuration

View your current trigger settings:

```clarity
(contract-call? .offset-automation get-user-trigger tx-sender)
```

### Checking Your Emissions

View your emission record:

```clarity
(contract-call? .offset-automation get-user-emissions tx-sender)
```

### Calculating Offset Costs

Calculate the cost to offset 1000 kg of CO2:

```clarity
(contract-call? .offset-automation calculate-offset-cost u1000)
```

### Withdrawing Funds

Withdraw 5 STX from your balance:

```clarity
(contract-call? .offset-automation withdraw-funds u5000000)
```

## Contract Functions Documentation

### Public Functions

#### `set-trigger`
Configure or update your automated offset trigger settings.

**Parameters:**
- `threshold` (uint): Emission threshold in kg CO2
- `auto-purchase` (bool): Enable/disable automatic purchases
- `offset-percentage` (uint): Percentage to offset (1-100)

**Returns:** `(ok true)` on success

**Errors:**
- `err-invalid-amount (u102)`: Invalid percentage or threshold

---

#### `deposit-funds`
Add funds to your offset balance for automated purchases.

**Parameters:**
- `amount` (uint): Amount in micro-STX to deposit

**Returns:** `(ok true)` on success

**Errors:**
- `err-not-found (u101)`: Trigger configuration not found
- `err-invalid-amount (u102)`: Invalid amount

---

#### `record-emissions`
Record carbon emissions and trigger automatic offset purchase if threshold is met.

**Parameters:**
- `amount` (uint): Emissions in kg CO2

**Returns:** `(ok true)` on success

**Errors:**
- `err-invalid-amount (u102)`: Invalid amount
- `err-insufficient-balance (u103)`: Insufficient balance for auto-purchase

---

#### `purchase-offset`
Manually purchase carbon offsets.

**Parameters:**
- `amount-kg` (uint): Amount of CO2 to offset in kg

**Returns:** `(ok amount)` - Amount of CO2 offset

**Errors:**
- `err-not-found (u101)`: Trigger configuration not found
- `err-invalid-amount (u102)`: Amount below minimum or invalid
- `err-insufficient-balance (u103)`: Insufficient balance

---

#### `withdraw-funds`
Withdraw unused funds from your offset balance.

**Parameters:**
- `amount` (uint): Amount in micro-STX to withdraw

**Returns:** `(ok true)` on success

**Errors:**
- `err-not-found (u101)`: Trigger configuration not found
- `err-invalid-amount (u102)`: Invalid amount
- `err-insufficient-balance (u103)`: Insufficient balance

---

#### `set-offset-price`
**Owner only** - Update the price per ton of CO2 offset.

**Parameters:**
- `new-price` (uint): New price in micro-STX per ton

**Returns:** `(ok true)` on success

**Errors:**
- `err-owner-only (u100)`: Only contract owner can call
- `err-invalid-amount (u102)`: Invalid price

### Read-Only Functions

#### `get-user-trigger`
Retrieve a user's trigger configuration.

**Parameters:**
- `user` (principal): User's principal address

**Returns:** `(ok (optional trigger-config))`

---

#### `get-user-emissions`
Retrieve a user's emission record.

**Parameters:**
- `user` (principal): User's principal address

**Returns:** `(ok (optional emissions-record))`

---

#### `get-offset-history`
Retrieve a specific offset transaction from history.

**Parameters:**
- `user` (principal): User's principal address
- `id` (uint): Transaction ID

**Returns:** `(ok (optional transaction-record))`

---

#### `get-user-offset-count`
Get the total number of offset transactions for a user.

**Parameters:**
- `user` (principal): User's principal address

**Returns:** `(ok uint)` - Transaction count

---

#### `calculate-offset-cost`
Calculate the cost to offset a given amount of CO2.

**Parameters:**
- `amount-kg` (uint): Amount in kg CO2

**Returns:** `(ok uint)` - Cost in micro-STX

---

#### `get-offset-price`
Get the current offset price per ton of CO2.

**Returns:** `(ok uint)` - Price in micro-STX per ton

---

#### `get-total-offsets`
Get total offsets purchased across all users.

**Returns:** `(ok uint)` - Total offsets in kg CO2

---

#### `get-total-emissions`
Get total emissions tracked across all users.

**Returns:** `(ok uint)` - Total emissions in kg CO2

---

#### `check-trigger-status`
Check if a user's emissions meet their trigger threshold.

**Parameters:**
- `user` (principal): User's principal address

**Returns:** `(ok bool)` - true if threshold is met

## Deployment Guide

### Deploying to Devnet

1. Start Clarinet console:
```bash
clarinet console
```

2. Deploy the contract:
```clarity
(contract-call? .offset-automation ...)
```

### Deploying to Testnet

1. Configure your testnet settings in `settings/Testnet.toml`

2. Deploy using Clarinet:
```bash
clarinet deployments apply -p testnet
```

### Deploying to Mainnet

1. Review and update `settings/Mainnet.toml` with production values

2. Thoroughly test on testnet before mainnet deployment

3. Deploy to mainnet:
```bash
clarinet deployments apply -p mainnet
```

4. Verify deployment and initialize contract owner settings

## Security Notes

### Access Control
- Contract owner is set at deployment time and cannot be changed
- Only the contract owner can update offset pricing
- Users can only modify their own configurations and balances

### Financial Security
- All STX transfers use secure `stx-transfer?` function
- Balance checks are performed before withdrawals
- Minimum offset amounts prevent dust attacks
- User balances are isolated and tracked per principal

### Data Integrity
- Emissions are reset to zero after offset purchase
- All transactions are recorded in immutable history
- Global statistics are updated atomically
- Percentage validation ensures values stay within 1-100 range

### Best Practices
1. **Test Thoroughly**: Always test on devnet and testnet before mainnet
2. **Monitor Balances**: Regularly check your offset balance to ensure sufficient funds
3. **Verify Triggers**: Confirm your trigger configuration is correct before depositing large amounts
4. **Review History**: Periodically audit your offset transaction history
5. **Set Reasonable Thresholds**: Configure thresholds that match your actual emission patterns
6. **Secure Your Keys**: Protect your private keys that control your principal

### Known Limitations
- Offset purchases cannot be reversed once executed
- Contract owner has control over pricing (consider multi-sig for production)
- No built-in oracle integration for real-world emission data
- Historical records cannot be deleted or modified
- Maximum offset percentage is capped at 100%

### Audit Recommendations
Before production use, consider:
- Professional smart contract audit
- Multi-signature wallet for owner functions
- Emergency pause mechanism
- Oracle integration for verified emission data
- Upgradability pattern for future improvements

## Error Codes

| Code | Constant | Description |
|------|----------|-------------|
| u100 | err-owner-only | Function can only be called by contract owner |
| u101 | err-not-found | Requested data not found |
| u102 | err-invalid-amount | Amount is invalid or below minimum |
| u103 | err-insufficient-balance | Insufficient balance for operation |
| u104 | err-already-exists | Resource already exists |
| u105 | err-trigger-not-met | Trigger conditions not met |
| u106 | err-unauthorized | Unauthorized access attempt |

## Contributing

Contributions are welcome! Please ensure:
1. All tests pass before submitting pull requests
2. Code follows Clarity best practices
3. Documentation is updated for new features
4. Security implications are considered and documented

## License

This project is provided as-is for educational and development purposes. Review and modify according to your needs before production use.

## Support

For issues, questions, or contributions, please open an issue in the repository.

---

**Version**: 1.0.0
**Last Updated**: 2024
**Blockchain**: Stacks
**Language**: Clarity 3
