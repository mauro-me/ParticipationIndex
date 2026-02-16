# ParticipationIndex

A democratic participation reputation oracle built on the Stacks blockchain that analyzes engagement consistency, informed voting patterns, and civic involvement while preserving participant anonymity through privacy-focused reputation mechanics.

## Overview

ParticipationIndex is a smart contract system designed to incentivize and track democratic participation in a privacy-preserving manner. The contract implements a sophisticated reputation scoring system that rewards consistent civic engagement, informed voting, and active participation in governance processes without exposing individual voting decisions or detailed personal information.

## Features

### Core Functionality

- **Privacy-Preserving Reputation System**: Tracks civic engagement without revealing individual identities or voting patterns
- **Participation Scoring**: Multi-dimensional reputation calculation based on engagement metrics
- **Informed Voting Incentives**: Bonus points for voters who submit knowledge attestations before voting
- **Consistency Tracking**: Rewards for regular, sustained participation over time
- **Achievement Milestones**: Gamified progression system with Bronze, Silver, Gold, and Platinum tiers
- **Proposal Management**: Create, vote on, and manage democratic proposals on-chain
- **Account Privacy Controls**: Participants can deactivate and reactivate accounts at will

### Reputation Mechanics

The contract implements a sophisticated scoring algorithm that considers:

- **Base Participation Points**: 10 points per civic action
- **Informed Vote Bonus**: 25 additional points for votes with knowledge attestations
- **Consistency Multiplier**: 2x bonus for maintaining streaks of 5+ consecutive participations
- **Score Range**: 0-1000 reputation points with capped maximum
- **Decay Prevention**: Activity within 1000 blocks maintains consistency streaks

### Reputation Levels

| Level | Score Threshold | Description |
|-------|----------------|-------------|
| Novice | 0-199 | New participants starting their civic journey |
| Bronze | 200-399 | Consistent participants demonstrating commitment |
| Silver | 400-599 | Active contributors with sustained engagement |
| Gold | 600-799 | Highly engaged civic leaders |
| Platinum | 800-1000 | Elite participants with exceptional dedication |

## Technical Specifications

### Blockchain Details

- **Blockchain**: Stacks
- **Language**: Clarity
- **Contract Type**: Smart Contract
- **Standards**: Native Stacks implementation

### Data Structures

#### Participants Map
Stores anonymized participant reputation data:
- `reputation-score`: Current reputation points (0-1000)
- `participation-count`: Total number of civic actions
- `informed-votes`: Count of votes with knowledge attestations
- `consecutive-participations`: Current streak counter
- `last-activity-block`: Most recent participation block height
- `registration-block`: Initial registration block height
- `is-active`: Account status flag

#### Proposals Map
Tracks governance proposals:
- `creator`: Principal address of proposal creator
- `title`: Proposal title (max 256 characters)
- `description`: Detailed description (max 1024 characters)
- `start-block`: Proposal creation block
- `end-block`: Voting deadline block
- `total-votes`: Number of votes received
- `is-active`: Proposal status

#### Votes Map
Records individual voting actions:
- `voted-at-block`: Block height of vote
- `was-informed`: Whether vote included attestation
- `attestation-hash`: Hash of knowledge proof

#### Attestations Map
Tracks knowledge proofs for informed voting:
- `participant`: Voter principal
- `proposal-id`: Associated proposal
- `knowledge-proof-hash`: Hash of knowledge proof
- `attested-at-block`: Attestation block height
- `verified`: Verification status

#### Milestones Map
Achievement tracking:
- `bronze-achieved`: Bronze level reached
- `silver-achieved`: Silver level reached
- `gold-achieved`: Gold level reached
- `platinum-achieved`: Platinum level reached

## Installation

### Prerequisites

- [Clarinet](https://github.com/hirosystems/clarinet) - Clarity development environment
- Node.js 18+ (for testing)
- [Stacks CLI](https://docs.stacks.co/docs/nodes-and-miners/stacks-node-configuration) (for deployment)

### Setup

1. Clone the repository:
```bash
git clone <repository-url>
cd ParticipationIndex
```

2. Install dependencies:
```bash
cd ParticipationIndex_contract
npm install
```

3. Verify installation:
```bash
clarinet check
```

4. Run tests:
```bash
npm test
```

## Usage Examples

### For Participants

#### Register as a Participant

```clarity
(contract-call? .ParticipationIndex register-participant)
```

Returns: `(ok true)` on success

#### Check Your Reputation Score

```clarity
(contract-call? .ParticipationIndex get-reputation-score tx-sender)
```

Returns: Current reputation score (uint)

#### View Your Complete Profile

```clarity
(contract-call? .ParticipationIndex get-participant-info tx-sender)
```

Returns: Complete participant data structure

#### Check Your Achievement Level

```clarity
(contract-call? .ParticipationIndex get-milestones tx-sender)
```

Returns: Milestone achievements record

### For Proposal Creators

#### Create a Proposal

```clarity
(contract-call? .ParticipationIndex create-proposal
  "Infrastructure Budget Allocation"
  "Proposal to allocate 1M STX for city infrastructure improvements over 12 months"
  u1440  ;; Duration in blocks (~10 days)
)
```

Returns: `(ok proposal-id)` with new proposal ID

#### Close a Proposal

```clarity
(contract-call? .ParticipationIndex close-proposal u1)
```

Returns: `(ok true)` if authorized

### For Voters

#### Submit Knowledge Attestation (Informed Voting)

```clarity
(contract-call? .ParticipationIndex submit-attestation
  u1  ;; proposal-id
  0x1234567890abcdef1234567890abcdef1234567890abcdef1234567890abcdef  ;; knowledge-proof-hash
)
```

Returns: `(ok attestation-id)`

#### Cast a Vote

```clarity
(contract-call? .ParticipationIndex vote-on-proposal
  u1  ;; proposal-id
  0x1234567890abcdef1234567890abcdef1234567890abcdef1234567890abcdef  ;; attestation-hash
)
```

Returns: `(ok true)` and updates reputation score

#### Record General Participation

```clarity
(contract-call? .ParticipationIndex record-participation)
```

Returns: `(ok true)` and awards base participation points

### Privacy Controls

#### Deactivate Account

```clarity
(contract-call? .ParticipationIndex deactivate-account)
```

Preserves reputation data but prevents further participation

#### Reactivate Account

```clarity
(contract-call? .ParticipationIndex reactivate-account)
```

Restores participation capabilities

## Contract Functions Documentation

### Read-Only Functions

#### `get-participant-info (participant principal)`
Returns complete participant data including reputation score, participation counts, and activity history.

**Parameters:**
- `participant`: Principal address to query

**Returns:** `(optional participant-data)`

#### `get-reputation-score (participant principal)`
Retrieves only the reputation score for a participant.

**Parameters:**
- `participant`: Principal address to query

**Returns:** `(ok uint)` - Reputation score (0-1000)

#### `get-proposal (proposal-id uint)`
Fetches proposal details by ID.

**Parameters:**
- `proposal-id`: Unique proposal identifier

**Returns:** `(optional proposal-data)`

#### `get-vote (proposal-id uint) (voter principal)`
Retrieves vote information for a specific participant on a proposal.

**Parameters:**
- `proposal-id`: Proposal identifier
- `voter`: Principal address of voter

**Returns:** `(optional vote-data)`

#### `has-voted (proposal-id uint) (voter principal)`
Checks if a participant has voted on a specific proposal.

**Parameters:**
- `proposal-id`: Proposal identifier
- `voter`: Principal address to check

**Returns:** `(ok bool)` - true if voted, false otherwise

#### `get-total-participants ()`
Returns the total number of registered participants.

**Returns:** `(ok uint)`

#### `get-total-proposals ()`
Returns the total number of proposals created.

**Returns:** `(ok uint)`

#### `get-milestones (participant principal)`
Retrieves achievement milestones for a participant.

**Parameters:**
- `participant`: Principal address to query

**Returns:** `(optional milestones-data)`

#### `calculate-reputation-level (score uint)`
Converts a numeric reputation score to a level name.

**Parameters:**
- `score`: Reputation score (0-1000)

**Returns:** `(ok string-ascii)` - "novice", "bronze", "silver", "gold", or "platinum"

### Public Functions

#### `register-participant ()`
Registers the transaction sender as a new participant in the system.

**Authorization:** None (public registration)

**Returns:** `(ok true)` or error if already registered

**Errors:**
- `err-already-registered (u104)`: Participant already exists

#### `create-proposal (title (string-ascii 256)) (description (string-ascii 1024)) (duration-blocks uint)`
Creates a new governance proposal.

**Authorization:** Must be a registered, active participant

**Parameters:**
- `title`: Proposal title (max 256 characters)
- `description`: Proposal description (max 1024 characters)
- `duration-blocks`: Number of blocks until voting closes

**Returns:** `(ok proposal-id)` - New proposal identifier

**Errors:**
- `err-participant-not-found (u103)`: Caller not registered
- `err-not-authorized (u101)`: Account inactive

#### `submit-attestation (proposal-id uint) (knowledge-proof-hash (buff 32))`
Submits a knowledge attestation before voting to qualify for informed vote bonus.

**Authorization:** Must be a registered, active participant

**Parameters:**
- `proposal-id`: Target proposal identifier
- `knowledge-proof-hash`: 32-byte hash of knowledge proof

**Returns:** `(ok attestation-id)` - Attestation identifier

**Errors:**
- `err-participant-not-found (u103)`: Caller not registered
- `err-proposal-not-found (u108)`: Invalid proposal ID
- `err-not-authorized (u101)`: Account inactive
- `err-proposal-ended (u107)`: Voting period closed

#### `vote-on-proposal (proposal-id uint) (attestation-hash (buff 32))`
Casts a vote on an active proposal and updates reputation score.

**Authorization:** Must be a registered, active participant

**Parameters:**
- `proposal-id`: Target proposal identifier
- `attestation-hash`: Hash linking to knowledge attestation (or empty if uninformed vote)

**Returns:** `(ok true)` and updates reputation

**Errors:**
- `err-participant-not-found (u103)`: Caller not registered
- `err-proposal-not-found (u108)`: Invalid proposal ID
- `err-already-voted (u106)`: Already voted on this proposal
- `err-not-authorized (u101)`: Account inactive
- `err-proposal-ended (u107)`: Voting period closed

#### `record-participation ()`
Records a general civic participation event (non-voting).

**Authorization:** Must be a registered, active participant

**Returns:** `(ok true)` and updates reputation with base points

**Errors:**
- `err-participant-not-found (u103)`: Caller not registered
- `err-not-authorized (u101)`: Account inactive

#### `deactivate-account ()`
Deactivates the caller's account while preserving reputation data.

**Authorization:** Must be a registered participant

**Returns:** `(ok true)`

**Errors:**
- `err-participant-not-found (u103)`: Caller not registered

#### `reactivate-account ()`
Reactivates a previously deactivated account.

**Authorization:** Must be a registered participant

**Returns:** `(ok true)`

**Errors:**
- `err-participant-not-found (u103)`: Caller not registered

#### `close-proposal (proposal-id uint)`
Closes a proposal before its natural end time.

**Authorization:** Must be proposal creator or contract owner

**Parameters:**
- `proposal-id`: Proposal to close

**Returns:** `(ok true)`

**Errors:**
- `err-proposal-not-found (u108)`: Invalid proposal ID
- `err-not-authorized (u101)`: Not creator or owner

## Deployment Guide

### Local Development Deployment

1. Start a local devnet:
```bash
clarinet integrate
```

2. Deploy the contract:
```bash
clarinet deployments generate --devnet
clarinet deployments apply -p deployments/default.devnet-plan.yaml
```

### Testnet Deployment

1. Configure your Stacks wallet credentials:
```bash
export STACKS_PRIVATE_KEY="your-private-key"
export STACKS_NETWORK="testnet"
```

2. Generate deployment plan:
```bash
clarinet deployments generate --testnet
```

3. Review the generated plan in `deployments/default.testnet-plan.yaml`

4. Deploy to testnet:
```bash
clarinet deployments apply -p deployments/default.testnet-plan.yaml
```

### Mainnet Deployment

1. Configure mainnet credentials:
```bash
export STACKS_PRIVATE_KEY="your-mainnet-private-key"
export STACKS_NETWORK="mainnet"
```

2. Generate deployment plan:
```bash
clarinet deployments generate --mainnet
```

3. Carefully review gas costs and contract details

4. Deploy to mainnet:
```bash
clarinet deployments apply -p deployments/default.mainnet-plan.yaml
```

### Post-Deployment Verification

1. Verify contract deployment:
```bash
stacks-cli get-contract-info <contract-address> ParticipationIndex
```

2. Test basic functions:
```bash
stacks-cli contract-call <contract-address> ParticipationIndex get-total-participants
```

3. Register first test participant and verify functionality

## Security Notes

### Audit Status

This contract has NOT been formally audited. Use at your own risk in production environments. A professional security audit is strongly recommended before mainnet deployment with real value.

### Security Considerations

#### Access Control
- Contract owner has limited privileges (only closing proposals)
- Participants control their own accounts and reputation
- No admin functions to modify reputation scores directly
- Proposal creators can close their own proposals

#### Privacy Protections
- No personally identifiable information stored on-chain
- Principal addresses are pseudonymous
- Voting decisions are recorded but not disclosed publicly
- Account deactivation preserves privacy while maintaining reputation
- Attestation hashes prevent knowledge proof exposure

#### Attack Vectors and Mitigations

**Sybil Attacks**: Multiple accounts per person
- Mitigation: Each account must be funded separately (natural cost barrier)
- Consideration: May need integration with identity verification systems for critical use cases

**Vote Manipulation**: Creating proposals to farm reputation
- Mitigation: Must be active participant to create proposals
- Mitigation: Consistency bonuses require sustained engagement
- Consideration: Community governance may be needed for proposal quality

**Reputation Gaming**: Exploiting scoring mechanics
- Mitigation: Capped maximum score (1000 points)
- Mitigation: Consistency tracking requires regular participation over time
- Mitigation: Informed voting requires knowledge attestation

**Timestamp Attacks**: Block height manipulation
- Mitigation: Uses block height instead of timestamps
- Mitigation: Consistency window is generous (1000 blocks)

#### Known Limitations

1. **No Reputation Decay**: Inactive participants retain scores indefinitely
2. **No Slashing**: No mechanism to reduce reputation for bad behavior
3. **Attestation Verification**: Knowledge proofs are not automatically verified on-chain
4. **Proposal Quality**: No filtering for spam or low-quality proposals
5. **Vote Privacy**: While pseudonymous, votes are permanently recorded on-chain

### Best Practices for Integration

1. **Do Not** treat reputation scores as financial assets
2. **Do** implement off-chain attestation verification systems
3. **Do** combine with additional identity verification for critical governance
4. **Do** implement rate limiting in front-end applications
5. **Do** educate users about blockchain privacy limitations
6. **Do Not** expose sensitive personal information in proposal descriptions
7. **Do** consider implementing proposal deposit requirements to prevent spam

### Recommended Enhancements

For production deployments, consider adding:
- Reputation decay mechanisms for inactive accounts
- Slashing for verified malicious behavior
- Weighted voting based on reputation levels
- Proposal deposit and refund system
- Off-chain attestation verification integration
- Multi-signature proposal creation for sensitive topics
- Time-locked reputation transfers
- Emergency pause functionality

## Testing

### Run Test Suite

```bash
cd ParticipationIndex_contract
npm test
```

### Run Tests with Coverage

```bash
npm run test:report
```

### Watch Mode (Auto-rerun on changes)

```bash
npm run test:watch
```

### Test Coverage Areas

The contract should be tested for:
- Participant registration and data integrity
- Reputation score calculations with various scenarios
- Consistency streak tracking across block ranges
- Proposal creation and lifecycle management
- Voting mechanics and double-vote prevention
- Attestation submission and linkage
- Milestone achievement triggers
- Account deactivation and reactivation
- Access control on administrative functions
- Edge cases (max scores, zero values, large numbers)

## License

ISC License - See package.json for details

## Contributing

Contributions are welcome. Please:
1. Fork the repository
2. Create a feature branch
3. Add comprehensive tests for new functionality
4. Ensure all tests pass
5. Submit a pull request with detailed description

## Support

For issues, questions, or contributions, please open an issue in the repository.

## Acknowledgments

Built with Clarity smart contract language on the Stacks blockchain, leveraging Bitcoin's security for democratic participation tracking.
