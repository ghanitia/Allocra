# Allocra Smart Contract

A decentralized resource allocation and management system built on the Stacks blockchain using Clarity smart contract language.

## Overview

Allocra is a smart contract that enables users to create, manage, and distribute resource allocations in a decentralized manner. The contract provides a robust framework for resource management with fine-grained permission controls, user statistics tracking, and comprehensive safety features.

## Features

### Core Functionality
- **Resource Allocation Creation**: Create named resource pools with specified amounts
- **Controlled Distribution**: Allocate resources from pools with permission-based access
- **Permission Management**: Grant and revoke allocation permissions to specific users
- **User Statistics**: Track allocation history and totals per user
- **Allocation Status Control**: Activate/deactivate allocations as needed

### Security & Safety
- **Access Control**: Owner-based permissions and user-specific allocation limits
- **Input Validation**: Comprehensive validation of all inputs and parameters
- **Emergency Controls**: Contract-wide pause/unpause functionality
- **Error Handling**: Detailed error codes for all failure scenarios

## Smart Contract Architecture

### Data Structures

#### Allocations Map
```clarity
{
  allocation-id: uint,
  owner: principal,
  resource-type: (string-ascii 64),
  amount: uint,
  allocated-amount: uint,
  created-at: uint,
  active: bool
}
```

#### User Allocations Map
```clarity
{
  user: principal,
  allocation-count: uint,
  total-allocated: uint
}
```

#### Allocation Permissions Map
```clarity
{
  allocation-id: uint,
  user: principal,
  can-allocate: bool,
  allocation-limit: uint
}
```

## Functions Reference

### Read-Only Functions

#### `get-allocation`
Retrieves allocation details by ID.
```clarity
(get-allocation (allocation-id uint)) -> (optional allocation-data)
```

#### `get-user-stats`
Returns user statistics including allocation count and total allocated amounts.
```clarity
(get-user-stats (user principal)) -> user-stats
```

#### `get-total-allocations`
Returns the total number of allocations created.
```clarity
(get-total-allocations) -> uint
```

#### `is-contract-paused`
Checks if the contract is currently paused.
```clarity
(is-contract-paused) -> bool
```

#### `get-permission`
Retrieves permission details for a user on a specific allocation.
```clarity
(get-permission (allocation-id uint) (user principal)) -> (optional permission-data)
```

#### `is-contract-owner`
Checks if a user is the contract owner.
```clarity
(is-contract-owner (user principal)) -> bool
```

### Public Functions

#### `create-allocation`
Creates a new resource allocation.
```clarity
(create-allocation (resource-type (string-ascii 64)) (amount uint)) -> (response uint uint)
```

**Parameters:**
- `resource-type`: String identifier for the resource type (max 64 characters)
- `amount`: Total amount of resources to allocate

**Returns:** Allocation ID on success

#### `allocate-resource`
Allocates resources from an existing allocation.
```clarity
(allocate-resource (allocation-id uint) (allocate-amount uint)) -> (response bool uint)
```

**Parameters:**
- `allocation-id`: ID of the allocation to allocate from
- `allocate-amount`: Amount to allocate

**Requirements:**
- Allocation must be active
- Sufficient resources must be available
- User must have permission (owner or granted permission)

#### `grant-permission`
Grants allocation permission to a user.
```clarity
(grant-permission (allocation-id uint) (user principal) (allocation-limit uint)) -> (response bool uint)
```

**Parameters:**
- `allocation-id`: ID of the allocation
- `user`: Principal to grant permission to
- `allocation-limit`: Maximum amount the user can allocate per transaction

**Requirements:**
- Only allocation owner can grant permissions

#### `revoke-permission`
Revokes allocation permission from a user.
```clarity
(revoke-permission (allocation-id uint) (user principal)) -> (response bool uint)
```

**Requirements:**
- Only allocation owner can revoke permissions

#### `deactivate-allocation`
Deactivates an allocation, preventing further resource allocation.
```clarity
(deactivate-allocation (allocation-id uint)) -> (response bool uint)
```

**Requirements:**
- Only allocation owner can deactivate

#### `pause-contract`
Pauses the entire contract, preventing most operations.
```clarity
(pause-contract) -> (response bool uint)
```

**Requirements:**
- Only contract owner can pause

#### `unpause-contract`
Unpauses the contract, resuming normal operations.
```clarity
(unpause-contract) -> (response bool uint)
```

**Requirements:**
- Only contract owner can unpause

## Error Codes

| Code | Constant | Description |
|------|----------|-------------|
| u100 | err-owner-only | Only contract owner can perform this action |
| u101 | err-not-found | Allocation not found |
| u102 | err-insufficient-balance | Insufficient resources available |
| u103 | err-invalid-amount | Invalid amount specified |
| u104 | err-allocation-exists | Allocation already exists |
| u105 | err-unauthorized | User not authorized for this action |
| u106 | - | Contract is paused |
| u107 | - | Resource type string too long |
| u108 | - | Allocation is inactive |

## Usage Examples

### Creating an Allocation
```clarity
;; Create a compute resource allocation with 1000 units
(contract-call? .allocra create-allocation "compute-hours" u1000)
```

### Allocating Resources
```clarity
;; Allocate 50 units from allocation ID 1
(contract-call? .allocra allocate-resource u1 u50)
```

### Granting Permissions
```clarity
;; Grant user permission to allocate up to 100 units from allocation ID 1
(contract-call? .allocra grant-permission u1 'SP1234...ABCD u100)
```

### Querying Allocation Status
```clarity
;; Get details for allocation ID 1
(contract-call? .allocra get-allocation u1)
```

## Security Considerations

### Access Control
- **Allocation Ownership**: Only allocation creators can manage permissions and deactivate their allocations
- **Contract Ownership**: Only the contract deployer can pause/unpause the contract
- **Permission-Based Access**: Users can only allocate resources if they're the owner or have been granted explicit permission

### Input Validation
- All amounts must be greater than zero
- Resource type strings are limited to 64 characters
- Allocations cannot exceed available resources

### Emergency Controls
- Contract can be paused by the owner to halt all operations
- Individual allocations can be deactivated by their owners
- Permissions can be revoked at any time

## Deployment

### Prerequisites
- Stacks blockchain node access
- Clarity CLI or compatible development environment
- STX tokens for deployment fees

### Deployment Steps
1. Compile the contract using Clarity CLI
2. Deploy to Stacks testnet for testing
3. Perform comprehensive testing of all functions
4. Deploy to Stacks mainnet

### Testing Checklist
- [ ] Create allocations with various resource types
- [ ] Test allocation with sufficient and insufficient resources
- [ ] Verify permission granting and revoking
- [ ] Test unauthorized access scenarios
- [ ] Verify pause/unpause functionality
- [ ] Test edge cases and error conditions

## Integration

### Frontend Integration
The contract can be integrated with web applications using:
- Stacks.js SDK for transaction building
- Connect wallet for user authentication
- Contract call functions for all operations

### Backend Integration
- Use Stacks API for contract state queries
- Monitor contract events for allocation activities
- Implement business logic around resource management

## Contributing

### Development Guidelines
- Follow Clarity best practices
- Maintain comprehensive test coverage
- Document all functions and parameters
- Use semantic versioning for releases

### Code Review Process
- All changes must be reviewed
- Security implications must be assessed
- Testing requirements must be met
- Documentation must be updated