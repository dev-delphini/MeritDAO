# MeritDAO Smart Contract

## Overview
MeritDAO is a decentralized excellence recognition protocol built on the Stacks blockchain using Clarity 3. It enables peer-driven voting for professional achievements with tokenized recognition and reputation accumulation mechanics.

## Key Features

### 1. **Member Registration**
- Anyone can register as a member using `register-member()`
- Members track reputation, join date, votes cast, and achievements recognized

### 2. **Achievement Proposals**
- Members can submit proposals to recognize others' achievements
- Each proposal includes:
  - Nominee (who achieved the excellence)
  - Title and description of the achievement
  - Merit token amount to award
  - Voting period (1440 blocks ≈ 10 days)

### 3. **Peer Voting System**
- Members vote on achievement proposals
- Nominees cannot vote on their own proposals
- One vote per member per proposal
- Tracks votes-for and votes-against

### 4. **Proposal Execution**
- Requires 66% approval threshold
- Requires minimum 3 votes (quorum)
- Must wait until voting period ends
- Upon passing:
  - Merit tokens are minted to nominee
  - Nominee's reputation increases
  - Achievement count increments

### 5. **Merit Tokens**
- Fungible tokens awarded for recognized achievements
- Transferable between members
- Tracks total supply and individual balances

### 6. **Reputation System**
- Accumulates based on recognized achievements
- Persistent member statistics tracking
- Immutable achievement history

## Public Functions

### Write Functions
- `register-member()` - Register as a DAO member
- `submit-achievement-proposal(nominee, title, description, merit-amount)` - Propose achievement recognition
- `vote-on-proposal(proposal-id, vote-for)` - Vote on a proposal
- `execute-proposal(proposal-id)` - Execute a passed proposal
- `transfer(amount, sender, recipient)` - Transfer merit tokens

### Read-Only Functions
- `get-member(principal)` - Get member information
- `get-proposal(proposal-id)` - Get proposal details
- `get-vote(proposal-id, voter)` - Check how someone voted
- `get-merit-balance(account)` - Get merit token balance
- `get-total-merit-supply()` - Get total tokens in circulation
- `get-total-members()` - Get member count
- `get-proposal-count()` - Get total proposals
- `has-proposal-passed(proposal-id)` - Check if proposal passed
- `get-proposal-status(proposal-id)` - Get current proposal status

## Governance Parameters
- **Voting Period**: 1440 blocks (~10 days)
- **Quorum**: 3 votes minimum
- **Approval Threshold**: 66%

## Error Codes
- `u100` - Owner only operation
- `u101` - Not a member
- `u102` - Already a member
- `u103` - Proposal not found
- `u104` - Already voted
- `u105` - Voting closed/still open
- `u106` - Proposal not passed
- `u107` - Already executed
- `u108` - Insufficient votes
- `u109` - Cannot vote on own proposal

## Usage Flow

1. **Join the DAO**: Call `register-member()`
2. **Nominate Excellence**: Submit proposal for a colleague's achievement
3. **Community Votes**: Members vote during the voting period
4. **Execute Recognition**: After voting ends, if passed, anyone can execute
5. **Tokens Awarded**: Merit tokens minted, reputation updated

## Technical Details
- **Blockchain**: Stacks
- **Language**: Clarity 3
- **Token Standard**: Fungible Token (SIP-010 compatible base)
- **Contract Version**: 1.0.0

## Compilation Status
✅ Contract compiles successfully with Clarinet
⚠️ Minor warnings about unchecked input (expected for user-provided data)

## Next Steps
- Write comprehensive unit tests
- Deploy to testnet for community testing
- Implement frontend interface
- Add governance features for parameter updates
