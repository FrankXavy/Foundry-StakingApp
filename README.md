# Fixed-Amount ERC20 Staking Protocol

A professional-grade, security-focused staking application built with Solidity and the Foundry development framework. This protocol enables users to stake a fixed amount of ERC20 tokens and earn programmatic Ether (ETH) rewards over time.

## Overview

This project demonstrates an industry-standard implementation of a staking vault featuring:

- **Interface-Driven Design**: Clean separation of concerns with `IStakingApp.sol`
- **Custom Error Handling**: Gas-efficient revert messages instead of require strings
- **Reentrancy Protection**: CEI (Checks-Effects-Interactions) pattern throughout
- **Immutable Variables**: Optimized storage for gas efficiency
- **Full NatSpec Documentation**: Auditor-ready code comments

## Architecture

### Smart Contracts

| Contract | Description |
|----------|-------------|
| [StakingApp.sol](src/StakingApp.sol) | Core vault logic handling deposits, withdrawals, and reward calculations |
| [IStakingApp.sol](src/IStakingApp.sol) | Interface defining the protocol standard, events, and custom errors |
| [StakingToken.sol](src/StakingToken.sol) | Standard ERC20 implementation for staking principal |

### Security Design

- **ReentrancyGuard**: Inherits OpenZeppelin's reentrancy protection
- **Access Control**: Ownable pattern for administrative functions
- **CEI Pattern**: State updates precede external calls to prevent exploitation
- **Fixed-Stake Requirement**: Ensures pool stability with exact token deposits

## Technical Stack

- **Framework**: Foundry (Forge, Cast, Anvil)
- **Language**: Solidity 0.8.24
- **Libraries**: OpenZeppelin Contracts (ERC20, Ownable, ReentrancyGuard)

## Testing

Comprehensive unit test suite covering 100% of core logic.

### Run Tests

```bash
# Run all tests
forge test

# Run with gas report
forge test --gas-report

# Run specific test with verbose trace
forge test --match-test testIncorrectAmountShouldRevert -vvvv
```

### Coverage Areas

- **Deposit Logic**: Validates exact amounts, prevents double-staking
- **Reward Calculation**: Mathematical accuracy across multiple periods
- **Security Reverts**: Custom errors for unauthorized access
- **Withdrawals**: Verifies principal + rewards in single transaction

## Getting Started

```bash
# Clone the repository
git clone <your-repo-link>
cd staking-app

# Install dependencies
forge install

# Build the project
forge build

# Deploy locally
anvil
forge script script/DeployStaking.s.sol --rpc-url http://127.0.0.1:8545 --broadcast
```

## Project Structure

```
staking-app/
├── src/
│   ├── StakingApp.sol      # Core staking vault
│   ├── IStakingApp.sol     # Interface
│   └── StakingToken.sol    # ERC20 token
├── test/
│   ├── StakingAppTest.t.sol
│   └── StakingTokenTest.t.sol
├── script/
│   └── DeployStaking.s.sol
└── foundry.toml
```

## License

MIT License