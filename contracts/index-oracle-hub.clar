;; Index Oracle Hub Contract
;; Composite price feeds from suppliers and public data for agricultural inputs

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-oracle (err u101))
(define-constant err-invalid-price (err u102))
(define-constant err-stale-price (err u103))
(define-constant err-asset-not-found (err u104))
(define-constant err-insufficient-data (err u105))

;; Price staleness threshold (in blocks)
(define-constant staleness-threshold u144) ;; ~24 hours

;; Data Variables
(define-data-var emergency-shutdown bool false)

;; Data Maps
(define-map authorized-oracles principal bool)
(define-map asset-prices
  { asset-id: (string-ascii 32) }
  {
    price: uint,
    timestamp: uint,
    block-height: uint,
    submission-count: uint
  }
)

(define-map price-submissions
  { asset-id: (string-ascii 32), oracle: principal }
  {
    price: uint,
    timestamp: uint,
    block-height: uint
  }
)

(define-map asset-metadata
  { asset-id: (string-ascii 32) }
  {
    name: (string-ascii 64),
    unit: (string-ascii 16),
    decimals: uint,
    min-price: uint,
    max-price: uint,
    active: bool
  }
)

;; Initialize contract owner as oracle
(map-set authorized-oracles contract-owner true)

;; Read-only functions
(define-read-only (get-index-price (asset-id (string-ascii 32)))
  (let (
    (price-data (map-get? asset-prices { asset-id: asset-id }))
  )
    (match price-data
      data
        (if (> (- stacks-block-height (get block-height data)) staleness-threshold)
          err-stale-price
          (ok (get price data))
        )
      err-asset-not-found
    )
  )
)

(define-read-only (get-price-data (asset-id (string-ascii 32)))
  (ok (map-get? asset-prices { asset-id: asset-id }))
)

(define-read-only (is-oracle (oracle principal))
  (default-to false (map-get? authorized-oracles oracle))
)

(define-read-only (is-price-fresh (asset-id (string-ascii 32)))
  (let (
    (price-data (map-get? asset-prices { asset-id: asset-id }))
  )
    (match price-data
      data (ok (< (- stacks-block-height (get block-height data)) staleness-threshold))
      (ok false)
    )
  )
)

(define-read-only (get-asset-metadata (asset-id (string-ascii 32)))
  (ok (map-get? asset-metadata { asset-id: asset-id }))
)

(define-read-only (get-oracle-submission (asset-id (string-ascii 32)) (oracle principal))
  (ok (map-get? price-submissions { asset-id: asset-id, oracle: oracle }))
)

(define-read-only (is-shutdown)
  (ok (var-get emergency-shutdown))
)

;; Public functions
(define-public (submit-price (asset-id (string-ascii 32)) (price uint))
  (let (
    (caller tx-sender)
    (metadata (unwrap! (map-get? asset-metadata { asset-id: asset-id }) err-asset-not-found))
  )
    (asserts! (not (var-get emergency-shutdown)) (err u106))
    (asserts! (is-oracle caller) err-not-oracle)
    (asserts! (get active metadata) err-asset-not-found)
    (asserts! (and (>= price (get min-price metadata)) (<= price (get max-price metadata))) err-invalid-price)
    
    ;; Record oracle submission
    (map-set price-submissions
      { asset-id: asset-id, oracle: caller }
      {
        price: price,
        timestamp: burn-block-height,
        block-height: stacks-block-height
      }
    )
    
    ;; Update aggregated price
    (let (
      (current-data (default-to
        { price: u0, timestamp: u0, block-height: u0, submission-count: u0 }
        (map-get? asset-prices { asset-id: asset-id })
      ))
      (new-count (+ (get submission-count current-data) u1))
      (aggregated-price (/ (+ (* (get price current-data) (get submission-count current-data)) price) new-count))
    )
      (map-set asset-prices
        { asset-id: asset-id }
        {
          price: aggregated-price,
          timestamp: burn-block-height,
          block-height: stacks-block-height,
          submission-count: new-count
        }
      )
      (ok aggregated-price)
    )
  )
)

(define-public (register-asset
  (asset-id (string-ascii 32))
  (name (string-ascii 64))
  (unit (string-ascii 16))
  (decimals uint)
  (min-price uint)
  (max-price uint)
)
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (asserts! (< min-price max-price) err-invalid-price)
    
    (map-set asset-metadata
      { asset-id: asset-id }
      {
        name: name,
        unit: unit,
        decimals: decimals,
        min-price: min-price,
        max-price: max-price,
        active: true
      }
    )
    (ok true)
  )
)

(define-public (deactivate-asset (asset-id (string-ascii 32)))
  (let (
    (metadata (unwrap! (map-get? asset-metadata { asset-id: asset-id }) err-asset-not-found))
  )
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    
    (map-set asset-metadata
      { asset-id: asset-id }
      (merge metadata { active: false })
    )
    (ok true)
  )
)

(define-public (add-oracle (oracle principal))
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (map-set authorized-oracles oracle true)
    (ok true)
  )
)

(define-public (remove-oracle (oracle principal))
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (map-set authorized-oracles oracle false)
    (ok true)
  )
)

(define-public (toggle-emergency-shutdown)
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (var-set emergency-shutdown (not (var-get emergency-shutdown)))
    (ok (var-get emergency-shutdown))
  )
)

;; title: index-oracle-hub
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

