;; title: impact-rewards
;; version: 1.0.0
;; summary: Issue tokens for pounds donated, redeem for grocery discounts
;; description: Tokenized incentive system rewarding food donors with redeemable points

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u200))
(define-constant err-insufficient-balance (err u201))
(define-constant err-invalid-amount (err u202))
(define-constant err-merchant-not-found (err u203))
(define-constant err-voucher-not-found (err u204))
(define-constant err-voucher-already-redeemed (err u205))
(define-constant err-tier-not-found (err u206))
(define-constant err-invalid-discount (err u207))

;; Token conversion (1 token = 1 pound donated)
(define-constant tokens-per-pound u1)

;; Tier thresholds (in total pounds)
(define-constant tier-bronze u0)
(define-constant tier-silver u100)
(define-constant tier-gold u500)
(define-constant tier-platinum u1000)

;; Tier multipliers (in basis points, 100 = 1.0x)
(define-constant multiplier-bronze u100)
(define-constant multiplier-silver u110)   ;; 1.1x bonus
(define-constant multiplier-gold u125)     ;; 1.25x bonus
(define-constant multiplier-platinum u150) ;; 1.5x bonus

;; Data Variables
(define-data-var total-tokens-issued uint u0)
(define-data-var total-tokens-redeemed uint u0)
(define-data-var total-users uint u0)
(define-data-var voucher-counter uint u0)

;; Data Maps

;; User token balances and stats
(define-map user-balances
  { user: principal }
  {
    available-tokens: uint,
    total-earned: uint,
    total-redeemed: uint,
    total-pounds-donated: uint,
    current-tier: uint,
    joined-at: uint,
    last-activity: uint
  }
)

;; Partner merchants
(define-map merchants
  { merchant-id: (string-ascii 50) }
  {
    name: (string-ascii 100),
    active: bool,
    discount-rate: uint,  ;; Percentage discount (5-20)
    tokens-required: uint,
    total-redemptions: uint,
    registered-at: uint
  }
)

;; Discount vouchers
(define-map vouchers
  { voucher-id: uint }
  {
    user: principal,
    merchant-id: (string-ascii 50),
    discount-amount: uint,
    tokens-spent: uint,
    created-at: uint,
    redeemed: bool,
    redeemed-at: uint
  }
)

;; Impact metrics
(define-map impact-metrics
  { metric-id: uint }
  {
    total-pounds-saved: uint,
    estimated-meals: uint,
    co2-prevented: uint,  ;; in pounds
    families-served: uint,
    calculated-at: uint
  }
)

;; User tier history
(define-map tier-history
  { user: principal, tier: uint }
  {
    achieved-at: uint,
    total-pounds-at-achievement: uint
  }
)

;; Private Functions

;; Calculate tier based on total pounds donated
(define-private (calculate-tier (total-pounds uint))
  (if (>= total-pounds tier-platinum)
    tier-platinum
    (if (>= total-pounds tier-gold)
      tier-gold
      (if (>= total-pounds tier-silver)
        tier-silver
        tier-bronze
      )
    )
  )
)

;; Get multiplier for tier
(define-private (get-tier-multiplier (tier uint))
  (if (is-eq tier tier-platinum)
    multiplier-platinum
    (if (is-eq tier tier-gold)
      multiplier-gold
      (if (is-eq tier tier-silver)
        multiplier-silver
        multiplier-bronze
      )
    )
  )
)

;; Calculate tokens with tier bonus
(define-private (calculate-tokens-with-bonus (pounds uint) (tier uint))
  (let
    (
      (base-tokens (* pounds tokens-per-pound))
      (multiplier (get-tier-multiplier tier))
    )
    (/ (* base-tokens multiplier) u100)
  )
)

;; Public Functions

;; Register a partner merchant
(define-public (register-merchant 
  (merchant-id (string-ascii 50))
  (name (string-ascii 100))
  (discount-rate uint)
  (tokens-required uint)
)
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (asserts! (and (>= discount-rate u5) (<= discount-rate u20)) err-invalid-discount)
    (ok (map-set merchants
      { merchant-id: merchant-id }
      {
        name: name,
        active: true,
        discount-rate: discount-rate,
        tokens-required: tokens-required,
        total-redemptions: u0,
        registered-at: stacks-block-height
      }
    ))
  )
)

;; Issue tokens for verified donation
(define-public (issue-tokens (user principal) (pounds uint))
  (let
    (
      (current-balance (default-to
        { available-tokens: u0, total-earned: u0, total-redeemed: u0, total-pounds-donated: u0, current-tier: tier-bronze, joined-at: stacks-block-height, last-activity: u0 }
        (map-get? user-balances { user: user })
      ))
      (new-total-pounds (+ (get total-pounds-donated current-balance) pounds))
      (new-tier (calculate-tier new-total-pounds))
      (tokens-to-issue (calculate-tokens-with-bonus pounds new-tier))
    )
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (asserts! (> pounds u0) err-invalid-amount)
    
    ;; Update user balance
    (map-set user-balances
      { user: user }
      {
        available-tokens: (+ (get available-tokens current-balance) tokens-to-issue),
        total-earned: (+ (get total-earned current-balance) tokens-to-issue),
        total-redeemed: (get total-redeemed current-balance),
        total-pounds-donated: new-total-pounds,
        current-tier: new-tier,
        joined-at: (get joined-at current-balance),
        last-activity: stacks-block-height
      }
    )
    
    ;; Record tier achievement if upgraded
    (if (> new-tier (get current-tier current-balance))
      (map-set tier-history
        { user: user, tier: new-tier }
        {
          achieved-at: stacks-block-height,
          total-pounds-at-achievement: new-total-pounds
        }
      )
      true
    )
    
    ;; Update global stats
    (var-set total-tokens-issued (+ (var-get total-tokens-issued) tokens-to-issue))
    (if (is-eq (get total-earned current-balance) u0)
      (var-set total-users (+ (var-get total-users) u1))
      true
    )
    
    (ok tokens-to-issue)
  )
)

;; Redeem tokens for discount voucher
(define-public (redeem-tokens (merchant-id (string-ascii 50)))
  (let
    (
      (user-balance (unwrap! (map-get? user-balances { user: tx-sender }) err-insufficient-balance))
      (merchant (unwrap! (map-get? merchants { merchant-id: merchant-id }) err-merchant-not-found))
      (voucher-id (+ (var-get voucher-counter) u1))
    )
    (asserts! (get active merchant) err-merchant-not-found)
    (asserts! (>= (get available-tokens user-balance) (get tokens-required merchant)) err-insufficient-balance)
    
    ;; Create voucher
    (map-set vouchers
      { voucher-id: voucher-id }
      {
        user: tx-sender,
        merchant-id: merchant-id,
        discount-amount: (get discount-rate merchant),
        tokens-spent: (get tokens-required merchant),
        created-at: stacks-block-height,
        redeemed: false,
        redeemed-at: u0
      }
    )
    
    ;; Update user balance
    (map-set user-balances
      { user: tx-sender }
      (merge user-balance {
        available-tokens: (- (get available-tokens user-balance) (get tokens-required merchant)),
        total-redeemed: (+ (get total-redeemed user-balance) (get tokens-required merchant)),
        last-activity: stacks-block-height
      })
    )
    
    ;; Update merchant stats
    (map-set merchants
      { merchant-id: merchant-id }
      (merge merchant {
        total-redemptions: (+ (get total-redemptions merchant) u1)
      })
    )
    
    ;; Update global stats
    (var-set voucher-counter voucher-id)
    (var-set total-tokens-redeemed (+ (var-get total-tokens-redeemed) (get tokens-required merchant)))
    
    (ok voucher-id)
  )
)

;; Mark voucher as redeemed (by merchant)
(define-public (mark-voucher-redeemed (voucher-id uint))
  (let
    (
      (voucher (unwrap! (map-get? vouchers { voucher-id: voucher-id }) err-voucher-not-found))
    )
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (asserts! (not (get redeemed voucher)) err-voucher-already-redeemed)
    
    (ok (map-set vouchers
      { voucher-id: voucher-id }
      (merge voucher {
        redeemed: true,
        redeemed-at: stacks-block-height
      })
    ))
  )
)

;; Record impact metrics
(define-public (record-impact
  (metric-id uint)
  (pounds-saved uint)
  (meals uint)
  (co2 uint)
  (families uint)
)
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (ok (map-set impact-metrics
      { metric-id: metric-id }
      {
        total-pounds-saved: pounds-saved,
        estimated-meals: meals,
        co2-prevented: co2,
        families-served: families,
        calculated-at: stacks-block-height
      }
    ))
  )
)

;; Read-only Functions

;; Get user balance and stats
(define-read-only (get-user-balance (user principal))
  (map-get? user-balances { user: user })
)

;; Get merchant info
(define-read-only (get-merchant (merchant-id (string-ascii 50)))
  (map-get? merchants { merchant-id: merchant-id })
)

;; Get voucher details
(define-read-only (get-voucher (voucher-id uint))
  (map-get? vouchers { voucher-id: voucher-id })
)

;; Get impact metrics
(define-read-only (get-impact-metrics (metric-id uint))
  (map-get? impact-metrics { metric-id: metric-id })
)

;; Get tier achievement
(define-read-only (get-tier-achievement (user principal) (tier uint))
  (map-get? tier-history { user: user, tier: tier })
)

;; Get global statistics
(define-read-only (get-global-stats)
  {
    total-tokens-issued: (var-get total-tokens-issued),
    total-tokens-redeemed: (var-get total-tokens-redeemed),
    total-users: (var-get total-users),
    total-vouchers: (var-get voucher-counter)
  }
)

;; Calculate potential tokens for pounds
(define-read-only (calculate-potential-tokens (user principal) (pounds uint))
  (match (map-get? user-balances { user: user })
    balance
      (let
        (
          (future-pounds (+ (get total-pounds-donated balance) pounds))
          (future-tier (calculate-tier future-pounds))
        )
        (ok (calculate-tokens-with-bonus pounds future-tier))
      )
    (ok (calculate-tokens-with-bonus pounds tier-bronze))
  )
)

