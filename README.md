# Agri-Input Futures Market

A decentralized perpetual futures trading platform for agricultural inputs including fertilizer, seeds, and diesel, powered by oracle-priced indices on the Stacks blockchain.

## Overview

The Agri-Input Futures Market provides farmers, suppliers, and traders with a transparent, decentralized platform to hedge against price volatility in critical agricultural inputs. By leveraging blockchain technology and oracle price feeds, this system enables perpetual futures contracts with real-time pricing and automated settlement mechanisms.

## System Architecture

### Core Components

#### 1. Index Oracle Hub
The `index-oracle-hub` contract serves as the central price feed aggregator, combining data from multiple sources:
- Supplier price submissions
- Public market data feeds
- Weighted average calculations
- Time-weighted price indices
- Data validation and anomaly detection

#### 2. Perpetual AMM (Automated Market Maker)
The `perp-amm` contract implements a virtual AMM model for perpetual futures trading:
- Virtual liquidity pools for each agricultural input
- Dynamic funding rate calculations
- Risk parameter management (leverage limits, margin requirements)
- Position tracking and liquidation mechanisms
- Mark-to-market settlements

#### 3. Insurance Fund
The `insurance-fund` contract acts as a backstop for system solvency:
- Collects trading fees and liquidation penalties
- Covers bad debt from underwater positions
- Implements clawback mechanisms during extreme volatility
- Maintains system-wide collateralization ratios
- Emergency shutdown procedures

## Features

### Trading Features
- **Perpetual Futures**: No expiration dates, continuous trading
- **Multiple Input Types**: Trade fertilizer, seeds, and diesel futures
- **Leverage Trading**: Configurable leverage up to system limits
- **Funding Rates**: Automatic funding rate adjustments to balance long/short positions

### Risk Management
- **Oracle-Based Pricing**: Tamper-resistant price feeds
- **Margin Requirements**: Dynamic margin calculations based on volatility
- **Liquidation Engine**: Automated position liquidations to protect system solvency
- **Insurance Coverage**: Backstop fund for extreme market conditions

### Transparency & Security
- **On-Chain Settlement**: All trades settled on Stacks blockchain
- **Immutable Records**: Complete audit trail of all transactions
- **Decentralized Oracles**: Multiple data sources prevent manipulation
- **Smart Contract Verification**: Open-source, auditable contract code

## Use Cases

### For Farmers
- **Hedge Input Costs**: Lock in future prices for fertilizer, seeds, and diesel
- **Reduce Volatility Risk**: Protect against sudden price spikes
- **Budget Planning**: More predictable input cost forecasting

### For Suppliers
- **Price Risk Management**: Hedge inventory and future commitments
- **Market Making**: Provide liquidity and earn fees
- **Supply Chain Optimization**: Better pricing visibility

### For Traders
- **Speculation**: Trade on agricultural input price movements
- **Arbitrage**: Capitalize on price discrepancies
- **Portfolio Diversification**: Exposure to agricultural commodities

## Technical Specifications

### Blockchain
- **Platform**: Stacks Blockchain
- **Smart Contract Language**: Clarity
- **Settlement**: Bitcoin-anchored finality

### Oracle Design
- **Update Frequency**: Configurable (default: hourly)
- **Data Sources**: Multiple independent providers
- **Aggregation Method**: Median with outlier filtering
- **Staleness Checks**: Automatic validation of data freshness

### AMM Parameters
- **Liquidity Model**: Virtual constant product (x*y=k variant)
- **Funding Rate**: 8-hour settlement periods
- **Max Leverage**: Configurable per asset (default: 10x)
- **Maintenance Margin**: 5% minimum

## Getting Started

### Prerequisites
- Clarinet CLI installed
- Node.js and npm
- Stacks wallet for testnet/mainnet deployment

### Installation

```bash
# Clone the repository
git clone https://github.com/aminalokogoma980-rgb/Agri-Input-Futures-Market.git

# Navigate to project directory
cd Agri-Input-Futures-Market

# Install dependencies
npm install

# Run contract checks
clarinet check
```

### Testing

```bash
# Run all tests
npm test

# Run specific contract tests
clarinet test
```

### Deployment

```bash
# Deploy to devnet
clarinet integrate

# Deploy to testnet (configure settings/Testnet.toml first)
clarinet deploy --testnet

# Deploy to mainnet (configure settings/Mainnet.toml first)
clarinet deploy --mainnet
```

## Contract Interactions

### Index Oracle Hub
```clarity
;; Submit price data (oracle role required)
(contract-call? .index-oracle-hub submit-price "fertilizer" u50000)

;; Get current index price
(contract-call? .index-oracle-hub get-index-price "fertilizer")
```

### Perpetual AMM
```clarity
;; Open a long position
(contract-call? .perp-amm open-position "fertilizer" u10000 u5 true)

;; Close position
(contract-call? .perp-amm close-position "fertilizer" u12345)
```

### Insurance Fund
```clarity
;; Check fund balance
(contract-call? .insurance-fund get-fund-balance)

;; Contribute to insurance fund
(contract-call? .insurance-fund contribute u100000)
```

## Governance

The system includes parameters that can be adjusted by governance:
- Oracle data source management
- Funding rate calculation parameters
- Leverage limits and margin requirements
- Insurance fund allocation rules
- Emergency circuit breakers

## Security Considerations

- **Oracle Manipulation**: Multiple data sources with median aggregation
- **Front-Running**: Time-weighted pricing and batch processing
- **Liquidation Cascades**: Progressive liquidation and circuit breakers
- **Smart Contract Bugs**: Comprehensive testing and formal verification
- **Economic Attacks**: Insurance fund and controlled leverage limits

## Roadmap

### Phase 1: Core Infrastructure (Current)
- ✅ Index oracle hub implementation
- ✅ Perpetual AMM core functionality
- ✅ Insurance fund mechanics

### Phase 2: Enhanced Features
- 🔄 Additional agricultural inputs (pesticides, equipment)
- 🔄 Advanced order types (limit, stop-loss)
- 🔄 Cross-margin accounts

### Phase 3: Ecosystem Growth
- 📋 Mobile application
- 📋 Analytics dashboard
- 📋 Integration with DeFi protocols
- 📋 Institutional trading APIs

## Contributing

We welcome contributions from the community! Please see our contribution guidelines for:
- Code style and standards
- Testing requirements
- Pull request process
- Bug reporting

## License

This project is licensed under the MIT License - see the LICENSE file for details.

## Contact & Support

- **GitHub**: https://github.com/aminalokogoma980-rgb/Agri-Input-Futures-Market
- **Issues**: https://github.com/aminalokogoma980-rgb/Agri-Input-Futures-Market/issues
- **Documentation**: Coming soon

## Disclaimer

This software is provided as-is for educational and research purposes. Trading derivatives involves substantial risk of loss. Users should conduct their own due diligence and consult with financial advisors before engaging in any trading activities.

---

**Built with ❤️ on Stacks Blockchain**
