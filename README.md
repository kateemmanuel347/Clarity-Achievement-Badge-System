# Clarity Achievement & Badge System Smart Contract

A robust, production-ready smart contract for implementing gamification through achievements and badges on the Stacks blockchain.

## Overview

This Clarity smart contract provides a complete achievement and badge system that allows applications to reward user engagement, track milestones, and unlock tier-based badges based on accumulated points. It's designed with security, efficiency, and scalability in mind.

## Features

✅ **Achievement Management**
- Create custom achievements with point values
- Award achievements to users with automatic point allocation
- Revoke achievements with point refunds
- Prevent duplicate awards

✅ **Badge System**
- Create badges with point thresholds
- Automatic badge eligibility checking
- Tier-based reward unlocking
- Duplicate prevention

✅ **User Tracking**
- Track total points per user
- Monitor earned achievements
- Track earned badges
- Query user progress

✅ **Admin Controls**
- Owner-only sensitive operations
- Secure authorization checks
- Full audit trail capability

## Installation

1. Clone or download the contract file:
\`\`\`
contracts/achievement-badge-system.clar
\`\`\`

2. Deploy to Stacks testnet or mainnet using Clarinet:
\`\`\`bash
clarinet contract deploy achievement-badge-system
\`\`\`

3. Verify deployment:
\`\`\`bash
clarinet contract call achievement-badge-system get-achievement-count
\`\`\`

## Core Functions

### Admin Functions (Owner Only)

**`create-achievement`**
- Creates a new achievement
- Parameters: `name` (string), `description` (string), `points` (uint)
- Returns: Achievement ID or error

**`create-badge`**
- Creates a new badge tier
- Parameters: `name` (string), `description` (string), `point-threshold` (uint)
- Returns: Badge ID or error

**`award-achievement`**
- Awards an achievement to a user
- Parameters: `user` (principal), `achievement-id` (uint)
- Returns: Success or error
- Side effects: Adds points to user account

**`revoke-achievement`**
- Removes an achievement from a user
- Parameters: `user` (principal), `achievement-id` (uint)
- Returns: Success or error
- Side effects: Refunds points to user

**`check-and-award-badges`**
- Checks if user qualifies for any badges
- Parameters: `user` (principal)
- Returns: Success or error
- Side effects: Awards eligible badges automatically

### Read-Only Functions

**`get-achievement-count`**
- Returns total number of achievements created

**`get-badge-count`**
- Returns total number of badges created

**`get-user-points`**
- Parameters: `user` (principal)
- Returns: User's total accumulated points

**`get-user-achievements`**
- Parameters: `user` (principal)
- Returns: List of achievement IDs earned by user

**`get-user-badges`**
- Parameters: `user` (principal)
- Returns: List of badge IDs earned by user

**`get-achievement`**
- Parameters: `achievement-id` (uint)
- Returns: Achievement details or error

**`get-badge`**
- Parameters: `badge-id` (uint)
- Returns: Badge details or error

## Usage Examples

### Create an Achievement
```clarity
(contract-call? .achievement-badge-system create-achievement
  "First Login"
  "Logged in for the first time"
  u10)
