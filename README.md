# RoboticLabor Smart Contract

RoboticLabor is a synthetic assets smart contract providing industrial automation and robotics workforce exposure on the Stacks blockchain. This contract enables users to register, rent, and manage robotic labor units as tokenized assets.

## Features

- **Fungible Token System**: Native ROBOLAB token for payments and transactions
- **Robot Registry**: Register and manage different types of industrial robots
- **Rental Marketplace**: Rent robotic labor units on an hourly basis
- **Multiple Robot Types**: Support for 5 different industrial robot categories
- **Dynamic Pricing**: Efficiency-based pricing with configurable base rates
- **Ownership Management**: Full control over registered robotic assets
- **Emergency Controls**: Contract pause/resume functionality for security

## Technical Specifications

- **Blockchain**: Stacks
- **Language**: Clarity 2.0
- **Token Standard**: Fungible Token (FT)
- **Token Symbol**: ROBOLAB
- **Token Decimals**: 6
- **Contract Version**: 1.0.0

## Robot Types

The contract supports five categories of industrial robots:

1. **Assembly Robots** (Type 1) - Base Rate: 1,000 ROBOLAB/hour
2. **Welding Robots** (Type 2) - Base Rate: 1,200 ROBOLAB/hour
3. **Packaging Robots** (Type 3) - Base Rate: 800 ROBOLAB/hour
4. **Quality Control Robots** (Type 4) - Base Rate: 1,500 ROBOLAB/hour
5. **Logistics Robots** (Type 5) - Base Rate: 900 ROBOLAB/hour

## Installation

### Prerequisites

- [Clarinet](https://github.com/hirosystems/clarinet) installed
- Node.js and npm (for development tools)

### Setup

1. Clone the repository:
```bash
git clone <repository-url>
cd RoboticLabor
```

2. Navigate to the contract directory:
```bash
cd RoboticLabor_contract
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

### Initialize Contract

```clarity
;; Initialize with 1,000,000 tokens (only contract owner)
(contract-call? .RoboticLabor initialize-contract u1000000000000)
```

### Register a Robot

```clarity
;; Register a welding robot with 120% efficiency
(contract-call? .RoboticLabor register-robot u2 u120)
;; Returns: (ok robot-id)
```

### Rent a Robot

```clarity
;; Rent robot #1 for 8 hours
(contract-call? .RoboticLabor rent-robot u1 u8)
;; Returns: (ok total-cost)
```

### Complete Work and Make Robot Available

```clarity
;; Mark robot work as complete (robot owner only)
(contract-call? .RoboticLabor complete-robot-work u1)
```

### Transfer Tokens

```clarity
;; Transfer 1000 ROBOLAB tokens
(contract-call? .RoboticLabor transfer u1000000000 tx-sender 'SP1234567890ABCDEF none)
```

## Contract Functions Documentation

### Public Functions

#### `initialize-contract (initial-supply uint)`
- **Purpose**: Mint initial token supply to contract owner
- **Access**: Owner only
- **Returns**: `(response bool uint)`

#### `register-robot (robot-type uint) (efficiency-rating uint)`
- **Purpose**: Register a new robotic labor unit
- **Parameters**:
  - `robot-type`: Robot category (1-5)
  - `efficiency-rating`: Efficiency percentage (50-200)
- **Returns**: `(response uint uint)`

#### `rent-robot (robot-id uint) (hours uint)`
- **Purpose**: Rent a robot for specified hours
- **Parameters**:
  - `robot-id`: ID of robot to rent
  - `hours`: Number of hours to rent
- **Returns**: `(response uint uint)`

#### `complete-robot-work (robot-id uint)`
- **Purpose**: Mark robot work as complete and make available
- **Access**: Robot owner only
- **Returns**: `(response bool uint)`

#### `deactivate-robot (robot-id uint)`
- **Purpose**: Permanently deactivate a robot
- **Access**: Robot owner only
- **Returns**: `(response bool uint)`

#### `pause-contract` / `resume-contract`
- **Purpose**: Emergency pause/resume contract operations
- **Access**: Owner only
- **Returns**: `(response bool uint)`

### Read-Only Functions

#### Token Information
- `get-name`: Get token name
- `get-symbol`: Get token symbol
- `get-decimals`: Get token decimals
- `get-balance (who principal)`: Get user token balance
- `get-total-supply`: Get total token supply

#### Robot Information
- `get-robot-info (robot-id uint)`: Get complete robot data
- `get-robot-availability (robot-id uint)`: Check if robot is available
- `get-user-robot-count (user principal)`: Get user's robot count
- `get-total-robots`: Get total registered robots
- `calculate-rental-cost (robot-id uint) (hours uint)`: Calculate rental cost
- `get-robot-type-base-rate (robot-type uint)`: Get base rate for robot type

## Deployment Guide

### Local Development (Clarinet)

1. **Start local blockchain**:
```bash
clarinet integrate
```

2. **Deploy to local network**:
```bash
clarinet deploy --devnet
```

### Testnet Deployment

1. **Configure testnet settings** in `settings/Testnet.toml`
2. **Deploy to testnet**:
```bash
clarinet deploy --testnet
```

### Mainnet Deployment

1. **Configure mainnet settings** in `settings/Mainnet.toml`
2. **Deploy to mainnet**:
```bash
clarinet deploy --mainnet
```

## Error Codes

- `u100`: Owner-only operation
- `u101`: Not token owner
- `u102`: Insufficient balance
- `u103`: Invalid amount
- `u104`: Robot not found
- `u105`: Robot not available
- `u106`: Invalid robot type

## Security Notes

### Access Controls
- Contract owner has exclusive access to initialization and emergency functions
- Robot owners have exclusive control over their registered robots
- Token transfers require sender authorization

### Safety Features
- **Contract Pause**: Emergency pause mechanism for security incidents
- **Input Validation**: All parameters are validated before processing
- **Balance Checks**: Ensures sufficient funds before token transfers
- **Robot State Management**: Prevents double-spending of robot time

### Efficiency Constraints
- Efficiency ratings must be between 50% and 200%
- Robot types are restricted to predefined categories (1-5)
- All amounts must be positive integers

### Recommendations
- Regularly monitor robot availability and usage patterns
- Implement proper key management for contract owner operations
- Consider implementing additional governance mechanisms for parameter updates
- Monitor for unusual rental patterns that might indicate exploitation

## License

This project is licensed under the MIT License - see the LICENSE file for details.

## Contributing

1. Fork the repository
2. Create a feature branch
3. Make your changes
4. Add tests for new functionality
5. Submit a pull request

## Support

For questions and support, please open an issue in the repository or contact the development team.