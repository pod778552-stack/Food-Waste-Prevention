;; title: donation-tracker
;; version: 1.0.0
;; summary: Log food type, quantity, expiration, pickup verification
;; description: Comprehensive donation tracking system for food waste prevention

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-found (err u101))
(define-constant err-already-picked-up (err u102))
(define-constant err-expired (err u103))
(define-constant err-unauthorized (err u104))
(define-constant err-invalid-quantity (err u105))
(define-constant err-invalid-category (err u106))

;; Food category constants
(define-constant category-produce u1)
(define-constant category-dairy u2)
(define-constant category-protein u3)
(define-constant category-grains u4)
(define-constant category-canned u5)
(define-constant category-frozen u6)
(define-constant category-bakery u7)
(define-constant category-other u8)

;; Data Variables
(define-data-var donation-counter uint u0)
(define-data-var total-pounds-donated uint u0)
(define-data-var total-donations-completed uint u0)
(define-data-var total-meals-provided uint u0)

;; Data Maps

;; Donation records
(define-map donations
  { donation-id: uint }
  {
    donor: principal,
    food-type: (string-ascii 100),
    category: uint,
    quantity-pounds: uint,
    expiration-date: uint,
    pickup-location: (string-ascii 200),
    registered-at: uint,
    picked-up: bool,
    picked-up-at: uint,
    recipient-org: (optional principal),
    notes: (string-ascii 500)
  }
)

;; Donor statistics
(define-map donor-stats
  { donor: principal }
  {
    total-donations: uint,
    total-pounds: uint,
    completed-pickups: uint,
    last-donation: uint
  }
)

;; Recipient organization registry
(define-map recipient-orgs
  { org: principal }
  {
    name: (string-ascii 100),
    verified: bool,
    total-pickups: uint,
    total-pounds-received: uint,
    registered-at: uint
  }
)

;; Category statistics
(define-map category-stats
  { category: uint }
  {
    total-donations: uint,
    total-pounds: uint,
    active-donations: uint
  }
)

;; Location-based statistics
(define-map location-stats
  { location: (string-ascii 200) }
  {
    total-donations: uint,
    total-pounds: uint,
    completed-pickups: uint
  }
)

;; Private Functions

;; Validate food category
(define-private (is-valid-category (category uint))
  (or
    (is-eq category category-produce)
    (is-eq category category-dairy)
    (is-eq category category-protein)
    (is-eq category category-grains)
    (is-eq category category-canned)
    (is-eq category category-frozen)
    (is-eq category category-bakery)
    (is-eq category category-other)
  )
)

;; Calculate meals from pounds (1 meal = 1.2 pounds)
(define-private (calculate-meals (pounds uint))
  (/ (* pounds u10) u12)
)

;; Update donor statistics
(define-private (update-donor-stats (donor principal) (pounds uint) (completed bool))
  (let
    (
      (current-stats (default-to
        { total-donations: u0, total-pounds: u0, completed-pickups: u0, last-donation: u0 }
        (map-get? donor-stats { donor: donor })
      ))
    )
    (map-set donor-stats
      { donor: donor }
      {
        total-donations: (+ (get total-donations current-stats) u1),
        total-pounds: (+ (get total-pounds current-stats) pounds),
        completed-pickups: (if completed (+ (get completed-pickups current-stats) u1) (get completed-pickups current-stats)),
        last-donation: stacks-block-height
      }
    )
  )
)

;; Update category statistics
(define-private (update-category-stats (category uint) (pounds uint) (increment bool))
  (let
    (
      (current-stats (default-to
        { total-donations: u0, total-pounds: u0, active-donations: u0 }
        (map-get? category-stats { category: category })
      ))
    )
    (map-set category-stats
      { category: category }
      {
        total-donations: (+ (get total-donations current-stats) u1),
        total-pounds: (+ (get total-pounds current-stats) pounds),
        active-donations: (if increment
          (+ (get active-donations current-stats) u1)
          (if (> (get active-donations current-stats) u0)
            (- (get active-donations current-stats) u1)
            u0
          )
        )
      }
    )
  )
)

;; Update location statistics
(define-private (update-location-stats (location (string-ascii 200)) (pounds uint) (completed bool))
  (let
    (
      (current-stats (default-to
        { total-donations: u0, total-pounds: u0, completed-pickups: u0 }
        (map-get? location-stats { location: location })
      ))
    )
    (map-set location-stats
      { location: location }
      {
        total-donations: (+ (get total-donations current-stats) u1),
        total-pounds: (+ (get total-pounds current-stats) pounds),
        completed-pickups: (if completed (+ (get completed-pickups current-stats) u1) (get completed-pickups current-stats))
      }
    )
  )
)

;; Public Functions

;; Register a recipient organization
(define-public (register-recipient (org principal) (name (string-ascii 100)))
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (ok (map-set recipient-orgs
      { org: org }
      {
        name: name,
        verified: true,
        total-pickups: u0,
        total-pounds-received: u0,
        registered-at: stacks-block-height
      }
    ))
  )
)

;; Register a new food donation
(define-public (register-donation
  (food-type (string-ascii 100))
  (category uint)
  (quantity-pounds uint)
  (expiration-date uint)
  (pickup-location (string-ascii 200))
  (notes (string-ascii 500))
)
  (let
    (
      (donation-id (+ (var-get donation-counter) u1))
    )
    (asserts! (is-valid-category category) err-invalid-category)
    (asserts! (> quantity-pounds u0) err-invalid-quantity)
    (asserts! (> expiration-date stacks-block-height) err-expired)
    
    ;; Create donation record
    (map-set donations
      { donation-id: donation-id }
      {
        donor: tx-sender,
        food-type: food-type,
        category: category,
        quantity-pounds: quantity-pounds,
        expiration-date: expiration-date,
        pickup-location: pickup-location,
        registered-at: stacks-block-height,
        picked-up: false,
        picked-up-at: u0,
        recipient-org: none,
        notes: notes
      }
    )
    
    ;; Update statistics
    (var-set donation-counter donation-id)
    (var-set total-pounds-donated (+ (var-get total-pounds-donated) quantity-pounds))
    (update-donor-stats tx-sender quantity-pounds false)
    (update-category-stats category quantity-pounds true)
    (update-location-stats pickup-location quantity-pounds false)
    
    (ok donation-id)
  )
)

;; Verify pickup completion
(define-public (verify-pickup (donation-id uint))
  (let
    (
      (donation (unwrap! (map-get? donations { donation-id: donation-id }) err-not-found))
      (org-info (unwrap! (map-get? recipient-orgs { org: tx-sender }) err-unauthorized))
    )
    (asserts! (get verified org-info) err-unauthorized)
    (asserts! (not (get picked-up donation)) err-already-picked-up)
    
    ;; Update donation record
    (map-set donations
      { donation-id: donation-id }
      (merge donation {
        picked-up: true,
        picked-up-at: stacks-block-height,
        recipient-org: (some tx-sender)
      })
    )
    
    ;; Update organization stats
    (map-set recipient-orgs
      { org: tx-sender }
      (merge org-info {
        total-pickups: (+ (get total-pickups org-info) u1),
        total-pounds-received: (+ (get total-pounds-received org-info) (get quantity-pounds donation))
      })
    )
    
    ;; Update global statistics
    (var-set total-donations-completed (+ (var-get total-donations-completed) u1))
    (var-set total-meals-provided (+ (var-get total-meals-provided) (calculate-meals (get quantity-pounds donation))))
    (update-donor-stats (get donor donation) u0 true)
    (update-category-stats (get category donation) u0 false)
    (update-location-stats (get pickup-location donation) u0 true)
    
    (ok true)
  )
)

;; Read-only Functions

;; Get donation details
(define-read-only (get-donation (donation-id uint))
  (map-get? donations { donation-id: donation-id })
)

;; Get donor statistics
(define-read-only (get-donor-stats (donor principal))
  (map-get? donor-stats { donor: donor })
)

;; Get recipient organization info
(define-read-only (get-recipient-org (org principal))
  (map-get? recipient-orgs { org: org })
)

;; Get category statistics
(define-read-only (get-category-stats (category uint))
  (map-get? category-stats { category: category })
)

;; Get location statistics
(define-read-only (get-location-stats (location (string-ascii 200)))
  (map-get? location-stats { location: location })
)

;; Get global statistics
(define-read-only (get-global-stats)
  {
    total-donations: (var-get donation-counter),
    total-pounds-donated: (var-get total-pounds-donated),
    total-donations-completed: (var-get total-donations-completed),
    total-meals-provided: (var-get total-meals-provided)
  }
)

;; Check if food is still safe (not expired)
(define-read-only (is-food-safe (donation-id uint))
  (match (map-get? donations { donation-id: donation-id })
    donation (ok (> (get expiration-date donation) stacks-block-height))
    err-not-found
  )
)

