;; Agricultural Data Marketplace Smart Contract
;; Allows farmers to sell anonymized crop data to researchers

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-found (err u101))
(define-constant err-unauthorized (err u102))
(define-constant err-already-exists (err u103))
(define-constant err-invalid-price (err u104))
(define-constant err-insufficient-funds (err u105))
(define-constant err-listing-inactive (err u106))
(define-constant err-already-purchased (err u107))
(define-constant err-invalid-rating (err u108))
(define-constant err-not-purchased (err u109))
(define-constant err-no-earnings (err u110))
(define-constant err-invalid-category (err u111))
(define-constant err-self-purchase (err u112))

;; Data category constants
(define-constant category-soil u1)
(define-constant category-yield u2)
(define-constant category-weather u3)
(define-constant category-irrigation u4)
(define-constant category-pest u5)
(define-constant category-fertilizer u6)
(define-constant category-harvest u7)
(define-constant category-seasonal u8)

;; Platform fee percentage (5%)
(define-constant platform-fee-percent u5)

;; Data Variables
(define-data-var next-listing-id uint u1)
(define-data-var next-purchase-id uint u1)
(define-data-var total-providers uint u0)
(define-data-var total-listings uint u0)
(define-data-var total-purchases uint u0)
(define-data-var platform-earnings uint u0)

;; Data Maps

;; Provider registration and profile
(define-map providers
  principal
  {
    registered-at: uint,
    total-listings: uint,
    total-sales: uint,
    total-earnings: uint,
    withdrawable-balance: uint,
    rating-sum: uint,
    rating-count: uint,
    active: bool
  }
)

;; Data listings
(define-map listings
  uint
  {
    provider: principal,
    title: (string-ascii 100),
    description: (string-ascii 500),
    category: uint,
    data-hash: (string-ascii 64),
    price: uint,
    created-at: uint,
    updated-at: uint,
    purchase-count: uint,
    rating-sum: uint,
    rating-count: uint,
    active: bool
  }
)

;; Purchase records
(define-map purchases
  uint
  {
    listing-id: uint,
    buyer: principal,
    provider: principal,
    price-paid: uint,
    purchased-at: uint,
    rated: bool,
    access-granted: bool
  }
)

;; Track if buyer has purchased specific listing
(define-map buyer-listing-purchases
  { buyer: principal, listing-id: uint }
  uint
)

;; Track purchases by buyer
(define-map buyer-purchase-ids
  { buyer: principal, index: uint }
  uint
)

(define-map buyer-purchase-count
  principal
  uint
)

;; Track listings by provider
(define-map provider-listing-ids
  { provider: principal, index: uint }
  uint
)

;; Private Functions

(define-private (calculate-platform-fee (price uint))
  (/ (* price platform-fee-percent) u100)
)

(define-private (calculate-provider-payment (price uint))
  (- price (calculate-platform-fee price))
)

(define-private (is-valid-category (category uint))
  (and (>= category u1) (<= category u8))
)

;; Public Functions

;; Register as a data provider
(define-public (register-provider)
  (let
    (
      (caller tx-sender)
    )
    (asserts! (is-none (map-get? providers caller)) err-already-exists)
    (map-set providers caller {
      registered-at: stacks-block-height,
      total-listings: u0,
      total-sales: u0,
      total-earnings: u0,
      withdrawable-balance: u0,
      rating-sum: u0,
      rating-count: u0,
      active: true
    })
    (var-set total-providers (+ (var-get total-providers) u1))
    (ok true)
  )
)

;; Create a new data listing
(define-public (create-listing 
  (title (string-ascii 100))
  (description (string-ascii 500))
  (category uint)
  (data-hash (string-ascii 64))
  (price uint)
)
  (let
    (
      (caller tx-sender)
      (listing-id (var-get next-listing-id))
      (provider-data (unwrap! (map-get? providers caller) err-unauthorized))
    )
    (asserts! (get active provider-data) err-unauthorized)
    (asserts! (> price u0) err-invalid-price)
    (asserts! (is-valid-category category) err-invalid-category)
    
    (map-set listings listing-id {
      provider: caller,
      title: title,
      description: description,
      category: category,
      data-hash: data-hash,
      price: price,
      created-at: stacks-block-height,
      updated-at: stacks-block-height,
      purchase-count: u0,
      rating-sum: u0,
      rating-count: u0,
      active: true
    })
    
    ;; Update provider stats
    (map-set providers caller
      (merge provider-data { 
        total-listings: (+ (get total-listings provider-data) u1)
      })
    )
    
    ;; Track listing for provider
    (map-set provider-listing-ids
      { provider: caller, index: (get total-listings provider-data) }
      listing-id
    )
    
    (var-set next-listing-id (+ listing-id u1))
    (var-set total-listings (+ (var-get total-listings) u1))
    (ok listing-id)
  )
)

;; Update listing price
(define-public (update-listing-price (listing-id uint) (new-price uint))
  (let
    (
      (caller tx-sender)
      (listing (unwrap! (map-get? listings listing-id) err-not-found))
    )
    (asserts! (is-eq caller (get provider listing)) err-unauthorized)
    (asserts! (> new-price u0) err-invalid-price)
    (asserts! (get active listing) err-listing-inactive)
    
    (map-set listings listing-id
      (merge listing {
        price: new-price,
        updated-at: stacks-block-height
      })
    )
    (ok true)
  )
)

;; Delist data (deactivate listing)
(define-public (delist-data (listing-id uint))
  (let
    (
      (caller tx-sender)
      (listing (unwrap! (map-get? listings listing-id) err-not-found))
    )
    (asserts! (is-eq caller (get provider listing)) err-unauthorized)
    
    (map-set listings listing-id
      (merge listing {
        active: false,
        updated-at: stacks-block-height
      })
    )
    (ok true)
  )
)

;; Reactivate a delisted data listing
(define-public (relist-data (listing-id uint))
  (let
    (
      (caller tx-sender)
      (listing (unwrap! (map-get? listings listing-id) err-not-found))
    )
    (asserts! (is-eq caller (get provider listing)) err-unauthorized)
    
    (map-set listings listing-id
      (merge listing {
        active: true,
        updated-at: stacks-block-height
      })
    )
    (ok true)
  )
)

;; Purchase data access
(define-public (purchase-data (listing-id uint))
  (let
    (
      (caller tx-sender)
      (listing (unwrap! (map-get? listings listing-id) err-not-found))
      (provider (get provider listing))
      (price (get price listing))
      (purchase-id (var-get next-purchase-id))
      (provider-data (unwrap! (map-get? providers provider) err-not-found))
      (platform-fee (calculate-platform-fee price))
      (provider-payment (calculate-provider-payment price))
      (buyer-count (default-to u0 (map-get? buyer-purchase-count caller)))
    )
    (asserts! (get active listing) err-listing-inactive)
    (asserts! (not (is-eq caller provider)) err-self-purchase)
    (asserts! (is-none (map-get? buyer-listing-purchases { buyer: caller, listing-id: listing-id })) 
              err-already-purchased)
    
    ;; Transfer payment from buyer
    (try! (stx-transfer? price caller (as-contract tx-sender)))
    
    ;; Record purchase
    (map-set purchases purchase-id {
      listing-id: listing-id,
      buyer: caller,
      provider: provider,
      price-paid: price,
      purchased-at: stacks-block-height,
      rated: false,
      access-granted: true
    })
    
    ;; Track buyer's purchase
    (map-set buyer-listing-purchases
      { buyer: caller, listing-id: listing-id }
      purchase-id
    )
    
    (map-set buyer-purchase-ids
      { buyer: caller, index: buyer-count }
      purchase-id
    )
    
    (map-set buyer-purchase-count caller (+ buyer-count u1))
    
    ;; Update provider earnings
    (map-set providers provider
      (merge provider-data {
        total-sales: (+ (get total-sales provider-data) u1),
        total-earnings: (+ (get total-earnings provider-data) provider-payment),
        withdrawable-balance: (+ (get withdrawable-balance provider-data) provider-payment)
      })
    )
    
    ;; Update listing stats
    (map-set listings listing-id
      (merge listing {
        purchase-count: (+ (get purchase-count listing) u1)
      })
    )
    
    ;; Update platform earnings
    (var-set platform-earnings (+ (var-get platform-earnings) platform-fee))
    (var-set next-purchase-id (+ purchase-id u1))
    (var-set total-purchases (+ (var-get total-purchases) u1))
    
    (ok purchase-id)
  )
)

;; Rate purchased data (1-5 stars)
(define-public (rate-data (purchase-id uint) (rating uint))
  (let
    (
      (caller tx-sender)
      (purchase (unwrap! (map-get? purchases purchase-id) err-not-found))
      (listing-id (get listing-id purchase))
      (listing (unwrap! (map-get? listings listing-id) err-not-found))
      (provider (get provider listing))
      (provider-data (unwrap! (map-get? providers provider) err-not-found))
    )
    (asserts! (is-eq caller (get buyer purchase)) err-unauthorized)
    (asserts! (not (get rated purchase)) err-already-exists)
    (asserts! (and (>= rating u1) (<= rating u5)) err-invalid-rating)
    
    ;; Update purchase record
    (map-set purchases purchase-id
      (merge purchase { rated: true })
    )
    
    ;; Update listing rating
    (map-set listings listing-id
      (merge listing {
        rating-sum: (+ (get rating-sum listing) rating),
        rating-count: (+ (get rating-count listing) u1)
      })
    )
    
    ;; Update provider rating
    (map-set providers provider
      (merge provider-data {
        rating-sum: (+ (get rating-sum provider-data) rating),
        rating-count: (+ (get rating-count provider-data) u1)
      })
    )
    
    (ok true)
  )
)

;; Withdraw earnings for providers
(define-public (withdraw-earnings)
  (let
    (
      (caller tx-sender)
      (provider-data (unwrap! (map-get? providers caller) err-unauthorized))
      (balance (get withdrawable-balance provider-data))
    )
    (asserts! (> balance u0) err-no-earnings)
    
    ;; Transfer earnings to provider
    (try! (as-contract (stx-transfer? balance tx-sender caller)))
    
    ;; Update provider balance
    (map-set providers caller
      (merge provider-data { withdrawable-balance: u0 })
    )
    
    (ok balance)
  )
)

;; Admin function to withdraw platform fees
(define-public (withdraw-platform-fees)
  (let
    (
      (caller tx-sender)
      (fees (var-get platform-earnings))
    )
    (asserts! (is-eq caller contract-owner) err-owner-only)
    (asserts! (> fees u0) err-no-earnings)
    
    (try! (as-contract (stx-transfer? fees tx-sender contract-owner)))
    (var-set platform-earnings u0)
    
    (ok fees)
  )
)

;; Read-Only Functions

;; Get provider information
(define-read-only (get-provider-info (provider principal))
  (map-get? providers provider)
)

;; Get listing details
(define-read-only (get-listing-details (listing-id uint))
  (map-get? listings listing-id)
)

;; Get purchase details
(define-read-only (get-purchase-details (purchase-id uint))
  (map-get? purchases purchase-id)
)

;; Get provider rating (returns average rating * 100 for precision)
(define-read-only (get-provider-rating (provider principal))
  (match (map-get? providers provider)
    provider-data
      (if (> (get rating-count provider-data) u0)
        (ok (/ (* (get rating-sum provider-data) u100) (get rating-count provider-data)))
        (ok u0)
      )
    err-not-found
  )
)

;; Get listing rating (returns average rating * 100 for precision)
(define-read-only (get-listing-rating (listing-id uint))
  (match (map-get? listings listing-id)
    listing
      (if (> (get rating-count listing) u0)
        (ok (/ (* (get rating-sum listing) u100) (get rating-count listing)))
        (ok u0)
      )
    err-not-found
  )
)

;; Check if buyer has purchased specific listing
(define-read-only (has-purchased (buyer principal) (listing-id uint))
  (is-some (map-get? buyer-listing-purchases { buyer: buyer, listing-id: listing-id }))
)

;; Get buyer's purchase count
(define-read-only (get-buyer-purchase-count (buyer principal))
  (ok (default-to u0 (map-get? buyer-purchase-count buyer)))
)

;; Get specific purchase ID for buyer and listing
(define-read-only (get-buyer-listing-purchase (buyer principal) (listing-id uint))
  (map-get? buyer-listing-purchases { buyer: buyer, listing-id: listing-id })
)

;; Get purchase ID by buyer index
(define-read-only (get-buyer-purchase-id (buyer principal) (index uint))
  (map-get? buyer-purchase-ids { buyer: buyer, index: index })
)

;; Get provider's listing ID by index
(define-read-only (get-provider-listing-id (provider principal) (index uint))
  (map-get? provider-listing-ids { provider: provider, index: index })
)

;; Get marketplace statistics
(define-read-only (get-marketplace-stats)
  (ok {
    total-providers: (var-get total-providers),
    total-listings: (var-get total-listings),
    total-purchases: (var-get total-purchases),
    next-listing-id: (var-get next-listing-id),
    next-purchase-id: (var-get next-purchase-id)
  })
)

;; Get platform earnings
(define-read-only (get-platform-earnings)
  (ok (var-get platform-earnings))
)

;; Check if address is contract owner
(define-read-only (is-contract-owner (address principal))
  (ok (is-eq address contract-owner))
)

;; title: agri-data-marketplace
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

