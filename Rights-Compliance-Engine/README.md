# Intellectual Property Rights Manager

A comprehensive smart contract system for managing digital intellectual property rights on the Stacks blockchain. This contract enables creators to register digital assets, define flexible license terms, grant permissions to users, monitor access attempts, and automatically enforce violations through penalties and account suspensions.

## Overview

The Intellectual Property Rights Manager provides a complete solution for digital rights management including:

- IP asset registration and ownership tracking
- Flexible license template creation
- Automated license enforcement and compliance monitoring
- Usage tracking and analytics
- Geographic restriction support
- Automated penalty and suspension system
- Royalty percentage configuration

## Core Features

### Asset Registration
- Register intellectual property with unique identifiers
- Track ownership and creator information
- Configure royalty percentages (basis points)
- Manage asset lifecycle and status

### License Templates
- Create reusable license templates with customizable terms
- Support for five license types: Personal, Commercial, Exclusive, Royalty-Free, Subscription
- Define pricing, duration, and usage limits
- Configure access rights and geographic restrictions
- Set commercial usage, sublicensing, and modification permissions

### License Management
- Grant licenses to users with custom terms
- Track license status: Active, Expired, Suspended, Revoked
- Monitor usage operations and enforce quotas
- Support for custom duration and additional terms

### Access Control
- Six access right types: View, Download, Modify, Distribute, Commercial Use, Sublicense
- Granular permission settings per property and template
- Geographic restriction enforcement
- Usage quota tracking and enforcement

### Compliance and Enforcement
- User compliance profile tracking
- Violation counting and reputation scoring
- Automated penalty system
- Account suspension after threshold violations
- Comprehensive enforcement action history

### Usage Analytics
- Detailed usage logging with timestamps
- Access attempt tracking (authorized and unauthorized)
- Location-based access monitoring
- Revenue tracking by property and period

## Contract Architecture

### Data Structures

#### Maps

**registered-intellectual-property**
Stores intellectual property asset information.
```clarity
{
  property-id: uint
} => {
  owner-address: principal,
  creator-address: principal,
  property-name: (string-utf8 256),
  property-details: (string-utf8 512),
  creation-block-height: uint,
  total-licenses-issued: uint,
  royalty-percentage-basis-points: uint,
  is-property-active: bool
}
```

**reusable-license-templates**
Defines reusable license configurations.
```clarity
{
  license-template-id: uint
} => {
  license-category: uint,
  display-name: (string-utf8 128),
  full-description: (string-utf8 512),
  base-price-amount: uint,
  duration-in-blocks: uint,
  max-usage-count: uint,
  allowed-access-rights: (list 10 uint),
  restricted-countries: (list 20 (string-ascii 3)),
  allows-commercial-usage: bool,
  allows-sublicensing: bool,
  allows-modifications: bool,
  requires-attribution: bool,
  created-by: principal,
  is-template-active: bool
}
```

**active-user-licenses**
Tracks active licenses granted to users.
```clarity
{
  property-id: uint,
  licensee-address: principal,
  license-template-id: uint
} => {
  issued-at-block: uint,
  expires-at-block: uint,
  amount-paid: uint,
  operations-consumed: uint,
  operations-allowed: uint,
  current-status: uint,
  geographic-restrictions: (list 20 (string-ascii 3)),
  custom-terms: (optional (string-utf8 512)),
  last-accessed-block: uint,
  total-penalties: uint
}
```

**granular-permission-settings**
Defines specific access permissions per property, template, and right type.
```clarity
{
  property-id: uint,
  license-template-id: uint,
  access-right-type: uint
} => {
  is-permitted: bool,
  requires-payment: bool,
  fee-per-use: uint,
  daily-limit: uint,
  has-geographic-limits: bool,
  needs-compliance-check: bool
}
```

**user-compliance-profiles**
Tracks user compliance status and reputation.
```clarity
{
  user-address: principal
} => {
  total-violations: uint,
  last-violation-block: uint,
  suspension-count: uint,
  is-currently-suspended: bool,
  suspension-ends-block: uint,
  reputation-score: uint,
  active-license-count: uint
}
```

**enforcement-action-history**
Records all enforcement actions taken.
```clarity
{
  action-record-id: uint
} => {
  target-property-id: uint,
  target-user-address: principal,
  violated-access-right: uint,
  action-type-label: (string-ascii 32),
  violation-details: (string-utf8 256),
  penalty-imposed: uint,
  recorded-at-block: uint,
  enforced-by: principal
}
```

**comprehensive-usage-logs**
Logs all access attempts and usage.
```clarity
{
  usage-log-id: uint
} => {
  property-accessed: uint,
  accessing-user: principal,
  template-used: uint,
  access-type-attempted: uint,
  timestamp-block: uint,
  user-location-code: (optional (string-ascii 3)),
  ip-address-hash: (optional (buff 32)),
  was-authorized: bool
}
```

**financial-revenue-tracking**
Tracks financial metrics per property and period.
```clarity
{
  property-id: uint,
  period-identifier: uint
} => {
  total-period-revenue: uint,
  license-sales-revenue: uint,
  usage-fees-collected: uint,
  penalties-collected: uint,
  royalties-paid-out: uint,
  number-of-transactions: uint
}
```

## Constants

### Error Codes
- `ERR-UNAUTHORIZED-ACCESS` (u2000): Caller lacks required permissions
- `ERR-ASSET-NOT-FOUND` (u2001): Property or license not found
- `ERR-LICENSE-EXPIRED` (u2002): License has expired
- `ERR-PERMISSION-DENIED` (u2003): Access permission denied
- `ERR-INSUFFICIENT-PAYMENT` (u2004): Payment amount insufficient
- `ERR-ACCOUNT-SUSPENDED` (u2005): User account suspended
- `ERR-INVALID-LICENSE-TYPE` (u2006): Invalid license type specified
- `ERR-USAGE-LIMIT-EXCEEDED` (u2007): Usage quota exceeded
- `ERR-GEOGRAPHIC-RESTRICTION-VIOLATED` (u2008): Geographic restriction violated
- `ERR-INVALID-OPERATION` (u2009): Invalid operation attempted
- `ERR-DUPLICATE-PENALTY` (u2010): Duplicate penalty record
- `ERR-LICENSE-REVOKED` (u2011): License has been revoked
- `ERR-COMPLIANCE-VIOLATION` (u2012): Compliance violation detected
- `ERR-INVALID-INPUT-PARAMETER` (u2013): Invalid input parameter

### License Types
- `LICENSE-TYPE-PERSONAL` (u0): Personal use license
- `LICENSE-TYPE-COMMERCIAL` (u1): Commercial use license
- `LICENSE-TYPE-EXCLUSIVE` (u2): Exclusive license
- `LICENSE-TYPE-ROYALTY-FREE` (u3): Royalty-free license
- `LICENSE-TYPE-SUBSCRIPTION` (u4): Subscription-based license

### Access Rights
- `ACCESS-RIGHT-VIEW` (u0): View content
- `ACCESS-RIGHT-DOWNLOAD` (u1): Download content
- `ACCESS-RIGHT-MODIFY` (u2): Modify content
- `ACCESS-RIGHT-DISTRIBUTE` (u3): Distribute content
- `ACCESS-RIGHT-COMMERCIAL-USE` (u4): Commercial usage
- `ACCESS-RIGHT-SUBLICENSE` (u5): Sublicensing rights

### License Status
- `LICENSE-STATUS-ACTIVE` (u0): License is active
- `LICENSE-STATUS-EXPIRED` (u1): License has expired
- `LICENSE-STATUS-SUSPENDED` (u2): License is suspended
- `LICENSE-STATUS-REVOKED` (u3): License is revoked

### Limits
- `MAX-LICENSE-PRICE`: u1000000000
- `MAX-LICENSE-DURATION-BLOCKS`: u525600
- `MAX-USAGE-OPERATIONS`: u1000000
- `MAX-PENALTY-AMOUNT`: u10000000
- `MAX-THRESHOLD-VALUE`: u100

## Public Functions

### register-new-intellectual-property
Registers a new intellectual property asset.

**Parameters:**
- `property-id` (uint): Unique identifier for the property
- `owner` (principal): Owner address
- `name` (string-utf8 256): Property name
- `description` (string-utf8 512): Property description
- `royalty-percentage` (uint): Royalty percentage in basis points (max 10000)

**Authorization:** Contract owner or specified owner

**Returns:** `(response bool uint)`

### create-new-license-template
Creates a reusable license template.

**Parameters:**
- `category` (uint): License type (0-4)
- `name` (string-utf8 128): Template name
- `description` (string-utf8 512): Template description
- `price` (uint): Base price
- `duration` (uint): Duration in blocks
- `usage-limit` (uint): Maximum usage operations
- `access-rights` (list 10 uint): List of allowed access rights
- `restricted-countries` (list 20 (string-ascii 3)): List of restricted country codes
- `commercial-allowed` (bool): Commercial usage permission
- `sublicense-allowed` (bool): Sublicensing permission
- `modification-allowed` (bool): Modification permission
- `attribution-required` (bool): Attribution requirement

**Authorization:** Contract owner

**Returns:** `(response uint uint)` - Returns template ID on success

### grant-license-to-user
Grants a license to a user based on a template.

**Parameters:**
- `property-id` (uint): Property identifier
- `recipient` (principal): Licensee address
- `template-id` (uint): Template identifier
- `custom-duration` (optional uint): Optional custom duration
- `custom-terms` (optional (string-utf8 512)): Optional custom terms

**Authorization:** Property owner

**Returns:** `(response bool uint)`

### revoke-user-license
Revokes an active user license.

**Parameters:**
- `property-id` (uint): Property identifier
- `licensee` (principal): Licensee address
- `template-id` (uint): Template identifier
- `revocation-reason` (string-utf8 256): Reason for revocation

**Authorization:** Property owner

**Returns:** `(response bool uint)`

### suspend-user-license
Temporarily suspends a user license.

**Parameters:**
- `property-id` (uint): Property identifier
- `licensee` (principal): Licensee address
- `template-id` (uint): Template identifier
- `suspension-duration` (uint): Duration in blocks
- `suspension-reason` (string-utf8 256): Reason for suspension

**Authorization:** Property owner

**Returns:** `(response bool uint)`

### toggle-enforcement-system
Enables or disables the enforcement system.

**Parameters:**
- `enabled` (bool): Enable/disable enforcement

**Authorization:** Contract owner

**Returns:** `(response bool uint)`

### update-default-penalty
Updates the default penalty amount.

**Parameters:**
- `new-penalty` (uint): New penalty amount

**Authorization:** Contract owner

**Returns:** `(response bool uint)`

### update-suspension-threshold
Updates the violation threshold before suspension.

**Parameters:**
- `new-threshold` (uint): New threshold value

**Authorization:** Contract owner

**Returns:** `(response bool uint)`

## Read-Only Functions

### get-property-information
Retrieves information about a registered property.

**Parameters:**
- `property-id` (uint): Property identifier

**Returns:** `(optional {...})` - Property data or none

### get-license-template-details
Retrieves details of a license template.

**Parameters:**
- `template-id` (uint): Template identifier

**Returns:** `(optional {...})` - Template data or none

### get-user-license-information
Retrieves license information for a specific user.

**Parameters:**
- `property-id` (uint): Property identifier
- `licensee` (principal): Licensee address
- `template-id` (uint): Template identifier

**Returns:** `(optional {...})` - License data or none

### get-access-permission-details
Retrieves permission settings for a specific access right.

**Parameters:**
- `property-id` (uint): Property identifier
- `template-id` (uint): Template identifier
- `access-right` (uint): Access right type

**Returns:** `(optional {...})` - Permission data or none

### get-user-compliance-profile
Retrieves compliance profile for a user.

**Parameters:**
- `user` (principal): User address

**Returns:** `(optional {...})` - Compliance data or none

### get-enforcement-action-details
Retrieves details of an enforcement action.

**Parameters:**
- `action-id` (uint): Action record identifier

**Returns:** `(optional {...})` - Action data or none

### get-usage-log-entry
Retrieves a usage log entry.

**Parameters:**
- `log-id` (uint): Log entry identifier

**Returns:** `(optional {...})` - Log data or none

### verify-user-authorization
Verifies if a user is authorized for a specific access right.

**Parameters:**
- `property-id` (uint): Property identifier
- `user` (principal): User address
- `template-id` (uint): Template identifier
- `access-right` (uint): Access right type

**Returns:** `bool` - True if authorized, false otherwise

### get-system-configuration
Retrieves current system configuration.

**Returns:** `{...}` - System configuration data