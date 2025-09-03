# BitCapital Pro 🟠

## Bitcoin-Native Lending Protocol on Stacks

BitCapital Pro is a sophisticated Bitcoin-native lending protocol built on Stacks that enables users to unlock liquidity from their Bitcoin holdings while maintaining custody and exposure to Bitcoin's price appreciation.

![License](https://img.shields.io/badge/license-MIT-blue.svg)
![Clarity](https://img.shields.io/badge/clarity-v3-orange.svg)
![Version](https://img.shields.io/badge/version-1.0.0-green.svg)

## 🚀 Overview

BitCapital Pro leverages the security and finality of the Bitcoin blockchain through Stacks' unique Proof-of-Transfer consensus mechanism to create a trustless lending environment. The protocol combines institutional-grade risk management with decentralized governance.

### Key Features

- **🔗 Bitcoin-Collateralized Lending** - Native BTC and STX collateral support
- **⚡ Adaptive Risk Engine** - Dynamic collateral ratios based on market volatility  
- **🛡️ Automated Liquidation Protection** - Smart contract-enforced position management
- **📊 Transparent Interest Rates** - Algorithm-driven fair pricing mechanisms
- **🌐 Cross-Chain Asset Support** - Extensible framework for Bitcoin ecosystem tokens

## 📋 Table of Contents

- [Architecture](#architecture)
- [Protocol Parameters](#protocol-parameters)
- [Smart Contract Functions](#smart-contract-functions)
- [Installation](#installation)
- [Development Setup](#development-setup)
- [Testing](#testing)
- [Deployment](#deployment)
- [Usage Examples](#usage-examples)
- [Security](#security)
- [Contributing](#contributing)
- [License](#license)

## 🏗️ Architecture

### Core Components

```
┌─────────────────┐    ┌─────────────────┐    ┌─────────────────┐
│   Price Oracle  │    │  Loan Manager   │    │ Risk Assessment │
│                 │    │                 │    │                 │
│ • Asset Prices  │◄──►│ • Create Loans  │◄──►│ • Collateral    │
│ • Price Updates │    │ • Repay Loans   │    │   Ratios        │
│ • Last Updated  │    │ • Liquidations  │    │ • Health Checks │
└─────────────────┘    └─────────────────┘    └─────────────────┘
         │                       │                       │
         └───────────────────────┼───────────────────────┘
                                 │
                    ┌─────────────────┐
                    │ Protocol State  │
                    │                 │
                    │ • TVL Tracking  │
                    │ • User Loans    │
                    │ • Configuration │
                    └─────────────────┘
```

### Data Structures

#### Loan Structure

```clarity
{
  borrower: principal,
  collateral-asset: (string-ascii 3),
  collateral-amount: uint,
  loan-amount: uint,
  interest-rate: uint,
  creation-height: uint,
  last-update-height: uint,
  status: (string-ascii 10)
}
```

#### Asset Price Structure

```clarity
{
  price: uint,
  last-updated: uint
}
```

## ⚙️ Protocol Parameters

| Parameter | Default Value | Description |
|-----------|---------------|-------------|
| **Minimum Collateral Ratio** | 150% | Minimum collateralization required for new loans |
| **Liquidation Threshold** | 125% | Collateral ratio below which loans can be liquidated |
| **Base Interest Rate** | 5% | Annual base interest rate for loans |
| **Supported Assets** | BTC, STX | Currently supported collateral assets |
| **Max Loans per User** | 20 | Maximum number of active loans per user |

## 📋 Smart Contract Functions

### Administrative Functions

#### `initialize-protocol()`

Initializes the protocol (owner only).

- **Access**: Contract owner only
- **Returns**: `(response bool uint)`

#### `update-asset-price(asset, price)`

Updates the price of a supported asset.

- **Parameters**:
  - `asset`: Asset symbol (string-ascii 3)
  - `price`: New price in USD (uint)
- **Access**: Contract owner only
- **Returns**: `(response bool uint)`

#### `set-collateral-ratio(new-ratio)`

Updates the minimum collateral ratio.

- **Parameters**:
  - `new-ratio`: New ratio percentage (uint, minimum 110%)
- **Access**: Contract owner only
- **Returns**: `(response bool uint)`

#### `set-liquidation-threshold(new-threshold)`

Updates the liquidation threshold.

- **Parameters**:
  - `new-threshold`: New threshold percentage (uint, minimum 105%)
- **Access**: Contract owner only
- **Returns**: `(response bool uint)`

### Core Lending Functions

#### `create-loan(collateral-asset, collateral-amount, loan-amount)`

Creates a new loan with specified collateral.

- **Parameters**:
  - `collateral-asset`: Asset type ("BTC" or "STX")
  - `collateral-amount`: Amount of collateral (uint)
  - `loan-amount`: Desired loan amount (uint)
- **Returns**: `(response uint uint)` - Loan ID on success
- **Validation**:
  - Protocol must be initialized
  - Asset must be supported
  - Amounts must be positive
  - Collateral ratio must meet minimum requirement

#### `repay-loan(loan-id)`

Repays a loan and releases collateral.

- **Parameters**:
  - `loan-id`: ID of the loan to repay (uint)
- **Returns**: `(response uint uint)` - Total repayment amount
- **Validation**:
  - Loan must exist and be active
  - Only borrower can repay
  - Calculates accrued interest

#### `liquidate-loan(loan-id)`

Liquidates an undercollateralized loan.

- **Parameters**:
  - `loan-id`: ID of the loan to liquidate (uint)
- **Returns**: `(response bool uint)`
- **Validation**:
  - Loan must exist and be active
  - Collateral ratio must be below liquidation threshold
  - Anyone can trigger liquidation

### Read-Only Functions

#### `get-loan(loan-id)`

Retrieves loan details.

- **Parameters**: `loan-id` (uint)
- **Returns**: `(optional loan-data)`

#### `get-user-loans(user)`

Gets all loan IDs for a user.

- **Parameters**: `user` (principal)
- **Returns**: `(optional {loan-ids: (list 20 uint)})`

#### `get-asset-price(asset)`

Gets current price of an asset.

- **Parameters**: `asset` (string-ascii 3)
- **Returns**: `(optional price-data)`

#### `get-protocol-stats()`

Returns protocol statistics.

- **Returns**: Statistics object with TVL, loan count, and parameters

#### `get-loan-health(loan-id)`

Calculates current collateral ratio for a loan.

- **Parameters**: `loan-id` (uint)
- **Returns**: `(response uint uint)` - Collateral ratio percentage

#### `get-supported-assets()`

Returns list of supported assets.

- **Returns**: `(list 2 (string-ascii 3))`

## 🛠️ Installation

### Prerequisites

- [Node.js](https://nodejs.org/) (v18 or higher)
- [Clarinet](https://github.com/hirosystems/clarinet) (v2.0 or higher)
- [Git](https://git-scm.com/)

### Quick Start

```bash
# Clone the repository
git clone https://github.com/daveifiok/bitcapital-pro.git
cd bitcapital-pro

# Install dependencies
npm install

# Check contract syntax
clarinet check

# Run tests
npm test
```

## 🔧 Development Setup

### Project Structure

```
bitcapital-pro/
├── contracts/
│   └── bitcapital-pro.clar    # Main smart contract
├── tests/
│   └── bitcapital-pro.test.ts # Test suite
├── settings/
│   ├── Devnet.toml            # Devnet configuration
│   ├── Testnet.toml           # Testnet configuration
│   └── Mainnet.toml           # Mainnet configuration
├── Clarinet.toml              # Project configuration
├── package.json               # Node.js dependencies
└── README.md                  # This file
```

### Development Commands

```bash
# Format code
clarinet fmt

# Check contract validity
clarinet check

# Run in console mode
clarinet console

# Start local devnet
clarinet integrate

# Run tests with coverage
npm run test:report

# Watch mode for tests
npm run test:watch
```

## 🧪 Testing

The project uses Vitest with Clarinet SDK for comprehensive testing.

### Running Tests

```bash
# Run all tests
npm test

# Run tests with coverage report
npm run test:report

# Run tests in watch mode
npm run test:watch
```

### Test Categories

- **Unit Tests**: Individual function testing
- **Integration Tests**: End-to-end workflow testing
- **Edge Cases**: Boundary condition testing
- **Security Tests**: Attack vector validation

### Example Test

```typescript
describe("BitCapital Pro Lending", () => {
  it("should create a loan with valid collateral", () => {
    // Setup: Initialize protocol and set asset price
    simnet.callPublicFn("bitcapital-pro", "initialize-protocol", [], deployer);
    simnet.callPublicFn("bitcapital-pro", "update-asset-price", 
      [Cl.stringAscii("BTC"), Cl.uint(50000)], deployer);
    
    // Test: Create loan
    const result = simnet.callPublicFn("bitcapital-pro", "create-loan",
      [Cl.stringAscii("BTC"), Cl.uint(1000), Cl.uint(300)], wallet1);
    
    // Assert: Loan created successfully
    expect(result.result).toBeOk(Cl.uint(1));
  });
});
```

## 🚀 Deployment

### Testnet Deployment

```bash
# Deploy to testnet
clarinet deployments generate --testnet

# Apply deployment
clarinet deployments apply --testnet
```

### Mainnet Deployment

```bash
# Generate mainnet deployment plan
clarinet deployments generate --mainnet

# Review deployment plan thoroughly
cat deployments/default.mainnet-plan.yaml

# Apply to mainnet (requires funded deployer account)
clarinet deployments apply --mainnet
```

### Post-Deployment Setup

1. **Initialize Protocol**

   ```clarity
   (contract-call? .bitcapital-pro initialize-protocol)
   ```

2. **Set Initial Asset Prices**

   ```clarity
   (contract-call? .bitcapital-pro update-asset-price "BTC" u50000)
   (contract-call? .bitcapital-pro update-asset-price "STX" u1500)
   ```

3. **Configure Risk Parameters** (if needed)

   ```clarity
   (contract-call? .bitcapital-pro set-collateral-ratio u160)
   (contract-call? .bitcapital-pro set-liquidation-threshold u130)
   ```

## 📖 Usage Examples

### Creating a Loan

```clarity
;; Create a loan with 1 BTC collateral for 30,000 USD
(contract-call? .bitcapital-pro create-loan "BTC" u100000000 u30000)
```

### Checking Loan Health

```clarity
;; Check collateral ratio for loan #1
(contract-call? .bitcapital-pro get-loan-health u1)
```

### Repaying a Loan

```clarity
;; Repay loan #1
(contract-call? .bitcapital-pro repay-loan u1)
```

### Liquidating an Unhealthy Loan

```clarity
;; Liquidate loan #1 if undercollateralized
(contract-call? .bitcapital-pro liquidate-loan u1)
```

## 🔐 Security

### Security Features

- **Ownership Controls**: Critical functions restricted to contract owner
- **Input Validation**: Comprehensive parameter validation
- **Collateral Checks**: Automatic collateralization verification
- **Liquidation Protection**: Automated liquidation triggers
- **Interest Calculation**: Precise block-based interest accrual

### Error Codes

| Code | Error | Description |
|------|-------|-------------|
| 100 | `ERR_NOT_AUTHORIZED` | Unauthorized access attempt |
| 101 | `ERR_INSUFFICIENT_COLLATERAL` | Collateral below minimum ratio |
| 102 | `ERR_INVALID_AMOUNT` | Invalid amount parameter |
| 103 | `ERR_ALREADY_INITIALIZED` | Protocol already initialized |
| 104 | `ERR_NOT_INITIALIZED` | Protocol not yet initialized |
| 105 | `ERR_LOAN_NOT_FOUND` | Loan ID does not exist |
| 106 | `ERR_LOAN_NOT_ACTIVE` | Loan is not in active status |
| 107 | `ERR_INVALID_LOAN_ID` | Invalid loan ID format |
| 108 | `ERR_INVALID_PRICE` | Invalid asset price |
| 109 | `ERR_UNSUPPORTED_ASSET` | Asset not supported |
| 110 | `ERR_LIQUIDATION_REQUIRED` | Liquidation threshold not met |

### Audit Recommendations

- Regular price oracle updates
- Monitoring of collateral ratios
- Automated liquidation bots
- Multi-signature wallet for owner functions
- Time-locked upgrades for critical parameters

## 🤝 Contributing

We welcome contributions to BitCapital Pro! Please follow these guidelines:

### Development Process

1. **Fork** the repository
2. **Create** a feature branch (`git checkout -b feature/amazing-feature`)
3. **Write** tests for your changes
4. **Ensure** all tests pass (`npm test`)
5. **Format** your code (`clarinet fmt`)
6. **Commit** your changes (`git commit -m 'Add amazing feature'`)
7. **Push** to the branch (`git push origin feature/amazing-feature`)
8. **Open** a Pull Request

### Code Standards

- Follow Clarity best practices
- Write comprehensive tests
- Document all public functions
- Use clear variable names
- Add comments for complex logic

### Reporting Issues

Please use GitHub Issues for:

- Bug reports
- Feature requests
- Security vulnerabilities (responsibly disclosed)
- Documentation improvements

## 📄 License

This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.

## 🙏 Acknowledgments

- [Stacks Foundation](https://stacks.org/) for the Bitcoin L2 infrastructure
- [Hiro](https://hiro.so/) for Clarinet development tools
- Bitcoin community for inspiring sound money principles
- Early testers and contributors
