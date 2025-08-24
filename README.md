# ZoningVote

A decentralized voting system smart contract for zoning change approval built on the Stacks blockchain using Clarity.

## Overview

ZoningVote enables transparent, secure, and immutable voting on zoning proposals within municipal or community governance systems. The contract provides a complete framework for creating proposals, managing authorized voters, casting votes, and tracking results with built-in security measures.

## Features

- **Proposal Management**: Create and manage zoning change proposals with customizable voting periods
- **Authorization Control**: Admin-controlled voter authorization system
- **Secure Voting**: One-vote-per-proposal mechanism with duplicate vote prevention
- **Transparent Results**: Public access to proposal details and voting results
- **Time-bound Voting**: Automatic voting period enforcement based on block height
- **Administrative Controls**: Proposal closure capabilities for creators and admins
- **Vote Tracking**: Complete audit trail of all votes cast

## Technical Specifications

- **Blockchain**: Stacks
- **Language**: Clarity 2.0
- **Epoch**: 2.5
- **Contract Version**: 1.0.0

### Contract Architecture

The smart contract implements three main data structures:

1. **Proposals Map**: Stores proposal metadata including title, description, vote counts, and timing
2. **Votes Map**: Tracks individual votes cast by voters on specific proposals
3. **Authorized Voters Map**: Maintains the list of principals authorized to vote

## Installation

### Prerequisites

- Node.js (v16 or higher)
- Clarinet CLI
- Git

### Setup

1. Clone the repository:
```bash
git clone <repository-url>
cd ZoningVote
```

2. Navigate to the contract directory:
```bash
cd ZoningVote_contract
```

3. Install dependencies:
```bash
npm install
```

4. Run tests to verify installation:
```bash
npm test
```

## Usage Examples

### Deploy the Contract

```bash
clarinet deploy
```

### Authorize a Voter

```clarity
(contract-call? .ZoningVote add-authorized-voter 'SP2J6ZY48GV1EZ5V2V5RB9MP66SW86PYKKNRV9EJ7)
```

### Create a Proposal

```clarity
(contract-call? .ZoningVote create-proposal 
    "Rezone Downtown Area" 
    "Proposal to change downtown area from residential to mixed-use commercial/residential" 
    u1000) ;; 1000 blocks voting duration
```

### Cast a Vote

```clarity
;; Vote YES (true) on proposal ID 1
(contract-call? .ZoningVote cast-vote u1 true)

;; Vote NO (false) on proposal ID 1  
(contract-call? .ZoningVote cast-vote u1 false)
```

### Check Proposal Results

```clarity
(contract-call? .ZoningVote get-proposal-results u1)
```

## Contract Functions

### Public Functions

#### Administrative Functions

- **`add-authorized-voter`** `(voter: principal) -> (response bool uint)`
  - Adds a principal to the authorized voters list
  - **Access**: Admin only
  - **Parameters**: `voter` - Principal to authorize

- **`remove-authorized-voter`** `(voter: principal) -> (response bool uint)`
  - Removes a principal from the authorized voters list  
  - **Access**: Admin only
  - **Parameters**: `voter` - Principal to deauthorize

#### Proposal Management

- **`create-proposal`** `(title: string-ascii 100, description: string-ascii 500, voting-duration: uint) -> (response uint uint)`
  - Creates a new zoning proposal
  - **Access**: Authorized voters only
  - **Parameters**: 
    - `title` - Proposal title (max 100 characters)
    - `description` - Proposal description (max 500 characters)  
    - `voting-duration` - Voting period in blocks
  - **Returns**: Proposal ID

- **`close-proposal`** `(proposal-id: uint) -> (response bool uint)`
  - Manually closes an active proposal
  - **Access**: Proposal creator or admin
  - **Parameters**: `proposal-id` - ID of proposal to close

#### Voting Functions

- **`cast-vote`** `(proposal-id: uint, vote: bool) -> (response bool uint)`
  - Casts a vote on an active proposal
  - **Access**: Authorized voters only
  - **Parameters**: 
    - `proposal-id` - ID of proposal to vote on
    - `vote` - true for YES, false for NO
  - **Restrictions**: One vote per voter per proposal

### Read-Only Functions

- **`get-proposal`** `(proposal-id: uint) -> (optional {...})`
  - Retrieves complete proposal details

- **`get-proposal-results`** `(proposal-id: uint) -> (response {...} uint)`
  - Gets voting results and outcome for a proposal

- **`has-voted`** `(proposal-id: uint, voter: principal) -> bool`
  - Checks if a voter has cast a vote on a proposal

- **`get-vote`** `(proposal-id: uint, voter: principal) -> (optional {...})`
  - Retrieves a specific voter's vote on a proposal

- **`is-authorized-voter`** `(voter: principal) -> bool`
  - Checks if a principal is authorized to vote

- **`get-proposal-counter`** `() -> uint`
  - Returns the total number of proposals created

- **`get-contract-admin`** `() -> principal`
  - Returns the contract administrator principal

## Testing

Run the test suite:

```bash
npm test
```

Run tests with coverage report:

```bash
npm run test:report
```

Watch mode for development:

```bash
npm run test:watch
```

## Deployment Guide

### Local Development

1. Start Clarinet console:
```bash
clarinet console
```

2. Deploy contract in console:
```clarity
::deploy_contract
```

### Testnet Deployment

1. Configure testnet settings in `settings/Testnet.toml`

2. Deploy to testnet:
```bash
clarinet deploy --testnet
```

### Mainnet Deployment

1. Configure mainnet settings in `settings/Mainnet.toml`

2. Deploy to mainnet:
```bash
clarinet deploy --mainnet
```

## Security Notes

### Built-in Security Features

- **Authorization Control**: Only pre-approved principals can vote
- **Duplicate Vote Prevention**: Smart contract prevents multiple votes from the same voter
- **Time-bound Voting**: Proposals automatically become invalid after the voting period
- **Admin Controls**: Secure administrative functions with owner-only access
- **Immutable Votes**: Once cast, votes cannot be changed or deleted

### Security Considerations

- **Admin Key Management**: Secure the admin principal's private key
- **Voter Authorization**: Carefully vet authorized voters before adding them
- **Proposal Validation**: Review proposal content before creation
- **Network Considerations**: Be aware of potential MEV and front-running on proposal creation

### Error Codes

- `u100`: Owner only function called by non-owner
- `u101`: Caller not authorized to perform action  
- `u102`: Proposal not found
- `u103`: Voter has already voted on this proposal
- `u104`: Voting period has ended
- `u105`: Invalid proposal data
- `u106`: Proposal already exists

## License

This project is licensed under the ISC License.

## Contributing

1. Fork the repository
2. Create a feature branch
3. Make your changes
4. Add tests for new functionality
5. Ensure all tests pass
6. Submit a pull request

## Support

For questions, issues, or contributions, please open an issue in the project repository.