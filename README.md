# Youth Sports League and Tournament Management System

A comprehensive Clarity smart contract system for managing youth sports leagues, tournaments, and related operations.

## Overview

This system provides a decentralized platform for managing all aspects of youth sports leagues including team registration, player eligibility, game scheduling, fee management, and volunteer coordination.

## Core Features

### Team Registration & Player Management
- Team registration with coach and player roster management
- Player eligibility verification based on age and skill level
- Transfer and roster update capabilities
- Player statistics and development tracking

### Game Scheduling & Tournament Management
- Automated game scheduling with venue and time slot management
- Tournament bracket generation and management
- Referee assignment and coordination
- Score tracking and standings calculation

### Financial Management
- Transparent fee structure management
- Registration fee collection and tracking
- Equipment rental and purchase management
- Scholarship program administration

### Communication & Coordination
- Parent volunteer coordination system
- Communication channels for teams and leagues
- Event notifications and updates
- Equipment sharing and management

## Smart Contract Architecture

### Core Contracts

1. **league-management.clar** - Main league operations and governance
2. **team-registration.clar** - Team and player registration system
3. **game-scheduling.clar** - Game and tournament scheduling
4. **fee-management.clar** - Financial operations and fee tracking
5. **equipment-management.clar** - Equipment inventory and sharing

## Data Types

### Teams
- Team ID (uint)
- Team name (string-ascii)
- Coach principal
- Player list
- Registration status
- Fee payment status

### Players
- Player ID (uint)
- Name (string-ascii)
- Age (uint)
- Skill level (uint)
- Team assignment
- Eligibility status

### Games
- Game ID (uint)
- Home team / Away team
- Scheduled time
- Venue
- Referee assignment
- Score (optional)
- Status (scheduled/completed/cancelled)

### Equipment
- Equipment ID (uint)
- Type (string-ascii)
- Condition (uint)
- Availability status
- Assigned team/player

## Key Functions

### League Management
- `create-league` - Initialize new league
- `register-team` - Register team for league
- `verify-player-eligibility` - Check player eligibility
- `update-league-settings` - Modify league parameters

### Game Operations
- `schedule-game` - Create new game schedule
- `assign-referee` - Assign referee to game
- `record-score` - Record game results
- `generate-standings` - Calculate league standings

### Financial Operations
- `set-registration-fee` - Set team registration fees
- `process-payment` - Handle fee payments
- `manage-scholarships` - Administer scholarship programs
- `track-equipment-fees` - Manage equipment rental fees

## Installation & Setup

1. Install Clarinet CLI
2. Clone this repository
3. Run `clarinet check` to validate contracts
4. Run `clarinet test` to execute test suite
5. Deploy contracts using `clarinet deploy`

## Testing

The system includes comprehensive tests using Vitest:
- Unit tests for each contract function
- Integration tests for cross-contract interactions
- Edge case and error condition testing

## Usage Examples

### Registering a Team
```clarity
(contract-call? .team-registration register-team 
  "Lightning Bolts" 
  'SP1COACH123 
  (list 'SP1PLAYER1 'SP1PLAYER2 'SP1PLAYER3))
