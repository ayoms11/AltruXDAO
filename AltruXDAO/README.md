# AltruX DAO

**Decentralized Philanthropic Coordination Platform**

AltruX DAO is a blockchain-based decentralized autonomous organization that enables philanthropists to coordinate charitable donations through democratic voting mechanisms. Built on the Stacks blockchain using Clarity smart contracts, AltruX DAO ensures transparent, community-driven charitable giving.

## 🌟 Features

- **Democratic Governance**: Community voting on charitable initiatives
- **Transparent Operations**: All transactions and votes recorded on-chain
- **Donor Registration**: Verified philanthropist participation system
- **Initiative Proposals**: Community members can propose charitable causes
- **Automated Fund Distribution**: Smart contract-based disbursement to approved charities
- **Token-Based Donations**: Fungible token system for tracking contributions

## 🏗️ Architecture

### Core Components

1. **Charity Token System**: Fungible token (`altrux-token`) representing donation commitments
2. **Donor Registry**: Verified list of participating philanthropists
3. **Initiative Management**: Proposal creation, voting, and execution system
4. **Democratic Voting**: Time-bounded polling with favor/against mechanics

### Smart Contract Structure

```clarity
;; Core Data Structures
- charity-token (fungible token)
- donor-registry (principal → bool)
- charity-initiatives (initiative data)
- donor-ballots (voting records)
```

## 🚀 Getting Started

### Prerequisites

- Stacks wallet (Hiro Wallet, Xverse, etc.)
- STX tokens for transaction fees
- Basic understanding of Stacks blockchain

### Deployment

1. Deploy the contract to Stacks blockchain
2. Initialize the contract with proper permissions
3. Begin donor registration process

## 📋 User Guide

### For Philanthropists

#### 1. Register as a Donor
```clarity
(contract-call? .altrux-dao register-donor)
```
- Registers your principal as a verified donor
- Enables participation in voting and initiative creation
- One-time registration process

#### 2. Make Donations
```clarity
(contract-call? .altrux-dao make-donation u1000)
```
- Mint charity tokens representing your donation commitment
- Tokens remain in your wallet until initiatives are approved
- Amount specified in micro-units

#### 3. Propose Charitable Initiatives
```clarity
(contract-call? .altrux-dao launch-initiative u500 'SP2J6ZY48GV1EZ5V2V5RB9MP66SW86PYKKNRV9EJ7)
```
- Propose specific charitable causes for community consideration
- Specify donation amount and recipient charity address
- Initiative enters 144-block voting period (~24 hours)

#### 4. Vote on Initiatives
```clarity
(contract-call? .altrux-dao cast-ballot u1 true)
```
- Vote in favor (`true`) or against (`false`) proposed initiatives
- One vote per donor per initiative
- Voting closes automatically after polling period

### For Initiative Organizers

#### 5. Execute Approved Initiatives
```clarity
(contract-call? .altrux-dao disburse-funds u1)
```
- Disburse funds to approved charitable recipients
- Requires majority approval and sufficient DAO funds
- Automatically marks initiative as completed

## 🔍 Read-Only Functions

### Check Donor Status
```clarity
(contract-call? .altrux-dao is-donor 'SP2J6ZY48GV1EZ5V2V5RB9MP66SW86PYKKNRV9EJ7)
```

### View DAO Treasury Balance
```clarity
(contract-call? .altrux-dao get-charity-balance)
```

### Monitor Initiative Progress
```clarity
(contract-call? .altrux-dao get-initiative-status u1)
```
Returns initiative details including:
- Organizer address
- Donation amount
- Charity recipient
- Vote counts (favor/against)
- Polling end block
- Disbursement status

## 🛡️ Security Features

### Access Control
- **Donor Verification**: Only registered donors can participate
- **Vote Integrity**: One vote per donor per initiative
- **Fund Security**: Tokens locked until initiative approval

### Validation Mechanisms
- **Polling Period Enforcement**: Votes only accepted during active periods
- **Duplicate Vote Prevention**: Blockchain-enforced single voting
- **Majority Requirement**: Favor votes must exceed against votes
- **Fund Availability Check**: Ensures sufficient treasury before disbursement
