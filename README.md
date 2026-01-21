# QuantumProof

Next-generation security protocol tracking quantum-proof algorithm adoption, post-classical encryption migration, and cryptographic infrastructure future-proofing metrics on the Stacks blockchain.

## Table of Contents

- [Overview](#overview)
- [Features](#features)
- [Technical Specifications](#technical-specifications)
- [Installation](#installation)
- [Usage Examples](#usage-examples)
- [Contract Functions](#contract-functions)
- [Deployment Guide](#deployment-guide)
- [Security Notes](#security-notes)
- [License](#license)

## Overview

QuantumProof is a decentralized protocol built on the Stacks blockchain designed to track and manage the transition from classical cryptographic systems to quantum-resistant alternatives. As quantum computing advances threaten current encryption standards, organizations need a transparent and immutable way to document their migration progress toward post-quantum cryptography.

This smart contract provides:
- Organization registration and tracking
- Quantum-resistant algorithm adoption monitoring
- Encryption migration workflow management
- Infrastructure readiness assessments
- Global adoption statistics

## Features

### Organization Management
- Register organizations with unique identifiers
- Track readiness scores and migration status
- Monitor algorithm adoption counts per organization

### Quantum-Resistant Algorithm Registry
Supports NIST-approved and candidate post-quantum algorithms:

| ID | Algorithm | Category | NIST Approved |
|----|-----------|----------|---------------|
| 1 | CRYSTALS-Kyber | Key Encapsulation | Yes |
| 2 | CRYSTALS-Dilithium | Digital Signature | Yes |
| 3 | FALCON | Digital Signature | Yes |
| 4 | SPHINCS+ | Digital Signature | Yes |
| 5 | BIKE | Key Encapsulation | No |
| 6 | Classic McEliece | Key Encapsulation | No |

### Migration Tracking
- Record migration from legacy algorithms to quantum-proof alternatives
- Track migration status through defined phases
- Maintain detailed migration history with timestamps

### Infrastructure Assessment
- Evaluate hardware, software, and personnel readiness
- Calculate overall readiness scores (0-100 scale)
- Track assessment history per organization

### Global Statistics
- Total registered organizations
- Completed migrations count
- Registered algorithms count

## Technical Specifications

| Specification | Value |
|---------------|-------|
| Blockchain | Stacks |
| Language | Clarity |
| Clarity Version | 3 |
| Contract Version | 1.0.0 |
| Epoch | Latest |

### Migration Status Codes

| Code | Status |
|------|--------|
| 0 | Not Started |
| 1 | Planning |
| 2 | In Progress |
| 3 | Testing |
| 4 | Completed |

### Error Codes

| Code | Error |
|------|-------|
| u100 | Not Authorized |
| u101 | Already Registered |
| u102 | Not Found |
| u103 | Invalid Status |
| u104 | Invalid Algorithm |
| u105 | Invalid Score |
| u106 | Migration In Progress |
| u107 | No Migration Active |

## Installation

### Prerequisites

- [Clarinet](https://github.com/hirosystems/clarinet) (v2.0.0 or later)
- [Stacks CLI](https://docs.stacks.co/docs/stacks-cli) (optional, for deployment)
- Node.js v18+ (optional, for testing frameworks)

### Setup

1. Clone the repository:

```bash
git clone https://github.com/your-org/QuantumProof.git
cd QuantumProof
```

2. Navigate to the contract directory:

```bash
cd QuantumProof_contract
```

3. Install dependencies and verify the setup:

```bash
clarinet check
```

4. Run the test suite:

```bash
clarinet test
```

## Usage Examples

### Register an Organization

```clarity
;; Register your organization
(contract-call? .QuantumProof register-organization "Acme Security Corp")
```

### Initialize Algorithm Registry (Admin Only)

```clarity
;; Initialize the quantum-resistant algorithm registry
(contract-call? .QuantumProof initialize-algorithms)
```

### Adopt a Quantum-Proof Algorithm

```clarity
;; Adopt CRYSTALS-Kyber (algorithm ID: 1)
(contract-call? .QuantumProof adopt-algorithm u1 "Implemented in key exchange module v2.0")

;; Adopt CRYSTALS-Dilithium (algorithm ID: 2)
(contract-call? .QuantumProof adopt-algorithm u2 "Digital signatures for all API endpoints")
```

### Start a Migration Process

```clarity
;; Migrate from RSA-2048 to CRYSTALS-Kyber
(contract-call? .QuantumProof start-migration
    "RSA-2048"
    u1
    "Phase 1: Internal systems migration")
```

### Update Migration Status

```clarity
;; Update migration to testing phase (status: 3)
(contract-call? .QuantumProof update-migration-status
    u1
    u3
    "All unit tests passing, starting integration tests")

;; Complete the migration (status: 4)
(contract-call? .QuantumProof update-migration-status
    u1
    u4
    "Migration completed successfully")
```

### Submit Infrastructure Assessment

```clarity
;; Submit readiness scores (0-100 scale)
(contract-call? .QuantumProof submit-infrastructure-assessment
    u85  ;; hardware-readiness
    u90  ;; software-readiness
    u70) ;; personnel-readiness
;; Returns overall score: (85 + 90 + 70) / 3 = 81
```

### Query Organization Data

```clarity
;; Get organization details
(contract-call? .QuantumProof get-organization 'SP2J6ZY48GV1EZ5V2V5RB9MP66SW86PYKKNRV9EJ7)

;; Check algorithm adoption
(contract-call? .QuantumProof has-adopted-algorithm
    'SP2J6ZY48GV1EZ5V2V5RB9MP66SW86PYKKNRV9EJ7
    u1)

;; Get infrastructure scores
(contract-call? .QuantumProof get-infrastructure-scores
    'SP2J6ZY48GV1EZ5V2V5RB9MP66SW86PYKKNRV9EJ7)

;; Get global statistics
(contract-call? .QuantumProof get-global-stats)
```

## Contract Functions

### Public Functions

#### `initialize-algorithms`
Initializes the quantum-resistant algorithm registry with predefined algorithms.
- **Access**: Admin only
- **Returns**: `(response bool uint)`

#### `register-organization (name (string-ascii 64))`
Registers a new organization in the protocol.
- **Parameters**: `name` - Organization name (max 64 ASCII characters)
- **Returns**: `(response bool uint)`

#### `adopt-algorithm (algorithm-id uint) (implementation-details (string-ascii 256))`
Records adoption of a quantum-proof algorithm.
- **Parameters**:
  - `algorithm-id` - ID of the algorithm (1-6)
  - `implementation-details` - Description of implementation
- **Returns**: `(response bool uint)`

#### `start-migration (from-algorithm (string-ascii 64)) (to-algorithm-id uint) (notes (string-ascii 256))`
Initiates a cryptographic migration process.
- **Parameters**:
  - `from-algorithm` - Name of legacy algorithm
  - `to-algorithm-id` - Target quantum-proof algorithm ID
  - `notes` - Migration notes
- **Returns**: `(response uint uint)` - Returns migration ID on success

#### `update-migration-status (migration-id uint) (new-status uint) (notes (string-ascii 256))`
Updates the status of an ongoing migration.
- **Parameters**:
  - `migration-id` - ID of the migration record
  - `new-status` - New status code (0-4)
  - `notes` - Status update notes
- **Returns**: `(response bool uint)`

#### `submit-infrastructure-assessment (hardware-readiness uint) (software-readiness uint) (personnel-readiness uint)`
Submits infrastructure readiness assessment scores.
- **Parameters**: All scores must be 0-100
  - `hardware-readiness` - Hardware preparation score
  - `software-readiness` - Software compatibility score
  - `personnel-readiness` - Team training/readiness score
- **Returns**: `(response uint uint)` - Returns overall score

#### `transfer-admin (new-admin principal)`
Transfers administrative rights to a new principal.
- **Access**: Admin only
- **Parameters**: `new-admin` - New administrator principal
- **Returns**: `(response bool uint)`

### Read-Only Functions

#### `get-organization (org principal)`
Returns organization details including name, registration date, readiness score, and migration status.

#### `get-algorithm-adoption (org principal) (algorithm-id uint)`
Returns algorithm adoption details for a specific organization and algorithm.

#### `get-migration-record (org principal) (migration-id uint)`
Returns detailed migration record including timestamps and status.

#### `get-infrastructure-scores (org principal)`
Returns infrastructure assessment scores for an organization.

#### `get-algorithm-info (algorithm-id uint)`
Returns algorithm metadata including name, category, and NIST approval status.

#### `get-global-stats`
Returns global protocol statistics (total organizations, migrations, algorithms).

#### `get-org-migration-count (org principal)`
Returns the total number of migrations for an organization.

#### `has-adopted-algorithm (org principal) (algorithm-id uint)`
Returns boolean indicating if an organization has adopted a specific algorithm.

#### `get-admin`
Returns the current contract administrator principal.

#### `get-readiness-score (org principal)`
Returns the readiness score for an organization.

## Deployment Guide

### Local Development (Devnet)

1. Start a local Clarinet console:

```bash
cd QuantumProof_contract
clarinet console
```

2. Deploy and test interactively in the REPL.

### Testnet Deployment

1. Configure your testnet account in `Clarinet.toml` or use the Stacks CLI.

2. Generate deployment plan:

```bash
clarinet deployments generate --testnet
```

3. Apply the deployment:

```bash
clarinet deployments apply --testnet
```

### Mainnet Deployment

1. Ensure thorough testing on testnet before mainnet deployment.

2. Generate mainnet deployment plan:

```bash
clarinet deployments generate --mainnet
```

3. Review the deployment plan carefully.

4. Apply the deployment:

```bash
clarinet deployments apply --mainnet
```

5. After deployment, initialize the algorithm registry:

```clarity
(contract-call? .QuantumProof initialize-algorithms)
```

### Post-Deployment Verification

1. Verify contract deployment:

```bash
stx get_contract_source <deployer-address>.QuantumProof --testnet
```

2. Test basic functionality:

```clarity
(contract-call? .QuantumProof get-global-stats)
(contract-call? .QuantumProof get-algorithm-info u1)
```

## Security Notes

### Access Control
- Administrative functions (`initialize-algorithms`, `transfer-admin`) are restricted to the contract deployer by default
- Organizations can only modify their own records
- Algorithm adoption and migration records are append-only for audit purposes

### Input Validation
- All algorithm IDs are validated against the supported range (1-6)
- Migration status codes are validated (0-4)
- Readiness scores are capped at 100 to prevent overflow
- String inputs are length-limited to prevent storage abuse

### Best Practices
- The contract deployer should transfer admin rights to a multisig wallet for production use
- Organizations should verify their registration before recording sensitive migration data
- Regular infrastructure assessments should be submitted to maintain accurate readiness scores

### Known Limitations
- Migration history cannot be deleted (by design, for audit trail)
- Organizations cannot be unregistered once registered
- Algorithm registry is fixed at 6 algorithms; extending requires contract upgrade

### Audit Recommendations
- Conduct a professional security audit before mainnet deployment
- Review all admin functions and ensure proper access controls
- Test edge cases for score calculations and status transitions

## License

This project is licensed under the MIT License. See the LICENSE file for details.

---

For questions, issues, or contributions, please open an issue on the project repository.
