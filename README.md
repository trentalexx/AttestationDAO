# AttestationDAO

Professional capability endorsement platform using stake-weighted peer attestation and immutable reputation accreditation mechanics.

## Overview

AttestationDAO is a decentralized reputation system built on the Stacks blockchain using Clarity smart contracts. The platform enables professionals to build verifiable on-chain reputations through peer endorsements backed by economic stake. Unlike traditional reputation systems, AttestationDAO uses stake-weighted voting to ensure meaningful attestations while preventing Sybil attacks and gaming of the reputation system.

## Features

- **Stake-Weighted Attestations**: Users must stake STX tokens to gain voting power, ensuring attestations carry economic weight
- **Capability Registry**: Create and manage professional skill categories and competencies
- **Peer Endorsement System**: Professionals can endorse each other's capabilities with optional comments
- **Immutable Reputation Scores**: Aggregated reputation metrics stored permanently on-chain
- **Anti-Gaming Mechanisms**: Built-in protections against self-attestation and duplicate endorsements
- **Transparent Scoring**: All attestations and scores are publicly verifiable on the blockchain
- **Flexible Staking**: Users can stake and unstake tokens as needed while maintaining reputation integrity

## Technical Specifications

### Blockchain Platform
- **Network**: Stacks Blockchain
- **Smart Contract Language**: Clarity
- **Version**: 1.0.0

### Key Parameters
- **Minimum Stake**: 1 STX (1,000,000 microSTX)
- **Capability Name Length**: Maximum 50 ASCII characters
- **Description Length**: Maximum 256 UTF-8 characters
- **Comment Length**: Maximum 256 UTF-8 characters

### Data Structures

#### User Stakes
Tracks the amount of STX each user has staked in the contract.

#### Capabilities
Registry of professional capabilities with metadata:
- Unique capability ID
- Name and description
- Creator principal
- Creation block height

#### Attestations
Individual endorsement records containing:
- Attester and attestee principals
- Referenced capability ID
- Stake weight at time of attestation
- Optional comment
- Creation timestamp

#### User Capability Scores
Aggregated reputation metrics:
- Total weighted score
- Number of attestations received

## Installation

### Prerequisites

- [Clarinet](https://github.com/hirosystems/clarinet) - Clarity development environment
- Node.js v16 or higher
- npm or yarn package manager

### Setup

1. Clone the repository:
```bash
git clone <repository-url>
cd AttestationDAO
```

2. Install dependencies:
```bash
cd AttestationDAO_contract
npm install
```

3. Verify installation:
```bash
clarinet --version
```

### Running Tests

Execute the test suite:
```bash
npm test
```

Run tests with coverage and cost analysis:
```bash
npm run test:report
```

Run tests in watch mode:
```bash
npm run test:watch
```

## Usage Examples

### Staking Tokens

Users must stake STX tokens to participate in attestations:

```clarity
;; Stake 5 STX to gain voting power
(contract-call? .AttestationDAO stake u5000000)
```

### Creating a Capability

Define a new professional skill or competency:

```clarity
;; Create a new capability for Solidity development
(contract-call? .AttestationDAO create-capability
  "Solidity Development"
  u"Expert-level smart contract development in Solidity")
```

### Attesting to a Capability

Endorse another user's professional capability:

```clarity
;; Attest to user's Solidity skills (capability-id: 1)
(contract-call? .AttestationDAO attest-capability
  'SP2J6ZY48GV1EZ5V2V5RB9MP66SW86PYKKNRV9EJ7  ;; attestee
  u1  ;; capability-id
  u"Excellent smart contract developer with strong security practices")
```

### Querying User Reputation

Check a user's reputation score for a specific capability:

```clarity
;; Get user's reputation score for capability 1
(contract-call? .AttestationDAO get-user-capability-score
  'SP2J6ZY48GV1EZ5V2V5RB9MP66SW86PYKKNRV9EJ7
  u1)
```

### Checking Stake Balance

View a user's current staked amount:

```clarity
;; Get user's stake
(contract-call? .AttestationDAO get-user-stake
  'SP2J6ZY48GV1EZ5V2V5RB9MP66SW86PYKKNRV9EJ7)
```

### Unstaking Tokens

Withdraw staked tokens:

```clarity
;; Unstake 2 STX
(contract-call? .AttestationDAO unstake u2000000)
```

## Contract Functions Documentation

### Public Functions

#### stake
```clarity
(stake (amount uint)) -> (response bool uint)
```
Stakes STX tokens to gain voting power for attestations.

**Parameters:**
- `amount`: Amount in microSTX to stake (must be > 0)

**Returns:**
- Success: `(ok true)`
- Error codes: `err-invalid-amount` (u107)

**Requirements:** User must have sufficient STX balance

---

#### unstake
```clarity
(unstake (amount uint)) -> (response bool uint)
```
Withdraws previously staked STX tokens.

**Parameters:**
- `amount`: Amount in microSTX to unstake (must be > 0)

**Returns:**
- Success: `(ok true)`
- Error codes: `err-invalid-amount` (u107), `err-insufficient-stake` (u103)

**Requirements:** User must have sufficient staked balance

---

#### create-capability
```clarity
(create-capability (name (string-ascii 50)) (description (string-utf8 256))) -> (response uint uint)
```
Creates a new capability category in the registry.

**Parameters:**
- `name`: ASCII string name for the capability (max 50 characters)
- `description`: UTF-8 description of the capability (max 256 characters)

**Returns:**
- Success: `(ok capability-id)` - Returns the newly created capability ID
- Error codes: None (always succeeds if parameters are valid)

---

#### attest-capability
```clarity
(attest-capability (attestee principal) (capability-id uint) (comment (string-utf8 256))) -> (response uint uint)
```
Creates a stake-weighted attestation for a user's capability.

**Parameters:**
- `attestee`: Principal address of the user being endorsed
- `capability-id`: ID of the capability being attested
- `comment`: Optional UTF-8 comment (max 256 characters)

**Returns:**
- Success: `(ok attestation-id)` - Returns the newly created attestation ID
- Error codes:
  - `err-invalid-capability` (u105) - Capability doesn't exist
  - `err-insufficient-stake` (u103) - Attester has insufficient stake
  - `err-self-attestation` (u104) - Cannot attest to oneself
  - `err-already-exists` (u102) - Attestation already exists for this combination

**Requirements:**
- Attester must have at least minimum stake (1 STX)
- Capability must exist
- Attester and attestee must be different
- Attester cannot have previously attested this capability for this user

---

### Read-Only Functions

#### get-user-stake
```clarity
(get-user-stake (user principal)) -> (response uint uint)
```
Returns the amount of STX staked by a user.

**Returns:** `(ok amount)` - Stake amount in microSTX

---

#### get-capability
```clarity
(get-capability (capability-id uint)) -> (response (optional {...}) uint)
```
Retrieves capability details by ID.

**Returns:** `(ok (some capability-data))` or `(ok none)` if not found

---

#### get-attestation
```clarity
(get-attestation (attestation-id uint)) -> (response (optional {...}) uint)
```
Retrieves attestation details by ID.

**Returns:** `(ok (some attestation-data))` or `(ok none)` if not found

---

#### get-user-capability-score
```clarity
(get-user-capability-score (user principal) (capability-id uint)) -> (response (optional {...}) uint)
```
Returns aggregated reputation score for a user's specific capability.

**Returns:** `(ok (some {total-score: uint, attestation-count: uint}))` or `(ok none)`

---

#### has-attested
```clarity
(has-attested (attester principal) (attestee principal) (capability-id uint)) -> (response bool uint)
```
Checks if an attestation already exists between two users for a capability.

**Returns:** `(ok true)` or `(ok false)`

---

#### get-next-capability-id
```clarity
(get-next-capability-id) -> (response uint uint)
```
Returns the next capability ID to be assigned.

---

#### get-next-attestation-id
```clarity
(get-next-attestation-id) -> (response uint uint)
```
Returns the next attestation ID to be assigned.

---

## Error Codes

| Code | Constant | Description |
|------|----------|-------------|
| u100 | err-owner-only | Reserved for owner-only operations |
| u101 | err-not-found | Requested resource not found |
| u102 | err-already-exists | Attestation already exists for this combination |
| u103 | err-insufficient-stake | User has insufficient staked balance |
| u104 | err-self-attestation | Users cannot attest to themselves |
| u105 | err-invalid-capability | Referenced capability does not exist |
| u106 | err-unauthorized | Unauthorized operation |
| u107 | err-invalid-amount | Invalid stake/unstake amount (must be > 0) |

## Deployment Guide

### Testnet Deployment

1. Configure Clarinet for testnet:
```bash
clarinet integrate
```

2. Deploy the contract:
```bash
clarinet deployments generate --testnet
clarinet deployments apply --testnet
```

3. Verify deployment:
```bash
clarinet console --testnet
```

### Mainnet Deployment

1. Review and audit the contract code thoroughly
2. Configure mainnet deployment settings in `Clarinet.toml`
3. Generate deployment plan:
```bash
clarinet deployments generate --mainnet
```

4. Review the deployment plan carefully
5. Deploy to mainnet:
```bash
clarinet deployments apply --mainnet
```

6. Verify contract on Stacks Explorer

### Post-Deployment Steps

1. Record the deployed contract address
2. Verify all public functions are accessible
3. Test with small amounts before encouraging production use
4. Set up monitoring for contract events
5. Document the contract address for frontend integration

## Security Considerations

### Auditing Recommendations

- Conduct thorough security audits before mainnet deployment
- Review all arithmetic operations for potential overflow/underflow
- Test edge cases extensively, especially around staking mechanics
- Verify access controls and permission checks

### Known Security Features

1. **Anti-Self-Attestation**: Users cannot endorse themselves, preventing reputation inflation
2. **Duplicate Prevention**: The contract prevents multiple attestations from the same user for the same capability
3. **Stake Requirements**: Minimum stake requirements prevent spam and Sybil attacks
4. **Immutable Records**: Attestations cannot be deleted or modified once created
5. **Transparent Scoring**: All scores are calculated on-chain and publicly verifiable

### Potential Risks

1. **Stake Locking**: Users with active attestations may want to maintain stakes
2. **Reputation Permanence**: Attestations cannot be revoked or removed
3. **Collusion Risk**: Users could potentially collude to inflate reputation scores
4. **Stake Weight Timing**: Attestation weight is locked at creation time, not updated if attester's stake changes

### Best Practices for Users

1. Only attest to capabilities you have personally verified
2. Maintain sufficient stake to ensure your attestations carry weight
3. Review capability definitions carefully before creating or attesting
4. Keep private keys secure as attestations are permanent and tied to your principal
5. Consider the economic implications of staking before committing funds

## Development Workflow

### Project Structure

```
AttestationDAO/
├── README.md
└── AttestationDAO_contract/
    ├── contracts/
    │   └── AttestationDAO.clar
    ├── tests/
    ├── package.json
    ├── tsconfig.json
    └── .vscode/
        ├── settings.json
        └── tasks.json
```

### Adding Features

1. Create a new branch for your feature
2. Modify the contract in `contracts/AttestationDAO.clar`
3. Add comprehensive tests
4. Run the test suite to ensure no regressions
5. Update documentation as needed
6. Submit a pull request for review

## Contributing

Contributions are welcome! Please follow these guidelines:

1. Fork the repository
2. Create a feature branch
3. Write tests for new functionality
4. Ensure all tests pass
5. Follow Clarity coding best practices
6. Submit a pull request with a clear description

## License

ISC License

## Support and Resources

### Stacks Resources
- [Stacks Documentation](https://docs.stacks.co/)
- [Clarity Language Reference](https://docs.stacks.co/clarity/)
- [Clarinet Documentation](https://docs.hiro.so/clarinet/)

### Community
- [Stacks Discord](https://discord.gg/stacks)
- [Stacks Forum](https://forum.stacks.org/)

## Roadmap

Potential future enhancements:

- Capability categories and hierarchies
- Time-weighted reputation decay mechanisms
- Delegation of attestation rights
- Multi-signature attestations for organizations
- Reputation portability across contracts
- Integration with decentralized identity systems
- Governance mechanisms for disputed attestations

## Acknowledgments

Built on the Stacks blockchain using Clarity smart contract language. Inspired by decentralized reputation systems and stake-weighted governance models.
