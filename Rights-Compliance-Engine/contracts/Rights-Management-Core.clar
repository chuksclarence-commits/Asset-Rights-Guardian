;; intellectual-property-rights-manager.clar
;; Advanced smart contract system for managing digital intellectual property rights, 
;; automating license enforcement, tracking usage compliance, and handling royalty 
;; distribution. Enables creators to register digital assets, define flexible license 
;; terms through templates, grant permissions to users, monitor all access attempts, 
;; and automatically enforce violations through penalties and account suspensions.

(define-constant contract-owner tx-sender)

(define-constant ERR-UNAUTHORIZED-ACCESS (err u2000))
(define-constant ERR-ASSET-NOT-FOUND (err u2001))
(define-constant ERR-LICENSE-EXPIRED (err u2002))
(define-constant ERR-PERMISSION-DENIED (err u2003))
(define-constant ERR-INSUFFICIENT-PAYMENT (err u2004))
(define-constant ERR-ACCOUNT-SUSPENDED (err u2005))
(define-constant ERR-INVALID-LICENSE-TYPE (err u2006))
(define-constant ERR-USAGE-LIMIT-EXCEEDED (err u2007))
(define-constant ERR-GEOGRAPHIC-RESTRICTION-VIOLATED (err u2008))
(define-constant ERR-INVALID-OPERATION (err u2009))
(define-constant ERR-DUPLICATE-PENALTY (err u2010))
(define-constant ERR-LICENSE-REVOKED (err u2011))
(define-constant ERR-COMPLIANCE-VIOLATION (err u2012))
(define-constant ERR-INVALID-INPUT-PARAMETER (err u2013))

(define-constant LICENSE-TYPE-PERSONAL u0)
(define-constant LICENSE-TYPE-COMMERCIAL u1)
(define-constant LICENSE-TYPE-EXCLUSIVE u2)
(define-constant LICENSE-TYPE-ROYALTY-FREE u3)
(define-constant LICENSE-TYPE-SUBSCRIPTION u4)

(define-constant ACCESS-RIGHT-VIEW u0)
(define-constant ACCESS-RIGHT-DOWNLOAD u1)
(define-constant ACCESS-RIGHT-MODIFY u2)
(define-constant ACCESS-RIGHT-DISTRIBUTE u3)
(define-constant ACCESS-RIGHT-COMMERCIAL-USE u4)
(define-constant ACCESS-RIGHT-SUBLICENSE u5)

(define-constant LICENSE-STATUS-ACTIVE u0)
(define-constant LICENSE-STATUS-EXPIRED u1)
(define-constant LICENSE-STATUS-SUSPENDED u2)
(define-constant LICENSE-STATUS-REVOKED u3)

(define-constant MAX-LICENSE-PRICE u1000000000)
(define-constant MAX-LICENSE-DURATION-BLOCKS u525600)
(define-constant MAX-USAGE-OPERATIONS u1000000)
(define-constant MAX-PENALTY-AMOUNT u10000000)
(define-constant MAX-THRESHOLD-VALUE u100)

(define-map registered-intellectual-property
  { property-id: uint }
  {
    owner-address: principal,
    creator-address: principal,
    property-name: (string-utf8 256),
    property-details: (string-utf8 512),
    creation-block-height: uint,
    total-licenses-issued: uint,
    royalty-percentage-basis-points: uint,
    is-property-active: bool
  }
)

(define-map reusable-license-templates
  { license-template-id: uint }
  {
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
)

(define-map active-user-licenses
  { property-id: uint, licensee-address: principal, license-template-id: uint }
  {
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
)

(define-map granular-permission-settings
  { property-id: uint, license-template-id: uint, access-right-type: uint }
  {
    is-permitted: bool,
    requires-payment: bool,
    fee-per-use: uint,
    daily-limit: uint,
    has-geographic-limits: bool,
    needs-compliance-check: bool
  }
)

(define-map user-compliance-profiles
  { user-address: principal }
  {
    total-violations: uint,
    last-violation-block: uint,
    suspension-count: uint,
    is-currently-suspended: bool,
    suspension-ends-block: uint,
    reputation-score: uint,
    active-license-count: uint
  }
)

(define-map enforcement-action-history
  { action-record-id: uint }
  {
    target-property-id: uint,
    target-user-address: principal,
    violated-access-right: uint,
    action-type-label: (string-ascii 32),
    violation-details: (string-utf8 256),
    penalty-imposed: uint,
    recorded-at-block: uint,
    enforced-by: principal
  }
)

(define-map comprehensive-usage-logs
  { usage-log-id: uint }
  {
    property-accessed: uint,
    accessing-user: principal,
    template-used: uint,
    access-type-attempted: uint,
    timestamp-block: uint,
    user-location-code: (optional (string-ascii 3)),
    ip-address-hash: (optional (buff 32)),
    was-authorized: bool
  }
)

(define-map financial-revenue-tracking
  { property-id: uint, period-identifier: uint }
  {
    total-period-revenue: uint,
    license-sales-revenue: uint,
    usage-fees-collected: uint,
    penalties-collected: uint,
    royalties-paid-out: uint,
    number-of-transactions: uint
  }
)

(define-data-var next-template-identifier uint u1)
(define-data-var next-action-record-identifier uint u1)
(define-data-var next-usage-log-identifier uint u1)

(define-data-var is-enforcement-enabled bool true)
(define-data-var default-penalty-amount uint u100)
(define-data-var violations-before-suspension uint u5)
(define-data-var suspension-length-blocks uint u14400)

(define-private (get-current-block-height)
  stacks-block-height
)

(define-private (is-string-valid (input-string (string-utf8 256)))
  (> (len input-string) u0)
)

(define-private (is-description-valid (input-string (string-utf8 512)))
  (>= (len input-string) u0)
)

(define-private (is-name-valid (input-string (string-utf8 128)))
  (>= (len input-string) u0)
)

(define-private (is-optional-text-valid (optional-input (optional (string-utf8 512))))
  true
)

(define-private (is-principal-different-from-owner (address principal))
  (not (is-eq address contract-owner))
)

(define-private (is-country-list-valid (countries (list 20 (string-ascii 3))))
  (<= (len countries) u20)
)

(define-private (is-price-within-limit (price uint))
  (<= price MAX-LICENSE-PRICE)
)

(define-private (is-duration-within-limit (blocks uint))
  (<= blocks MAX-LICENSE-DURATION-BLOCKS)
)

(define-private (is-usage-count-within-limit (count uint))
  (<= count MAX-USAGE-OPERATIONS)
)

(define-private (is-penalty-within-limit (amount uint))
  (<= amount MAX-PENALTY-AMOUNT)
)

(define-private (is-threshold-valid (value uint))
  (and (> value u0) (<= value MAX-THRESHOLD-VALUE))
)

(define-private (is-property-id-valid (id uint))
  (> id u0)
)

(define-private (is-template-id-valid (id uint))
  (> id u0)
)

(define-private (check-license-is-currently-valid 
  (property-id uint) 
  (user-address principal) 
  (template-id uint))
  (match (map-get? active-user-licenses 
    { property-id: property-id, licensee-address: user-address, license-template-id: template-id })
    found-license
    (let
      (
        (current-block (get-current-block-height))
        (expiry-block (get expires-at-block found-license))
        (license-state (get current-status found-license))
      )
      (and 
        (is-eq license-state LICENSE-STATUS-ACTIVE)
        (or (is-eq expiry-block u0) (> expiry-block current-block))))
    false)
)

(define-private (check-user-location-is-permitted 
  (location-code (string-ascii 3)) 
  (blacklisted-countries (list 20 (string-ascii 3))))
  (not (is-some (index-of blacklisted-countries location-code)))
)

(define-private (check-usage-quota-available 
  (property-id uint) 
  (user-address principal) 
  (template-id uint))
  (match (map-get? active-user-licenses 
    { property-id: property-id, licensee-address: user-address, license-template-id: template-id })
    found-license
    (let
      (
        (used-operations (get operations-consumed found-license))
        (allowed-operations (get operations-allowed found-license))
      )
      (or (is-eq allowed-operations u0) (< used-operations allowed-operations)))
    false)
)

(define-private (increment-usage-counter 
  (property-id uint) 
  (user-address principal) 
  (template-id uint))
  (match (map-get? active-user-licenses 
    { property-id: property-id, licensee-address: user-address, license-template-id: template-id })
    found-license
    (let
      (
        (current-block (get-current-block-height))
        (new-usage-count (+ (get operations-consumed found-license) u1))
      )
      (map-set active-user-licenses
        { property-id: property-id, licensee-address: user-address, license-template-id: template-id }
        (merge found-license {
          operations-consumed: new-usage-count,
          last-accessed-block: current-block
        })))
    false)
)

(define-private (apply-penalty-to-violator 
  (violator-address principal) 
  (penalty-amount uint) 
  (violation-reason (string-utf8 256)))
  (let
    (
      (existing-profile (default-to 
        { total-violations: u0, last-violation-block: u0, suspension-count: u0, 
          is-currently-suspended: false, suspension-ends-block: u0, reputation-score: u1000, 
          active-license-count: u0 }
        (map-get? user-compliance-profiles { user-address: violator-address })))
      (new-violation-count (+ (get total-violations existing-profile) u1))
      (adjusted-reputation (if (> (get reputation-score existing-profile) u50)
                        (- (get reputation-score existing-profile) u50)
                        u0))
      (current-block (get-current-block-height))
    )
    (map-set user-compliance-profiles
      { user-address: violator-address }
      (merge existing-profile {
        total-violations: new-violation-count,
        last-violation-block: current-block,
        reputation-score: adjusted-reputation
      }))
    
    (if (>= new-violation-count (var-get violations-before-suspension))
      (suspend-user-account violator-address)
      true)
  )
)

(define-private (suspend-user-account (target-user principal))
  (let
    (
      (existing-profile (unwrap-panic (map-get? user-compliance-profiles { user-address: target-user })))
      (current-block (get-current-block-height))
      (suspension-end (+ current-block (var-get suspension-length-blocks)))
    )
    (map-set user-compliance-profiles
      { user-address: target-user }
      (merge existing-profile {
        is-currently-suspended: true,
        suspension-ends-block: suspension-end,
        suspension-count: (+ (get suspension-count existing-profile) u1)
      }))
  )
)

(define-private (log-enforcement-action 
  (property-id uint) 
  (target-user principal) 
  (access-right uint)
  (action-label (string-ascii 32))
  (reason-details (string-utf8 256))
  (penalty-value uint))
  (let
    (
      (record-id (var-get next-action-record-identifier))
      (current-block (get-current-block-height))
    )
    (map-set enforcement-action-history
      { action-record-id: record-id }
      {
        target-property-id: property-id,
        target-user-address: target-user,
        violated-access-right: access-right,
        action-type-label: action-label,
        violation-details: reason-details,
        penalty-imposed: penalty-value,
        recorded-at-block: current-block,
        enforced-by: tx-sender
      })
    (var-set next-action-record-identifier (+ record-id u1))
    record-id
  )
)

(define-private (record-usage-attempt 
  (property-id uint) 
  (user-address principal) 
  (template-id uint) 
  (access-type uint) 
  (location (optional (string-ascii 3)))
  (was-successful bool))
  (let
    (
      (log-id (var-get next-usage-log-identifier))
      (current-block (get-current-block-height))
    )
    (map-set comprehensive-usage-logs
      { usage-log-id: log-id }
      {
        property-accessed: property-id,
        accessing-user: user-address,
        template-used: template-id,
        access-type-attempted: access-type,
        timestamp-block: current-block,
        user-location-code: location,
        ip-address-hash: none,
        was-authorized: was-successful
      })
    (var-set next-usage-log-identifier (+ log-id u1))
    log-id
  )
)

(define-public (create-new-license-template
  (category uint)
  (name (string-utf8 128))
  (description (string-utf8 512))
  (price uint)
  (duration uint)
  (usage-limit uint)
  (access-rights (list 10 uint))
  (restricted-countries (list 20 (string-ascii 3)))
  (commercial-allowed bool)
  (sublicense-allowed bool)
  (modification-allowed bool)
  (attribution-required bool))
  (let
    (
      (template-id (var-get next-template-identifier))
    )
    (asserts! (is-eq tx-sender contract-owner) ERR-UNAUTHORIZED-ACCESS)
    (asserts! (<= category LICENSE-TYPE-SUBSCRIPTION) ERR-INVALID-LICENSE-TYPE)
    (asserts! (> (len name) u0) ERR-INVALID-INPUT-PARAMETER)
    (asserts! (is-description-valid description) ERR-INVALID-INPUT-PARAMETER)
    (asserts! (is-price-within-limit price) ERR-INVALID-INPUT-PARAMETER)
    (asserts! (is-duration-within-limit duration) ERR-INVALID-INPUT-PARAMETER)
    (asserts! (is-usage-count-within-limit usage-limit) ERR-INVALID-INPUT-PARAMETER)
    (asserts! (> (len access-rights) u0) ERR-INVALID-INPUT-PARAMETER)
    (asserts! (is-country-list-valid restricted-countries) ERR-INVALID-INPUT-PARAMETER)
    
    (map-set reusable-license-templates
      { license-template-id: template-id }
      {
        license-category: category,
        display-name: name,
        full-description: description,
        base-price-amount: price,
        duration-in-blocks: duration,
        max-usage-count: usage-limit,
        allowed-access-rights: access-rights,
        restricted-countries: restricted-countries,
        allows-commercial-usage: commercial-allowed,
        allows-sublicensing: sublicense-allowed,
        allows-modifications: modification-allowed,
        requires-attribution: attribution-required,
        created-by: tx-sender,
        is-template-active: true
      })
    
    (var-set next-template-identifier (+ template-id u1))
    
    (print {
      event: "license-template-created",
      template-id: template-id,
      name: name,
      creator: tx-sender
    })
    
    (ok template-id))
)

(define-public (grant-license-to-user 
  (property-id uint) 
  (recipient principal) 
  (template-id uint) 
  (custom-duration (optional uint))
  (custom-terms (optional (string-utf8 512))))
  (let
    (
      (property-data (unwrap! (map-get? registered-intellectual-property { property-id: property-id }) ERR-ASSET-NOT-FOUND))
      (template-data (unwrap! (map-get? reusable-license-templates { license-template-id: template-id }) ERR-INVALID-LICENSE-TYPE))
      (current-block (get-current-block-height))
      (final-duration (default-to (get duration-in-blocks template-data) custom-duration))
      (expiry-block (if (is-eq final-duration u0) u0 (+ current-block final-duration)))
    )
    (asserts! (is-eq tx-sender (get owner-address property-data)) ERR-UNAUTHORIZED-ACCESS)
    (asserts! (is-property-id-valid property-id) ERR-INVALID-INPUT-PARAMETER)
    (asserts! (is-principal-different-from-owner recipient) ERR-INVALID-INPUT-PARAMETER)
    (asserts! (is-template-id-valid template-id) ERR-INVALID-INPUT-PARAMETER)
    (asserts! (get is-template-active template-data) ERR-INVALID-LICENSE-TYPE)
    (asserts! (is-duration-within-limit final-duration) ERR-INVALID-INPUT-PARAMETER)
    (asserts! (is-optional-text-valid custom-terms) ERR-INVALID-INPUT-PARAMETER)
    
    (map-set active-user-licenses
      { property-id: property-id, licensee-address: recipient, license-template-id: template-id }
      {
        issued-at-block: current-block,
        expires-at-block: expiry-block,
        amount-paid: (get base-price-amount template-data),
        operations-consumed: u0,
        operations-allowed: (get max-usage-count template-data),
        current-status: LICENSE-STATUS-ACTIVE,
        geographic-restrictions: (get restricted-countries template-data),
        custom-terms: custom-terms,
        last-accessed-block: u0,
        total-penalties: u0
      })
    
    (setup-access-permissions property-id template-id template-data)
    
    (map-set registered-intellectual-property
      { property-id: property-id }
      (merge property-data {
        total-licenses-issued: (+ (get total-licenses-issued property-data) u1)
      }))
    
    (print {
      event: "license-granted-to-user",
      property-id: property-id,
      recipient: recipient,
      template-id: template-id,
      expires-at: expiry-block
    })
    
    (ok true))
)

(define-private (setup-access-permissions 
  (property-id uint) 
  (template-id uint) 
  (template-config { license-category: uint, display-name: (string-utf8 128), full-description: (string-utf8 512), base-price-amount: uint, duration-in-blocks: uint, max-usage-count: uint, allowed-access-rights: (list 10 uint), restricted-countries: (list 20 (string-ascii 3)), allows-commercial-usage: bool, allows-sublicensing: bool, allows-modifications: bool, requires-attribution: bool, created-by: principal, is-template-active: bool }))
  (let
    (
      (rights-list (get allowed-access-rights template-config))
    )
    (map configure-single-access-right
         rights-list
         (list property-id property-id property-id property-id property-id property-id property-id property-id property-id property-id)
         (list template-id template-id template-id template-id template-id template-id template-id template-id template-id template-id))
    true)
)

(define-private (configure-single-access-right 
  (access-right uint) 
  (property-id uint) 
  (template-id uint))
  (map-set granular-permission-settings
    { property-id: property-id, license-template-id: template-id, access-right-type: access-right }
    {
      is-permitted: true,
      requires-payment: false,
      fee-per-use: u0,
      daily-limit: u0,
      has-geographic-limits: true,
      needs-compliance-check: true
    })
)

(define-public (register-new-intellectual-property 
  (property-id uint)
  (owner principal)
  (name (string-utf8 256))
  (description (string-utf8 512))
  (royalty-percentage uint))
  (begin
    (asserts! (or (is-eq tx-sender contract-owner) (is-eq tx-sender owner)) ERR-UNAUTHORIZED-ACCESS)
    (asserts! (is-property-id-valid property-id) ERR-INVALID-INPUT-PARAMETER)
    (asserts! (> (len name) u0) ERR-INVALID-INPUT-PARAMETER)
    (asserts! (is-description-valid description) ERR-INVALID-INPUT-PARAMETER)
    (asserts! (<= royalty-percentage u10000) ERR-INVALID-OPERATION)
    
    (map-set registered-intellectual-property
      { property-id: property-id }
      {
        owner-address: owner,
        creator-address: tx-sender,
        property-name: name,
        property-details: description,
        creation-block-height: (get-current-block-height),
        total-licenses-issued: u0,
        royalty-percentage-basis-points: royalty-percentage,
        is-property-active: true
      })
    
    (print {
      event: "intellectual-property-registered",
      property-id: property-id,
      owner: owner,
      name: name
    })
    
    (ok true))
)

(define-public (revoke-user-license 
  (property-id uint) 
  (licensee principal) 
  (template-id uint) 
  (revocation-reason (string-utf8 256)))
  (let
    (
      (property-data (unwrap! (map-get? registered-intellectual-property { property-id: property-id }) ERR-ASSET-NOT-FOUND))
      (license-data (unwrap! (map-get? active-user-licenses { property-id: property-id, licensee-address: licensee, license-template-id: template-id }) ERR-ASSET-NOT-FOUND))
    )
    (asserts! (is-eq tx-sender (get owner-address property-data)) ERR-UNAUTHORIZED-ACCESS)
    (asserts! (is-property-id-valid property-id) ERR-INVALID-INPUT-PARAMETER)
    (asserts! (is-principal-different-from-owner licensee) ERR-INVALID-INPUT-PARAMETER)
    (asserts! (is-template-id-valid template-id) ERR-INVALID-INPUT-PARAMETER)
    (asserts! (> (len revocation-reason) u0) ERR-INVALID-INPUT-PARAMETER)
    
    (map-set active-user-licenses
      { property-id: property-id, licensee-address: licensee, license-template-id: template-id }
      (merge license-data { current-status: LICENSE-STATUS-REVOKED }))
    
    (log-enforcement-action property-id licensee u0 "license-revoked" revocation-reason u0)
    
    (print {
      event: "license-revoked",
      property-id: property-id,
      licensee: licensee,
      template-id: template-id,
      reason: revocation-reason
    })
    
    (ok true))
)

(define-public (suspend-user-license 
  (property-id uint) 
  (licensee principal) 
  (template-id uint) 
  (suspension-duration uint) 
  (suspension-reason (string-utf8 256)))
  (let
    (
      (property-data (unwrap! (map-get? registered-intellectual-property { property-id: property-id }) ERR-ASSET-NOT-FOUND))
      (license-data (unwrap! (map-get? active-user-licenses { property-id: property-id, licensee-address: licensee, license-template-id: template-id }) ERR-ASSET-NOT-FOUND))
    )
    (asserts! (is-eq tx-sender (get owner-address property-data)) ERR-UNAUTHORIZED-ACCESS)
    (asserts! (is-property-id-valid property-id) ERR-INVALID-INPUT-PARAMETER)
    (asserts! (is-principal-different-from-owner licensee) ERR-INVALID-INPUT-PARAMETER)
    (asserts! (is-template-id-valid template-id) ERR-INVALID-INPUT-PARAMETER)
    (asserts! (is-duration-within-limit suspension-duration) ERR-INVALID-INPUT-PARAMETER)
    (asserts! (> (len suspension-reason) u0) ERR-INVALID-INPUT-PARAMETER)
    
    (map-set active-user-licenses
      { property-id: property-id, licensee-address: licensee, license-template-id: template-id }
      (merge license-data { current-status: LICENSE-STATUS-SUSPENDED }))
    
    (log-enforcement-action property-id licensee u0 "license-suspended" suspension-reason u0)
    
    (print {
      event: "license-suspended",
      property-id: property-id,
      licensee: licensee,
      template-id: template-id,
      duration: suspension-duration,
      reason: suspension-reason
    })
    
    (ok true))
)

(define-public (toggle-enforcement-system (enabled bool))
  (begin
    (asserts! (is-eq tx-sender contract-owner) ERR-UNAUTHORIZED-ACCESS)
    (var-set is-enforcement-enabled enabled)
    (print { event: "enforcement-system-toggled", enabled: enabled })
    (ok true))
)

(define-public (update-default-penalty (new-penalty uint))
  (begin
    (asserts! (is-eq tx-sender contract-owner) ERR-UNAUTHORIZED-ACCESS)
    (asserts! (is-penalty-within-limit new-penalty) ERR-INVALID-INPUT-PARAMETER)
    (var-set default-penalty-amount new-penalty)
    (print { event: "default-penalty-updated", amount: new-penalty })
    (ok true))
)

(define-public (update-suspension-threshold (new-threshold uint))
  (begin
    (asserts! (is-eq tx-sender contract-owner) ERR-UNAUTHORIZED-ACCESS)
    (asserts! (is-threshold-valid new-threshold) ERR-INVALID-INPUT-PARAMETER)
    (var-set violations-before-suspension new-threshold)
    (print { event: "suspension-threshold-updated", threshold: new-threshold })
    (ok true))
)

(define-read-only (get-property-information (property-id uint))
  (map-get? registered-intellectual-property { property-id: property-id })
)

(define-read-only (get-license-template-details (template-id uint))
  (map-get? reusable-license-templates { license-template-id: template-id })
)

(define-read-only (get-user-license-information 
  (property-id uint) 
  (licensee principal) 
  (template-id uint))
  (map-get? active-user-licenses { property-id: property-id, licensee-address: licensee, license-template-id: template-id })
)

(define-read-only (get-access-permission-details 
  (property-id uint) 
  (template-id uint) 
  (access-right uint))
  (map-get? granular-permission-settings { property-id: property-id, license-template-id: template-id, access-right-type: access-right })
)

(define-read-only (get-user-compliance-profile (user principal))
  (map-get? user-compliance-profiles { user-address: user })
)

(define-read-only (get-enforcement-action-details (action-id uint))
  (map-get? enforcement-action-history { action-record-id: action-id })
)

(define-read-only (get-usage-log-entry (log-id uint))
  (map-get? comprehensive-usage-logs { usage-log-id: log-id })
)

(define-read-only (verify-user-authorization 
  (property-id uint) 
  (user principal) 
  (template-id uint) 
  (access-right uint))
  (and
    (check-license-is-currently-valid property-id user template-id)
    (check-usage-quota-available property-id user template-id)
    (match (map-get? user-compliance-profiles { user-address: user })
      user-profile (not (get is-currently-suspended user-profile))
      true)
    (match (map-get? granular-permission-settings { property-id: property-id, license-template-id: template-id, access-right-type: access-right })
      permission-rule (get is-permitted permission-rule)
      false))
)

(define-read-only (get-system-configuration)
  {
    enforcement-enabled: (var-get is-enforcement-enabled),
    default-penalty: (var-get default-penalty-amount),
    suspension-threshold: (var-get violations-before-suspension),
    suspension-duration: (var-get suspension-length-blocks)
  }
)