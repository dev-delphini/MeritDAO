# MeritDAO

A decentralized excellence recognition protocol built on the Stacks blockchain that enables peer-driven voting for professional achievements with tokenized recognition and reputation accumulation mechanics.

## Overview

MeritDAO creates a transparent and decentralized system for recognizing professional achievements through community consensus. Members can nominate peers for achievements, vote on proposals, and earn merit tokens that represent verified professional accomplishments. The protocol combines governance mechanisms with reputation systems to create an immutable record of excellence.

## Features

### Core Capabilities

- **Decentralized Member Registry**: Open registration system with automatic reputation tracking
- **Achievement Proposal System**: Submit nominations for professional accomplishments with customizable merit rewards
- **Peer-Driven Voting**: Democratic voting mechanism with safeguards against self-voting
- **Merit Token Economy**: Fungible tokens minted upon successful achievement recognition
- **Reputation Accumulation**: Persistent, on-chain reputation scores based on recognized achievements
- **Transparent Governance**: Configurable voting parameters with quorum and approval thresholds
- **Transfer Capability**: Merit tokens can be transferred between members

### Key Mechanisms

- **One Member, One Vote**: Each member gets a single vote per proposal
- **Time-Bound Voting**: Proposals have a fixed voting period of approximately 10 days
- **Quorum Requirements**: Minimum vote threshold ensures meaningful community participation
- **Approval Threshold**: 66% approval required for proposal passage
- **Automatic Token Minting**: Merit tokens automatically created upon proposal execution
- **Achievement Tracking**: Immutable record of all recognized achievements

## Technical Specifications

### Blockchain Platform
- **Network**: Stacks Blockchain
- **Smart Contract Language**: Clarity
- **Contract Version**: 1.0.0
- **Token Type**: Fungible Token (SIP-010 compatible base)

### Governance Parameters

| Parameter | Value | Description |
|-----------|-------|-------------|
| Voting Period | 1440 blocks | Approximately 10 days (assumes 10-minute block time) |
| Quorum Threshold | 3 votes | Minimum votes required for proposal validity |
| Approval Threshold | 66% | Percentage of affirmative votes needed for passage |

### Data Structures

#### Member Record
```clarity
{
    reputation: uint,              // Total reputation score
    joined-at: uint,              // Block height of registration
    total-votes-cast: uint,       // Number of votes participated in
    achievements-recognized: uint  // Count of recognized achievements
}
```

#### Proposal Record
```clarity
{
    proposer: principal,          // Address of proposal creator
    nominee: principal,           // Address of achievement recipient
    title: string-ascii 100,      // Achievement title
    description: string-ascii 500,// Achievement description
    merit-amount: uint,           // Tokens to award
    votes-for: uint,              // Affirmative vote count
    votes-against: uint,          // Negative vote count
    created-at: uint,             // Creation block height
    ends-at: uint,                // Voting deadline block height
    executed: bool,               // Execution status
    passed: bool                  // Passage status
}
```

## Installation

### Prerequisites

- [Clarinet](https://github.com/hirosystems/clarinet) (v1.0.0 or higher)
- [Node.js](https://nodejs.org/) (v16.0.0 or higher)
- [Git](https://git-scm.com/)

### Setup Instructions

1. Clone the repository:
```bash
git clone <repository-url>
cd MeritDAO
```

2. Navigate to the contract directory:
```bash
cd MeritDAO_contract
```

3. Install dependencies:
```bash
npm install
```

4. Verify contract compilation:
```bash
clarinet check
```

5. Run tests (when available):
```bash
npm test
```

## Usage Examples

### Registering as a Member

```clarity
;; Register yourself as a DAO member
(contract-call? .MeritDAO register-member)
```

### Submitting an Achievement Proposal

```clarity
;; Nominate a colleague for outstanding work
(contract-call? .MeritDAO submit-achievement-proposal
    'ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM  ;; nominee address
    "Led successful product launch"              ;; title
    "Delivered project 2 weeks ahead of schedule with 99.9% uptime"  ;; description
    u100                                          ;; merit tokens to award
)
```

### Voting on a Proposal

```clarity
;; Vote in favor of proposal #0
(contract-call? .MeritDAO vote-on-proposal u0 true)

;; Vote against proposal #1
(contract-call? .MeritDAO vote-on-proposal u1 false)
```

### Executing a Passed Proposal

```clarity
;; Execute proposal #0 after voting period ends
(contract-call? .MeritDAO execute-proposal u0)
```

### Transferring Merit Tokens

```clarity
;; Transfer 50 merit tokens to another member
(contract-call? .MeritDAO transfer
    u50                                           ;; amount
    tx-sender                                     ;; sender
    'ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM  ;; recipient
)
```

### Querying Member Information

```clarity
;; Get member details
(contract-call? .MeritDAO get-member 'ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM)

;; Get member's merit token balance
(contract-call? .MeritDAO get-merit-balance 'ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM)
```

### Checking Proposal Status

```clarity
;; Get full proposal details
(contract-call? .MeritDAO get-proposal u0)

;; Check if proposal passed
(contract-call? .MeritDAO has-proposal-passed u0)

;; Get proposal status (active, executed, etc.)
(contract-call? .MeritDAO get-proposal-status u0)
```

## Contract Functions Documentation

### Public Functions (Write Operations)

#### `register-member()`
Registers the transaction sender as a DAO member.

**Parameters**: None

**Returns**: `(response bool uint)`
- Success: `(ok true)`
- Error: `(err u102)` if already registered

**Requirements**:
- Caller must not already be a member

---

#### `submit-achievement-proposal(nominee, title, description, merit-amount)`
Creates a new achievement recognition proposal.

**Parameters**:
- `nominee: principal` - Address of the achievement recipient
- `title: string-ascii 100` - Achievement title (max 100 characters)
- `description: string-ascii 500` - Achievement description (max 500 characters)
- `merit-amount: uint` - Number of merit tokens to award

**Returns**: `(response uint uint)`
- Success: `(ok proposal-id)` - Returns the new proposal ID
- Error: `(err u101)` if proposer or nominee is not a member

**Requirements**:
- Both proposer and nominee must be registered members

---

#### `vote-on-proposal(proposal-id, vote-for)`
Casts a vote on an active proposal.

**Parameters**:
- `proposal-id: uint` - ID of the proposal to vote on
- `vote-for: bool` - `true` for approval, `false` for rejection

**Returns**: `(response bool uint)`
- Success: `(ok true)`
- Error codes:
  - `(err u101)` - Voter is not a member
  - `(err u103)` - Proposal not found
  - `(err u104)` - Already voted on this proposal
  - `(err u105)` - Voting period has ended
  - `(err u109)` - Cannot vote on own achievement

**Requirements**:
- Caller must be a registered member
- Proposal must exist and be active
- Caller cannot have already voted
- Caller cannot be the nominee

---

#### `execute-proposal(proposal-id)`
Executes a proposal that has passed voting requirements.

**Parameters**:
- `proposal-id: uint` - ID of the proposal to execute

**Returns**: `(response bool uint)`
- Success: `(ok true)` - Merit tokens minted and reputation updated
- Error codes:
  - `(err u103)` - Proposal not found
  - `(err u105)` - Voting period still active
  - `(err u106)` - Proposal did not pass
  - `(err u107)` - Already executed
  - `(err u108)` - Insufficient votes (quorum not met)

**Requirements**:
- Voting period must have ended
- Quorum threshold must be met (minimum 3 votes)
- Approval threshold must be met (66% affirmative)
- Proposal must not already be executed

**Effects**:
- Mints merit tokens to nominee
- Increases nominee reputation
- Increments nominee achievement count
- Marks proposal as executed and passed

---

#### `transfer(amount, sender, recipient)`
Transfers merit tokens between accounts.

**Parameters**:
- `amount: uint` - Number of tokens to transfer
- `sender: principal` - Address sending tokens
- `recipient: principal` - Address receiving tokens

**Returns**: `(response bool uint)`
- Success: `(ok true)`
- Error: `(err u100)` if caller is not the sender

**Requirements**:
- Transaction sender must match the sender parameter
- Sender must have sufficient token balance

---

### Read-Only Functions (Query Operations)

#### `get-member(member)`
Retrieves member information.

**Parameters**:
- `member: principal` - Address of the member

**Returns**: `(optional { reputation: uint, joined-at: uint, total-votes-cast: uint, achievements-recognized: uint })`

---

#### `get-proposal(proposal-id)`
Retrieves proposal details.

**Parameters**:
- `proposal-id: uint` - ID of the proposal

**Returns**: `(optional { proposer: principal, nominee: principal, title: string-ascii 100, ... })`

---

#### `get-vote(proposal-id, voter)`
Retrieves how a specific member voted on a proposal.

**Parameters**:
- `proposal-id: uint` - ID of the proposal
- `voter: principal` - Address of the voter

**Returns**: `(optional { vote: bool })` - `true` means voted for, `false` means voted against

---

#### `get-merit-balance(account)`
Gets the merit token balance for an account.

**Parameters**:
- `account: principal` - Address to check

**Returns**: `(response uint uint)` - Token balance

---

#### `get-total-merit-supply()`
Gets the total merit tokens in circulation.

**Parameters**: None

**Returns**: `(response uint uint)` - Total supply

---

#### `get-total-members()`
Gets the total number of registered members.

**Parameters**: None

**Returns**: `(response uint uint)` - Member count

---

#### `get-proposal-count()`
Gets the total number of proposals created.

**Parameters**: None

**Returns**: `(response uint uint)` - Proposal count

---

#### `has-proposal-passed(proposal-id)`
Checks if a proposal has passed voting requirements.

**Parameters**:
- `proposal-id: uint` - ID of the proposal

**Returns**: `(response { passed: bool, votes-for: uint, votes-against: uint, approval-percentage: uint } uint)`

---

#### `get-proposal-status(proposal-id)`
Gets the current status of a proposal.

**Parameters**:
- `proposal-id: uint` - ID of the proposal

**Returns**: `(response { is-active: bool, is-executed: bool, is-passed: bool, blocks-remaining: uint } uint)`

---

## Deployment Guide

### Local Development (Clarinet)

1. Start Clarinet console:
```bash
clarinet console
```

2. Deploy contract:
```clarity
(contract-call? .MeritDAO register-member)
```

### Testnet Deployment

1. Configure Clarinet.toml with testnet settings:
```toml
[network]
name = "testnet"
```

2. Deploy to testnet:
```bash
clarinet deploy --testnet
```

3. Verify deployment:
```bash
clarinet contracts check
```

### Mainnet Deployment

1. Ensure thorough testing on testnet

2. Update Clarinet.toml for mainnet:
```toml
[network]
name = "mainnet"
```

3. Deploy with production wallet:
```bash
clarinet deploy --mainnet
```

4. Verify contract on Stacks Explorer

### Post-Deployment Steps

1. Register initial members
2. Test proposal submission and voting
3. Monitor contract events
4. Document contract address for frontend integration

## Security Notes

### Security Features

- **Member-Only Operations**: Critical functions require member registration
- **Anti-Self-Voting**: Nominees cannot vote on their own achievement proposals
- **One Vote Per Member**: Prevents double-voting attacks
- **Time-Lock Execution**: Proposals cannot be executed during voting period
- **Quorum Protection**: Prevents low-participation proposals from passing
- **Execution Guard**: Prevents double-execution of proposals

### Known Considerations

- **Sybil Resistance**: Open registration allows anyone to become a member. Consider implementing stake requirements or invitation systems for production use.
- **Proposal Spam**: No cost to submit proposals. Consider adding a small fee or reputation requirement.
- **Vote Delegation**: Not currently supported. Members must vote directly.
- **Parameter Updates**: Governance parameters are constants and cannot be changed post-deployment.

### Best Practices

- **Audit Before Mainnet**: Conduct professional security audit before production deployment
- **Test Thoroughly**: Execute comprehensive test suite covering all edge cases
- **Monitor Activity**: Track proposal submissions and voting patterns for anomalies
- **Member Verification**: Implement off-chain verification for high-value use cases
- **Token Economics**: Carefully calibrate merit-amount values to prevent inflation
- **Upgrade Path**: Consider implementing upgrade mechanisms for future improvements

### Error Codes Reference

| Code | Constant | Description |
|------|----------|-------------|
| u100 | err-owner-only | Operation restricted to specific owner |
| u101 | err-not-member | Caller is not a registered member |
| u102 | err-already-member | Address is already registered |
| u103 | err-proposal-not-found | Proposal ID does not exist |
| u104 | err-already-voted | Voter already cast vote on this proposal |
| u105 | err-voting-closed | Voting period has ended or not ended yet |
| u106 | err-proposal-not-passed | Proposal did not meet passage requirements |
| u107 | err-already-executed | Proposal has already been executed |
| u108 | err-insufficient-votes | Quorum threshold not met |
| u109 | err-cannot-vote-own-proposal | Nominees cannot vote on their own proposals |

## Workflow Example

### Complete Achievement Recognition Flow

1. **Alice registers as a member**:
```clarity
(contract-call? .MeritDAO register-member)
;; Returns: (ok true)
```

2. **Bob also registers**:
```clarity
(contract-call? .MeritDAO register-member)
;; Returns: (ok true)
```

3. **Alice nominates Bob for an achievement**:
```clarity
(contract-call? .MeritDAO submit-achievement-proposal
    'ST2... ;; Bob's address
    "Exceptional code review"
    "Identified critical security vulnerability in production code"
    u50
)
;; Returns: (ok u0) - proposal ID 0 created
```

4. **Community members vote** (over ~10 days):
```clarity
;; Alice votes for (as proposer)
(contract-call? .MeritDAO vote-on-proposal u0 true)

;; Carol votes for
(contract-call? .MeritDAO vote-on-proposal u0 true)

;; Dave votes for
(contract-call? .MeritDAO vote-on-proposal u0 true)

;; Bob cannot vote (is the nominee)
```

5. **Check proposal status**:
```clarity
(contract-call? .MeritDAO has-proposal-passed u0)
;; Returns: { passed: true, votes-for: u3, votes-against: u0, approval-percentage: u100 }
```

6. **Execute proposal after voting period**:
```clarity
(contract-call? .MeritDAO execute-proposal u0)
;; Returns: (ok true)
;; Bob receives 50 merit tokens
;; Bob's reputation increases by 50
;; Bob's achievement count increments to 1
```

7. **Verify Bob's updated status**:
```clarity
(contract-call? .MeritDAO get-member 'ST2...)
;; Returns: { reputation: u50, joined-at: u123, total-votes-cast: u0, achievements-recognized: u1 }

(contract-call? .MeritDAO get-merit-balance 'ST2...)
;; Returns: (ok u50)
```

## Project Structure

```
MeritDAO/
├── README.md                          # This file
├── MeritDAO_contract/
│   ├── Clarinet.toml                 # Clarinet configuration
│   ├── package.json                  # Node.js dependencies
│   ├── tsconfig.json                 # TypeScript configuration
│   ├── vitest.config.js              # Test configuration
│   ├── CONTRACT_SUMMARY.md           # Contract summary
│   ├── contracts/
│   │   └── MeritDAO.clar            # Main smart contract
│   ├── tests/
│   │   └── MeritDAO.test.ts         # Test suite
│   └── settings/
│       └── Devnet.toml              # Development network settings
```

## Contributing

Contributions are welcome! Please follow these guidelines:

1. Fork the repository
2. Create a feature branch
3. Write tests for new functionality
4. Ensure all tests pass
5. Submit a pull request with detailed description

## License

This project is available for use under standard open-source licensing terms. Please review the license file in the repository for specific details.

## Support

For questions, issues, or contributions:
- Open an issue in the repository
- Review existing documentation
- Check Stacks and Clarity documentation for blockchain-specific questions

## Roadmap

### Future Enhancements

- **Advanced Reputation System**: Weight votes by reputation scores
- **Proposal Categories**: Different achievement types with varied requirements
- **Delegation System**: Allow members to delegate voting power
- **Time-Decay Mechanics**: Reputation decay over time to encourage continued excellence
- **Achievement Badges**: Non-fungible tokens for special accomplishments
- **Multi-Tier Membership**: Different member levels with varying privileges
- **Governance Updates**: Allow community to vote on parameter changes
- **Integration APIs**: REST APIs for easier frontend integration

## Acknowledgments

Built on the Stacks blockchain using the Clarity smart contract language. This project demonstrates decentralized governance and reputation systems for professional excellence recognition.
