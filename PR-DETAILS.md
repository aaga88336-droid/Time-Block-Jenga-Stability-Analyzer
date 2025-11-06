## Overview

This PR introduces two comprehensive smart contracts for the Time-Block-Jenga-Stability-Analyzer system on the Stacks blockchain. The contracts provide a gamified approach to analyzing and improving schedule management by tracking context switches and rewarding intentional buffer maintenance.

## Changes

### New Contracts

#### 1. **context-switch-turbulence-meter.clar** (301 lines)

A comprehensive contract that tracks and analyzes productivity disruptions caused by context switches.

**Key Features:**
- Records context switches with severity levels (1-4) and duration tracking
- Calculates turbulence impact based on frequency and severity
- Provides stability ratings (1-5 scale) based on cumulative turbulence
- Tracks recovery metrics and patterns
- Offers risk level categorization (stable, moderate, high, critical)
- Supports turbulence decay mechanics for schedule recovery

**Public Functions:**
- `record-context-switch` - Log interruptions with severity and duration
- `mark-switch-recovered` - Track successful recovery from interruptions
- `apply-turbulence-decay` - Apply recovery over time

**Read-Only Functions:**
- `get-turbulence-score` - Retrieve user's current turbulence level
- `get-stability-rating-for-user` - Get stability rating (1-5)
- `get-user-statistics` - Complete user metrics
- `calculate-risk-level` - Risk categorization
- `get-recovery-percentage` - Recovery success rate

#### 2. **buffer-bravery-index.clar** (407 lines)

A gamification contract that rewards users for maintaining intentional gaps in their schedules.

**Key Features:**
- Creates buffer zones with different size categories (tiny to x-large)
- Calculates bravery scores with category-based multipliers (1x to 8x)
- Tracks buffer maintenance and violation rates
- Implements consistency streak bonuses
- Provides bravery rank system (novice to legendary)
- Monitors longest buffer achievements

**Public Functions:**
- `create-buffer` - Establish new buffer zones with duration
- `mark-buffer-violated` - Record when buffers are compromised
- `complete-buffer` - Successfully maintain buffer and earn bonus
- `award-consistency-bonus` - Reward streak maintenance

**Read-Only Functions:**
- `get-bravery-score` - Current bravery score
- `get-user-buffer-stats` - Complete buffer statistics
- `get-maintenance-rate` - Success rate percentage
- `calculate-bravery-rank` - Rank classification
- `get-consistency-streak` - Current streak count

## Technical Implementation

### Design Patterns
- **Data Maps**: Efficient storage for user-specific data and indexed records
- **Private Helpers**: Reusable calculation functions for turbulence and bravery
- **Default Values**: Graceful handling of new users with default statistics
- **Error Handling**: Comprehensive error codes and validation

### Thresholds & Constants
- Turbulence thresholds: 100 (stable), 250 (moderate), 500 (high), 1000 (critical)
- Buffer categories: 5, 15, 30, 60, 120 blocks
- Bravery multipliers: 1x, 2x, 3x, 5x, 8x

### Data Structures
Both contracts maintain:
- Per-user statistics and counters
- Individual event records with full metadata
- Global aggregate statistics
- Time-based tracking mechanisms

## Testing

Contracts pass `clarinet check` with only standard warnings for unchecked input parameters (which are validated within the functions).

```
✔ 2 contracts checked
! 3 warnings detected
```

## Contract Statistics

- **Total Lines**: 708 lines of Clarity code
- **Public Functions**: 7 (combined)
- **Read-Only Functions**: 17 (combined)
- **Private Helper Functions**: 5 (combined)
- **Data Maps**: 10 (combined)

## Use Cases

1. **Personal Productivity Tracking**: Monitor individual context switch patterns
2. **Schedule Optimization**: Data-driven insights for better time management
3. **Team Analytics**: Compare stability metrics across team members
4. **Gamified Time Management**: Reward systems for maintaining healthy work patterns
5. **Research**: Study patterns in schedule fragmentation and recovery

## Dependencies

- Stacks Blockchain
- Clarity Language
- No cross-contract dependencies
- No trait implementations

## Future Enhancements

Potential additions in future iterations:
- NFT achievements for milestone completion
- Social features for sharing bravery ranks
- Advanced analytics and trend predictions
- Integration with calendar systems
- Reward token mechanisms

## Notes

- Contracts are self-contained with no external dependencies
- All validation is performed within public functions
- Time tracking uses Stacks block height for deterministic behavior
- Designed for extensibility with additional features
