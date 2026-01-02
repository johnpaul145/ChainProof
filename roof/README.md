# ChainProof

A decentralized identity and reputation system built on Stacks, secured by Bitcoin.

## Overview

ChainProof enables users to create verifiable on-chain identities, submit proofs of credentials or achievements, build reputation scores, and establish social connections—all secured by Bitcoin through the Stacks blockchain.

## Features

- **Decentralized Identity**: Create and manage your on-chain identity with username, bio, and avatar
- **Proof Submission**: Submit various types of proofs (education, employment, achievements, certifications)
- **Verification System**: Authorized verifiers can validate submitted proofs
- **Reputation Score**: Build reputation through verified proofs
- **Social Connections**: Connect with other users on-chain
- **Bitcoin Security**: All data is secured by Bitcoin's proof-of-work through Stacks

## Smart Contract Functions

### Identity Management

#### `create-identity`
Create a new on-chain identity.
```clarity
(create-identity "username" u"bio text" "avatar-url")
```

#### `update-identity`
Update your existing identity information.
```clarity
(update-identity "new-username" u"updated bio" "new-avatar-url")
```

#### `get-identity`
Retrieve identity information for a user.
```clarity
(get-identity 'SP...)
```

### Proof System

#### `submit-proof`
Submit a new proof for verification.
```clarity
(submit-proof "proof-type" u"proof-data")
```

#### `verify-proof`
Verify a submitted proof (verifiers only).
```clarity
(verify-proof 'SP... u1)
```

#### `get-proof`
Retrieve a specific proof.
```clarity
(get-proof 'SP... u1)
```

### Social Connections

#### `connect`
Connect with another user.
```clarity
(connect 'SP... "friend")
```

#### `disconnect`
Remove a connection.
```clarity
(disconnect 'SP...)
```

### Admin Functions

#### `add-verifier`
Add a new authorized verifier (owner only).
```clarity
(add-verifier 'SP...)
```

#### `verify-identity`
Mark an identity as verified (owner only).
```clarity
(verify-identity 'SP...)
```

## Development Setup

### Prerequisites

- [Clarinet](https://github.com/hirosystems/clarinet) installed
- Node.js and npm (for frontend development)

### Installation

1. Clone the repository:
```bash
git clone https://github.com/johnpaul145/ChainProof.git
cd chainproof
```

2. Install Clarinet (if not already installed):
```bash
curl -L https://github.com/hirosystems/clarinet/releases/download/v1.7.0/clarinet-linux-x64.tar.gz | tar xz
sudo mv clarinet /usr/local/bin/
```

3. Initialize the project:
```bash
clarinet new chainproof
cd chainproof
```

4. Add the contract to `contracts/chainproof.clar`

5. Configure `Clarinet.toml`:
```toml
[project]
name = "chainproof"
description = "Decentralized identity and reputation system"
authors = ["Your Name <your.email@example.com>"]

[contracts.chainproof]
path = "contracts/chainproof.clar"
```

## Deployment

### Testnet Deployment

1. Configure your testnet account in `settings/Testnet.toml`

2. Deploy to testnet:
```bash
clarinet deploy --testnet
```

### Mainnet Deployment

1. Configure your mainnet account in `settings/Mainnet.toml`

2. Deploy to mainnet:
```bash
clarinet deploy --mainnet
```

## Usage Examples

### Creating an Identity

```clarity
;; Create a new identity
(contract-call? .chainproof create-identity 
  "alice" 
  u"Blockchain developer and crypto enthusiast" 
  "https://avatar.example.com/alice.png")
```

### Submitting a Proof

```clarity
;; Submit an educational proof
(contract-call? .chainproof submit-proof 
  "education" 
  u"Bachelor of Science in Computer Science, MIT, 2020")
```

### Verifying a Proof (as a verifier)

```clarity
;; Verify user's proof
(contract-call? .chainproof verify-proof 'SP2J6ZY48GV1EZ5V2V5RB9MP66SW86PYKKNRV9EJ7 u1)
```

## Architecture

ChainProof uses several Clarity data structures:

- **identities**: Maps principals to identity data
- **proofs**: Maps {owner, proof-id} to proof information
- **verifiers**: Maps authorized verifiers
- **social-connections**: Maps relationships between users

## Error Codes

- `u100`: Owner-only operation
- `u101`: Resource not found
- `u102`: Resource already exists
- `u103`: Unauthorized action
- `u104`: Invalid proof

## Roadmap

- [ ] Cross-chain identity verification
- [ ] NFT-based achievement badges
- [ ] Reputation-weighted governance
- [ ] Integration with major credential providers
- [ ] Mobile app development
- [ ] Privacy-preserving proofs using zero-knowledge