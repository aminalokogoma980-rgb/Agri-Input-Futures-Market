;; Insurance Fund Contract
;; Backstop fund for clawbacks and bad debt in perpetual futures trading

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u300))
(define-constant err-insufficient-funds (err u301))
(define-constant err-invalid-amount (err u302))
(define-constant err-unauthorized (err u303))
(define-constant err-withdrawal-limit-exceeded (err u304))
(define-constant err-cooldown-active (err u305))

;; Fund parameters
(define-constant min-fund-ratio u200000) ;; 20% in basis points (100000 = 10%)
(define-constant withdrawal-cooldown u144) ;; ~24 hours in blocks
(define-constant max-withdrawal-percentage u50000) ;; 5% per withdrawal

;; Data Variables
(define-data-var total-fund-balance uint u0)
(define-data-var total-contributions uint u0)
(define-data-var total-withdrawals uint u0)
(define-data-var total-claims-paid uint u0)
(define-data-var emergency-mode bool false)
(define-data-var last-withdrawal-block uint u0)

;; Data Maps
(define-map contributors
  { contributor: principal }
  {
    total-contributed: uint,
    share-percentage: uint,
    last-contribution-block: uint,
    rewards-earned: uint
  }
)

(define-map authorized-claimants principal bool)

(define-map claim-history
  { claim-id: uint }
  {
    claimant: principal,
    amount: uint,
    reason: (string-ascii 128),
    timestamp: uint,
    block-height: uint,
    approved: bool
  }
)

(define-data-var claim-id-nonce uint u0)

;; Initialize contract owner as authorized claimant
(map-set authorized-claimants contract-owner true)

;; Read-only functions
(define-read-only (get-fund-balance)
  (ok (var-get total-fund-balance))
)

(define-read-only (get-fund-stats)
  (ok {
    balance: (var-get total-fund-balance),
    total-contributions: (var-get total-contributions),
    total-withdrawals: (var-get total-withdrawals),
    total-claims: (var-get total-claims-paid),
    emergency-mode: (var-get emergency-mode)
  })
)

(define-read-only (get-contributor-info (contributor principal))
  (ok (map-get? contributors { contributor: contributor }))
)

(define-read-only (is-authorized-claimant (claimant principal))
  (ok (default-to false (map-get? authorized-claimants claimant)))
)

(define-read-only (get-claim (claim-id uint))
  (ok (map-get? claim-history { claim-id: claim-id }))
)

(define-read-only (calculate-fund-ratio (total-open-interest uint))
  (if (is-eq total-open-interest u0)
    (ok u0)
    (ok (/ (* (var-get total-fund-balance) u1000000) total-open-interest))
  )
)

(define-read-only (is-fund-healthy (total-open-interest uint))
  (let (
    (ratio (unwrap-panic (calculate-fund-ratio total-open-interest)))
  )
    (ok (>= ratio min-fund-ratio))
  )
)

(define-read-only (get-withdrawal-limit)
  (ok (/ (* (var-get total-fund-balance) max-withdrawal-percentage) u1000000))
)

;; Public functions
(define-public (contribute (amount uint))
  (let (
    (caller tx-sender)
    (current-info (default-to
      { total-contributed: u0, share-percentage: u0, last-contribution-block: u0, rewards-earned: u0 }
      (map-get? contributors { contributor: caller })
    ))
  )
    (asserts! (> amount u0) err-invalid-amount)
    
    ;; Update contributor info
    (let (
      (new-total-contributed (+ (get total-contributed current-info) amount))
      (new-fund-balance (+ (var-get total-fund-balance) amount))
      (new-share (if (is-eq new-fund-balance u0)
        u0
        (/ (* new-total-contributed u1000000) new-fund-balance)
      ))
    )
      (map-set contributors
        { contributor: caller }
        {
          total-contributed: new-total-contributed,
          share-percentage: new-share,
          last-contribution-block: stacks-block-height,
          rewards-earned: (get rewards-earned current-info)
        }
      )
      
      ;; Update fund balance
      (var-set total-fund-balance new-fund-balance)
      (var-set total-contributions (+ (var-get total-contributions) amount))
      
      (ok true)
    )
  )
)

(define-public (withdraw (amount uint))
  (let (
    (caller tx-sender)
    (contributor-info (unwrap! (map-get? contributors { contributor: caller }) err-unauthorized))
    (withdrawal-limit (unwrap-panic (get-withdrawal-limit)))
  )
    (asserts! (> amount u0) err-invalid-amount)
    (asserts! (<= amount withdrawal-limit) err-withdrawal-limit-exceeded)
    (asserts! (>= (var-get total-fund-balance) amount) err-insufficient-funds)
    (asserts! (>= (- stacks-block-height (var-get last-withdrawal-block)) withdrawal-cooldown) err-cooldown-active)
    (asserts! (not (var-get emergency-mode)) err-unauthorized)
    
    ;; Update fund balance
    (var-set total-fund-balance (- (var-get total-fund-balance) amount))
    (var-set total-withdrawals (+ (var-get total-withdrawals) amount))
    (var-set last-withdrawal-block stacks-block-height)
    
    ;; Update contributor info
    (map-set contributors
      { contributor: caller }
      (merge contributor-info {
        total-contributed: (if (>= (get total-contributed contributor-info) amount)
          (- (get total-contributed contributor-info) amount)
          u0
        )
      })
    )
    
    (ok true)
  )
)

(define-public (submit-claim (amount uint) (reason (string-ascii 128)))
  (let (
    (caller tx-sender)
    (new-claim-id (+ (var-get claim-id-nonce) u1))
  )
    (asserts! (default-to false (map-get? authorized-claimants caller)) err-unauthorized)
    (asserts! (> amount u0) err-invalid-amount)
    (asserts! (>= (var-get total-fund-balance) amount) err-insufficient-funds)
    
    ;; Record claim
    (map-set claim-history
      { claim-id: new-claim-id }
      {
        claimant: caller,
        amount: amount,
        reason: reason,
        timestamp: burn-block-height,
        block-height: stacks-block-height,
        approved: true
      }
    )
    
    ;; Process claim
    (var-set total-fund-balance (- (var-get total-fund-balance) amount))
    (var-set total-claims-paid (+ (var-get total-claims-paid) amount))
    (var-set claim-id-nonce new-claim-id)
    
    (ok new-claim-id)
  )
)

(define-public (add-authorized-claimant (claimant principal))
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (map-set authorized-claimants claimant true)
    (ok true)
  )
)

(define-public (remove-authorized-claimant (claimant principal))
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (map-set authorized-claimants claimant false)
    (ok true)
  )
)

(define-public (toggle-emergency-mode)
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (var-set emergency-mode (not (var-get emergency-mode)))
    (ok (var-get emergency-mode))
  )
)

(define-public (emergency-refill (amount uint))
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (asserts! (> amount u0) err-invalid-amount)
    
    (var-set total-fund-balance (+ (var-get total-fund-balance) amount))
    (var-set total-contributions (+ (var-get total-contributions) amount))
    
    (ok true)
  )
)

(define-public (distribute-rewards (contributor principal) (reward-amount uint))
  (let (
    (contributor-info (unwrap! (map-get? contributors { contributor: contributor }) err-unauthorized))
  )
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (asserts! (> reward-amount u0) err-invalid-amount)
    
    (map-set contributors
      { contributor: contributor }
      (merge contributor-info {
        rewards-earned: (+ (get rewards-earned contributor-info) reward-amount)
      })
    )
    
    (ok true)
  )
)

;; title: insurance-fund
;; version:
;; summary:
;; description:

;; traits
;;

;; token definitions
;;

;; constants
;;

;; data vars
;;

;; data maps
;;

;; public functions
;;

;; read only functions
;;

;; private functions
;;

