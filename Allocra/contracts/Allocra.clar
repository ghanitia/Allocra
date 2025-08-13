;; Allocra - Resource Allocation Smart Contract
;; A decentralized resource allocation and management system

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-found (err u101))
(define-constant err-insufficient-balance (err u102))
(define-constant err-invalid-amount (err u103))
(define-constant err-allocation-exists (err u104))
(define-constant err-unauthorized (err u105))

;; Data Variables
(define-data-var total-allocations uint u0)
(define-data-var contract-paused bool false)

;; Data Maps
(define-map allocations
  { allocation-id: uint }
  {
    owner: principal,
    resource-type: (string-ascii 64),
    amount: uint,
    allocated-amount: uint,
    created-at: uint,
    active: bool
  }
)

(define-map user-allocations
  { user: principal }
  { allocation-count: uint, total-allocated: uint }
)

(define-map allocation-permissions
  { allocation-id: uint, user: principal }
  { can-allocate: bool, allocation-limit: uint }
)

;; Read-only functions
(define-read-only (get-allocation (allocation-id uint))
  (map-get? allocations { allocation-id: allocation-id })
)

(define-read-only (get-user-stats (user principal))
  (default-to 
    { allocation-count: u0, total-allocated: u0 }
    (map-get? user-allocations { user: user })
  )
)

(define-read-only (get-total-allocations)
  (var-get total-allocations)
)

(define-read-only (is-contract-paused)
  (var-get contract-paused)
)

(define-read-only (get-permission (allocation-id uint) (user principal))
  (map-get? allocation-permissions { allocation-id: allocation-id, user: user })
)

(define-read-only (is-contract-owner (user principal))
  (is-eq user contract-owner)
)

;; Private functions
(define-private (update-user-stats (user principal) (amount uint))
  (let
    (
      (current-stats (get-user-stats user))
      (new-count (+ (get allocation-count current-stats) u1))
      (new-total (+ (get total-allocated current-stats) amount))
    )
    (map-set user-allocations
      { user: user }
      { allocation-count: new-count, total-allocated: new-total }
    )
  )
)

;; Public functions
(define-public (create-allocation (resource-type (string-ascii 64)) (amount uint))
  (begin
    (asserts! (not (var-get contract-paused)) (err u106))
    (asserts! (> amount u0) err-invalid-amount)
    (asserts! (<= (len resource-type) u64) (err u107))
    
    (let
      (
        (allocation-id (+ (var-get total-allocations) u1))
        (current-block stacks-block-height)
      )
      
      ;; Create new allocation
      (map-set allocations
        { allocation-id: allocation-id }
        {
          owner: tx-sender,
          resource-type: resource-type,
          amount: amount,
          allocated-amount: u0,
          created-at: current-block,
          active: true
        }
      )
      
      ;; Update counters
      (var-set total-allocations allocation-id)
      (update-user-stats tx-sender amount)
      
      (ok allocation-id)
    )
  )
)

(define-public (allocate-resource (allocation-id uint) (allocate-amount uint))
  (begin
    (asserts! (not (var-get contract-paused)) (err u106))
    (asserts! (> allocate-amount u0) err-invalid-amount)
    
    (let
      (
        (allocation-data (unwrap! (get-allocation allocation-id) err-not-found))
        (current-allocated (get allocated-amount allocation-data))
        (total-amount (get amount allocation-data))
        (new-allocated (+ current-allocated allocate-amount))
      )
      
      ;; Verify allocation is active
      (asserts! (get active allocation-data) (err u108))
      
      ;; Verify sufficient resources
      (asserts! (<= new-allocated total-amount) err-insufficient-balance)
      
      ;; Check permissions (owner can always allocate)
      (asserts! 
        (or 
          (is-eq tx-sender (get owner allocation-data))
          (match (get-permission allocation-id tx-sender)
            permission (and 
              (get can-allocate permission)
              (<= allocate-amount (get allocation-limit permission))
            )
            false
          )
        )
        err-unauthorized
      )
      
      ;; Update allocation
      (map-set allocations
        { allocation-id: allocation-id }
        (merge allocation-data { allocated-amount: new-allocated })
      )
      
      (ok true)
    )
  )
)

(define-public (grant-permission (allocation-id uint) (user principal) (allocation-limit uint))
  (begin
    (let
      (
        (allocation-data (unwrap! (get-allocation allocation-id) err-not-found))
      )
      
      ;; Only owner can grant permissions
      (asserts! (is-eq tx-sender (get owner allocation-data)) err-unauthorized)
      
      ;; Set permission
      (map-set allocation-permissions
        { allocation-id: allocation-id, user: user }
        { can-allocate: true, allocation-limit: allocation-limit }
      )
      
      (ok true)
    )
  )
)

(define-public (revoke-permission (allocation-id uint) (user principal))
  (begin
    (let
      (
        (allocation-data (unwrap! (get-allocation allocation-id) err-not-found))
      )
      
      ;; Only owner can revoke permissions
      (asserts! (is-eq tx-sender (get owner allocation-data)) err-unauthorized)
      
      ;; Remove permission
      (map-delete allocation-permissions { allocation-id: allocation-id, user: user })
      
      (ok true)
    )
  )
)

(define-public (deactivate-allocation (allocation-id uint))
  (begin
    (let
      (
        (allocation-data (unwrap! (get-allocation allocation-id) err-not-found))
      )
      
      ;; Only owner can deactivate
      (asserts! (is-eq tx-sender (get owner allocation-data)) err-unauthorized)
      
      ;; Deactivate allocation
      (map-set allocations
        { allocation-id: allocation-id }
        (merge allocation-data { active: false })
      )
      
      (ok true)
    )
  )
)

(define-public (pause-contract)
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (var-set contract-paused true)
    (ok true)
  )
)

(define-public (unpause-contract)
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (var-set contract-paused false)
    (ok true)
  )
)

;; Initialize contract
(begin
  (var-set total-allocations u0)
  (var-set contract-paused false)
)