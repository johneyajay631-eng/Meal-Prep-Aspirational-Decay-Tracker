## Overview

This PR adds two smart contracts that model the inevitable decay of meal prep aspirations using blockchain technology.

## Changes

### Contracts Added

#### `tupperware-ecosystem-drift-analyzer.clar` (343 lines)

A comprehensive tracking system for Tupperware containers and lids that monitors the mysterious drift phenomenon where lids vanish over time.

**Features:**
- Container and lid registration with size/color attributes
- Matching and unmatching container-lid pairs
- Real-time drift coefficient calculation
- Ecosystem health scoring (0-100 scale)
- Historical drift snapshots
- User-level statistics tracking
- Lost lid reporting mechanism

**Key Functions:**
- `register-container` - Register new Tupperware containers
- `register-lid` - Register individual lids
- `match-container-lid` - Pair containers with matching lids
- `unmatch-container-lid` - Separate pairs
- `report-lost-lid` - Mark lids as permanently lost
- `record-drift-snapshot` - Create timestamped drift records
- `get-ecosystem-stats` - Retrieve global system statistics
- `is-ecosystem-healthy` - Check if drift is within acceptable limits

#### `spice-jar-usage-anachronism-detector.clar` (435 lines)

Detects and flags spice jars bought for "one recipe in 2018" that are still waiting for their second use.

**Features:**
- Spice jar registration with purchase year tracking
- Usage history recording with recipe names
- Staleness score calculation based on age and usage frequency
- Anachronism flagging for long-unused jars (2+ years threshold)
- Jar revival tracking for reactivated spices
- Retirement system for permanently unused jars
- Owner-level inventory management
- Comprehensive audit functionality

**Key Functions:**
- `register-spice-jar` - Record new spice purchases (2018-2025)
- `record-usage` - Log each time a spice is used
- `flag-as-anachronistic` - Mark jars meeting anachronism criteria
- `revive-spice-jar` - Reactivate dormant spices
- `retire-spice-jar` - Permanently deactivate jars
- `update-staleness-scores` - Refresh staleness calculations
- `get-staleness-score` - Calculate real-time staleness
- `check-if-anachronistic` - Evaluate anachronism status
- `was-single-use` - Check if jar has only been used once

## Technical Details

### Architecture Decisions

- **No cross-contract dependencies**: Each contract operates independently
- **Block height for timestamps**: Uses Stacks block height (`stacks-block-height`) for temporal tracking
- **Owner-based access control**: Functions enforce caller authorization
- **Comprehensive data modeling**: Maps track containers, lids, jars, usage history, and user statistics

### Data Structures

**Tupperware Contract:**
- `containers` map: Tracks all registered containers with metadata
- `lids` map: Manages lid inventory and matching status
- `user-stats` map: Aggregates per-user statistics
- `drift-history` map: Preserves historical drift snapshots

**Spice Jar Contract:**
- `spice-jars` map: Central registry of all tracked spices
- `usage-history` map: Complete usage timeline for each jar
- `owner-inventory` map: Links owners to their jars
- `anachronism-reports` map: Flags and documents problematic jars

### Constants & Thresholds

- Anachronism threshold: 2 years of non-use
- Blocks per year: 52,560 (approximate)
- Healthy ecosystem score: ≥70/100
- Staleness multiplier: 100 (for score calculation)

## Testing

Contracts pass `clarinet check` with 24 warnings (unchecked data) - these are acceptable for data validation patterns used.

```bash
✔ 2 contracts checked
! 24 warnings detected
```

## Impact

- Provides immutable record-keeping for kitchen inventory management
- Enables data-driven insights into meal prep behavior patterns
- Creates accountability for ingredient purchases
- Gamifies the tracking of kitchen organizational habits

## Future Enhancements

Potential additions could include:
- Cross-contract integrations for holistic meal prep tracking
- NFT representations of particularly ancient spice jars
- Reward mechanisms for maintaining healthy ecosystem scores
- Integration with meal planning apps for recipe suggestions

---

**Contracts:** 2 new `.clar` files  
**Lines Added:** 778 lines of Clarity code  
**Test Files:** 2 TypeScript test scaffolds generated
