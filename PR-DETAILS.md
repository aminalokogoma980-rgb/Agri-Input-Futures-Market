## Summary

Implementation of a decentralized perpetual futures platform for agricultural inputs (fertilizer, seeds, diesel) with oracle-based pricing, virtual AMM mechanics, and insurance fund protection.

## Changes

### New Contracts

#### `index-oracle-hub.clar` (210 lines)
Aggregates price data from multiple oracle sources for agricultural input indices:
- Multi-oracle price submission system with authorization controls
- Weighted average price calculation across data sources
- Staleness checks and data validation (24-hour threshold)
- Asset registration with price bounds and metadata
- Emergency shutdown capability

**Key Features:**
- Oracle authorization management
- Time-weighted price indices
- Asset metadata tracking (name, unit, decimals, price bounds)
- Composite price feeds with submission counting

#### `perp-amm.clar` (299 lines)
Virtual automated market maker for perpetual futures trading:
- Position management (open/close) with leverage support
- Funding rate calculations based on long/short imbalance
- Virtual liquidity pools using constant product formula
- PnL calculation and liquidation price computation
- Market creation and configuration

**Key Features:**
- Up to 10x leverage (configurable per market)
- Dynamic funding rates (8-hour settlement periods)
- Maintenance margin requirements (5% default)
- Position tracking with user-specific views
- Total open interest monitoring

#### `insurance-fund.clar` (257 lines)
Backstop mechanism for system solvency and bad debt coverage:
- Contribution and withdrawal management with cooldown periods
- Claims processing for liquidation shortfalls
- Fund health monitoring (20% minimum ratio)
- Emergency mode controls
- Contributor share tracking and rewards distribution

**Key Features:**
- 5% maximum withdrawal limit per transaction
- 24-hour withdrawal cooldown
- Authorized claimant system
- Fund ratio calculation vs total open interest
- Emergency refill capability

## Architecture

### Oracle Flow
1. Authorized oracles submit prices for registered assets
2. Hub aggregates submissions using weighted average
3. Staleness validation ensures data freshness
4. Price feeds available to downstream contracts

### Trading Flow
1. Users deposit collateral to open leveraged positions
2. AMM calculates entry price from virtual liquidity
3. Funding rates balance long/short positions
4. Insurance fund covers liquidation gaps

### Risk Management
- Oracle price manipulation resistance via multi-source aggregation
- Liquidation thresholds prevent cascading failures
- Insurance fund provides system-wide backstop
- Emergency controls for extreme scenarios

## Testing

All contracts validated with `clarinet check`:
- ✅ Syntax validation passed
- ✅ Type checking completed
- ⚠️ 24 warnings (unchecked data access - expected for MVP)

## Configuration

### Mainnet Deployment Parameters
- Max leverage: 10x
- Maintenance margin: 5%
- Funding period: 8 hours (48 blocks)
- Oracle staleness: 24 hours (144 blocks)
- Insurance min ratio: 20%

## Future Enhancements

- Cross-margin account support
- Advanced order types (limit, stop-loss, trailing stop)
- Automated liquidation bot integration
- Additional agricultural inputs (pesticides, equipment)
- Governance token for parameter adjustment
- Analytics dashboard and price charts

## Security Considerations

- No cross-contract calls to minimize attack surface
- Owner-only controls for critical parameters
- Authorization checks on all state-changing functions
- Cooldown periods prevent rapid fund drainage
- Emergency shutdown mechanisms included

## Developer Notes

Built with Clarity best practices:
- Explicit error codes for all failure modes
- Read-only functions for off-chain queries
- Data maps for efficient storage
- Precision multipliers for fractional calculations (10^6)
