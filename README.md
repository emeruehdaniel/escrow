# Freelancer Escrow Service

A secure, blockchain-based escrow platform for freelance work contracts with milestone-based payments and dispute resolution.

## Overview

The Freelancer Escrow Service provides a trustless environment for clients and freelancers to engage in project-based work with automated payment protection and transparent dispute resolution mechanisms.

## Features

- **Smart Contract Escrow**: Secure fund holding until work completion
- **Milestone-Based Payments**: Release payments as deliverables are completed
- **Dispute Resolution**: Built-in moderation system for conflict resolution
- **Project Management**: Complete lifecycle tracking from contract to payment
- **Transparent Operations**: All transactions and reviews are publicly verifiable

## Core Functions

### Contract Management
- `create-project-contract`: Establish new freelance project agreements
- `fund-escrow`: Deposit project funds into secure escrow
- `is-contract-valid`: Verify contract status and timeline validity

### Work & Payment Flow
- `submit-deliverable`: Freelancers submit completed work for review
- `review-deliverable`: Moderator approval system for work quality
- `get-contract`: Access project details and payment information

## Getting Started

### Prerequisites
- Stacks wallet with STX tokens
- Clear project requirements and timeline
- Access to Stacks testnet or mainnet

### For Clients
1. Define project scope and budget requirements
2. Create contract using `create-project-contract`
3. Fund escrow with milestone payments
4. Review and approve submitted work

### For Freelancers
1. Agree to project terms with client
2. Complete work according to specifications
3. Submit deliverables through `submit-deliverable`
4. Receive payment upon approval

### Usage Example
```clarity
;; Client creates a new project contract
(contract-call? .escrow-service create-project-contract u5000 u1250 u4320) ;; 30 days

;; Client funds the escrow
(contract-call? .escrow-service fund-escrow u1)

;; Freelancer submits completed work
(contract-call? .escrow-service submit-deliverable u1 u1250 "Website homepage completed with responsive design")

;; Platform moderator reviews and approves
(contract-call? .escrow-service review-deliverable u1 u1 true)
```

## Contract Architecture

The service operates on two primary data structures:
- **Project Contracts**: Manage project budgets, timelines, and client relationships
- **Work Deliverables**: Track submitted work, reviews, and payment approvals

## Key Benefits

### For Clients
- **Payment Protection**: Funds held securely until work is satisfactory
- **Quality Assurance**: Review system ensures deliverable standards
- **Transparent Process**: Complete visibility into project progress
- **Dispute Resolution**: Built-in moderation for conflict resolution

### For Freelancers
- **Payment Security**: Guaranteed payment for approved work
- **Clear Expectations**: Well-defined project scope and milestones
- **Fair Review Process**: Transparent evaluation system
- **Professional Platform**: Established framework for client relationships

## Security Features

- Escrow funds are held in smart contract until release conditions are met
- Only authorized platform moderators can approve payments
- Automatic contract expiry prevents indefinite fund holds
- Secure STX transfers protect against payment fraud

## Supported Project Types

- Web Development & Design
- Mobile App Development  
- Content Creation & Writing
- Graphic Design & Branding
- Digital Marketing Services
- Data Analysis & Research
- Software Development
- Consulting Services

## Fee Structure

The platform operates on a transparent fee model with all costs clearly defined upfront. Moderator services and platform maintenance are supported through minimal transaction fees.
