;; title: Carboncredit
;; version: 1.0.0
;; summary: Local Carbon Credit Marketplace
;; description: A decentralized marketplace for generating, verifying, and trading carbon credits from local environmental projects

(define-trait sip-010-trait
  (
    (get-name () (response (string-ascii 32) uint))
    (get-symbol () (response (string-ascii 32) uint))
    (get-decimals () (response uint uint))
    (get-balance (principal) (response uint uint))
    (get-total-supply () (response uint uint))
    (get-token-uri (uint) (response (optional (string-utf8 256)) uint))
    (transfer (uint principal principal (optional (buff 34))) (response bool uint))
  )
)

(define-fungible-token carbon-credit)

(define-constant CONTRACT-OWNER tx-sender)
(define-constant ERR-OWNER-ONLY (err u100))
(define-constant ERR-NOT-TOKEN-OWNER (err u101))
(define-constant ERR-INSUFFICIENT-BALANCE (err u102))
(define-constant ERR-PROJECT-NOT-FOUND (err u103))
(define-constant ERR-PROJECT-NOT-VERIFIED (err u104))
(define-constant ERR-INVALID-AMOUNT (err u105))
(define-constant ERR-LISTING-NOT-FOUND (err u106))
(define-constant ERR-INSUFFICIENT-PAYMENT (err u107))
(define-constant ERR-SELF-TRANSFER (err u108))
(define-constant ERR-PROJECT-ALREADY-EXISTS (err u109))
(define-constant ERR-INVALID-VERIFICATION (err u110))
(define-constant ERR-IMPACT-NOT-MEASURED (err u111))

(define-data-var token-name (string-ascii 32) "Carbon Credit")
(define-data-var token-symbol (string-ascii 32) "CC")
(define-data-var token-decimals uint u6)
(define-data-var next-project-id uint u1)
(define-data-var next-listing-id uint u1)

(define-map projects 
  { project-id: uint }
  {
    owner: principal,
    name: (string-utf8 256),
    description: (string-utf8 512),
    location: (string-utf8 256),
    project-type: (string-utf8 128),
    credits-issued: uint,
    total-capacity: uint,
    verified: bool,
    created-at: uint,
    verifier: (optional principal)
  }
)

(define-map project-credits
  { project-id: uint, owner: principal }
  { balance: uint }
)

(define-map marketplace-listings
  { listing-id: uint }
  {
    seller: principal,
    project-id: uint,
    amount: uint,
    price-per-credit: uint,
    active: bool,
    created-at: uint
  }
)

(define-map verified-verifiers
  { verifier: principal }
  { active: bool, reputation-score: uint }
)

(define-map project-impact-data
  { project-id: uint }
  {
    has-impact-measurement: bool,
    verified-co2-reduced: uint,
    impact-multiplier: uint,
    last-impact-update: uint
  }
)

(define-public (add-verifier (verifier principal))
  (begin
    (asserts! (is-eq tx-sender CONTRACT-OWNER) ERR-OWNER-ONLY)
    (ok (map-set verified-verifiers { verifier: verifier } { active: true, reputation-score: u100 }))
  )
)

(define-public (register-project (name (string-utf8 256)) (description (string-utf8 512)) (location (string-utf8 256)) (project-type (string-utf8 128)) (total-capacity uint))
  (let ((project-id (var-get next-project-id)))
    (asserts! (> total-capacity u0) ERR-INVALID-AMOUNT)
    (asserts! (is-none (map-get? projects { project-id: project-id })) ERR-PROJECT-ALREADY-EXISTS)
    (map-set projects 
      { project-id: project-id }
      {
        owner: tx-sender,
        name: name,
        description: description,
        location: location,
        project-type: project-type,
        credits-issued: u0,
        total-capacity: total-capacity,
        verified: false,
        created-at: stacks-block-height,
        verifier: none
      }
    )
    (var-set next-project-id (+ project-id u1))
    (ok project-id)
  )
)

(define-public (verify-project (project-id uint))
  (let ((project (unwrap! (map-get? projects { project-id: project-id }) ERR-PROJECT-NOT-FOUND))
        (verifier-info (unwrap! (map-get? verified-verifiers { verifier: tx-sender }) ERR-INVALID-VERIFICATION)))
    (asserts! (get active verifier-info) ERR-INVALID-VERIFICATION)
    (map-set projects 
      { project-id: project-id }
      (merge project { verified: true, verifier: (some tx-sender) })
    )
    (ok true)
  )
)

(define-public (mint-credits (project-id uint) (amount uint))
  (let ((project (unwrap! (map-get? projects { project-id: project-id }) ERR-PROJECT-NOT-FOUND))
        (current-balance (default-to u0 (get balance (map-get? project-credits { project-id: project-id, owner: tx-sender }))))
        (impact-data (map-get? project-impact-data { project-id: project-id }))
        (impact-verified (default-to false (get has-impact-measurement impact-data)))
        (impact-multiplier (default-to u100 (get impact-multiplier impact-data)))
        (adjusted-amount (/ (* amount impact-multiplier) u100)))
    (asserts! (is-eq (get owner project) tx-sender) ERR-NOT-TOKEN-OWNER)
    (asserts! (get verified project) ERR-PROJECT-NOT-VERIFIED)
    (asserts! (> amount u0) ERR-INVALID-AMOUNT)
    (asserts! (<= (+ (get credits-issued project) adjusted-amount) (get total-capacity project)) ERR-INVALID-AMOUNT)
    (try! (ft-mint? carbon-credit adjusted-amount tx-sender))
    (map-set project-credits 
      { project-id: project-id, owner: tx-sender }
      { balance: (+ current-balance adjusted-amount) }
    )
    (map-set projects 
      { project-id: project-id }
      (merge project { credits-issued: (+ (get credits-issued project) adjusted-amount) })
    )
    (ok adjusted-amount)
  )
)

(define-public (create-listing (project-id uint) (amount uint) (price-per-credit uint))
  (let ((listing-id (var-get next-listing-id))
        (user-balance (default-to u0 (get balance (map-get? project-credits { project-id: project-id, owner: tx-sender })))))
    (asserts! (> amount u0) ERR-INVALID-AMOUNT)
    (asserts! (> price-per-credit u0) ERR-INVALID-AMOUNT)
    (asserts! (>= user-balance amount) ERR-INSUFFICIENT-BALANCE)
    (map-set marketplace-listings
      { listing-id: listing-id }
      {
        seller: tx-sender,
        project-id: project-id,
        amount: amount,
        price-per-credit: price-per-credit,
        active: true,
        created-at: stacks-block-height
      }
    )
    (var-set next-listing-id (+ listing-id u1))
    (ok listing-id)
  )
)

(define-public (buy-credits (listing-id uint) (amount uint))
  (let ((listing (unwrap! (map-get? marketplace-listings { listing-id: listing-id }) ERR-LISTING-NOT-FOUND))
        (total-cost (* amount (get price-per-credit listing)))
        (seller-balance (default-to u0 (get balance (map-get? project-credits { project-id: (get project-id listing), owner: (get seller listing) }))))
        (buyer-balance (default-to u0 (get balance (map-get? project-credits { project-id: (get project-id listing), owner: tx-sender })))))
    (asserts! (get active listing) ERR-LISTING-NOT-FOUND)
    (asserts! (> amount u0) ERR-INVALID-AMOUNT)
    (asserts! (<= amount (get amount listing)) ERR-INSUFFICIENT-BALANCE)
    (asserts! (>= seller-balance amount) ERR-INSUFFICIENT-BALANCE)
    (asserts! (not (is-eq tx-sender (get seller listing))) ERR-SELF-TRANSFER)
    (try! (stx-transfer? total-cost tx-sender (get seller listing)))
    (try! (ft-transfer? carbon-credit amount (get seller listing) tx-sender))
    (map-set project-credits 
      { project-id: (get project-id listing), owner: (get seller listing) }
      { balance: (- seller-balance amount) }
    )
    (map-set project-credits 
      { project-id: (get project-id listing), owner: tx-sender }
      { balance: (+ buyer-balance amount) }
    )
    (if (is-eq amount (get amount listing))
      (map-set marketplace-listings 
        { listing-id: listing-id }
        (merge listing { active: false })
      )
      (map-set marketplace-listings 
        { listing-id: listing-id }
        (merge listing { amount: (- (get amount listing) amount) })
      )
    )
    (ok amount)
  )
)

(define-public (retire-credits (project-id uint) (amount uint))
  (let ((user-balance (default-to u0 (get balance (map-get? project-credits { project-id: project-id, owner: tx-sender })))))
    (asserts! (> amount u0) ERR-INVALID-AMOUNT)
    (asserts! (>= user-balance amount) ERR-INSUFFICIENT-BALANCE)
    (try! (ft-burn? carbon-credit amount tx-sender))
    (map-set project-credits 
      { project-id: project-id, owner: tx-sender }
      { balance: (- user-balance amount) }
    )
    (ok amount)
  )
)

(define-public (cancel-listing (listing-id uint))
  (let ((listing (unwrap! (map-get? marketplace-listings { listing-id: listing-id }) ERR-LISTING-NOT-FOUND)))
    (asserts! (is-eq tx-sender (get seller listing)) ERR-NOT-TOKEN-OWNER)
    (asserts! (get active listing) ERR-LISTING-NOT-FOUND)
    (map-set marketplace-listings 
      { listing-id: listing-id }
      (merge listing { active: false })
    )
    (ok true)
  )
)

(define-public (transfer-credits (project-id uint) (amount uint) (recipient principal))
  (let ((sender-balance (default-to u0 (get balance (map-get? project-credits { project-id: project-id, owner: tx-sender }))))
        (recipient-balance (default-to u0 (get balance (map-get? project-credits { project-id: project-id, owner: recipient })))))
    (asserts! (> amount u0) ERR-INVALID-AMOUNT)
    (asserts! (>= sender-balance amount) ERR-INSUFFICIENT-BALANCE)
    (asserts! (not (is-eq tx-sender recipient)) ERR-SELF-TRANSFER)
    (try! (ft-transfer? carbon-credit amount tx-sender recipient))
    (map-set project-credits 
      { project-id: project-id, owner: tx-sender }
      { balance: (- sender-balance amount) }
    )
    (map-set project-credits 
      { project-id: project-id, owner: recipient }
      { balance: (+ recipient-balance amount) }
    )
    (ok amount)
  )
)

(define-read-only (get-project (project-id uint))
  (map-get? projects { project-id: project-id })
)

(define-read-only (get-project-credits (project-id uint) (owner principal))
  (default-to u0 (get balance (map-get? project-credits { project-id: project-id, owner: owner })))
)

(define-read-only (get-listing (listing-id uint))
  (map-get? marketplace-listings { listing-id: listing-id })
)

(define-read-only (get-verifier-info (verifier principal))
  (map-get? verified-verifiers { verifier: verifier })
)

(define-read-only (get-total-projects)
  (- (var-get next-project-id) u1)
)

(define-read-only (get-total-listings)
  (- (var-get next-listing-id) u1)
)

(define-read-only (get-name)
  (ok (var-get token-name))
)

(define-read-only (get-symbol)
  (ok (var-get token-symbol))
)

(define-read-only (get-decimals)
  (ok (var-get token-decimals))
)

(define-read-only (get-balance (account principal))
  (ok (ft-get-balance carbon-credit account))
)

(define-read-only (get-total-supply)
  (ok (ft-get-supply carbon-credit))
)

(define-read-only (get-token-uri (token-id uint))
  (ok none)
)

(define-public (transfer (amount uint) (sender principal) (recipient principal) (memo (optional (buff 34))))
  (begin
    (asserts! (or (is-eq tx-sender sender) (is-eq contract-caller sender)) ERR-NOT-TOKEN-OWNER)
    (ft-transfer? carbon-credit amount sender recipient)
  )
)

(define-private (is-project-owner (project-id uint) (user principal))
  (match (map-get? projects { project-id: project-id })
    project (is-eq (get owner project) user)
    false
  )
)

(define-private (calculate-listing-value (listing-id uint))
  (match (map-get? marketplace-listings { listing-id: listing-id })
    listing (* (get amount listing) (get price-per-credit listing))
    u0
  )
)

(define-read-only (get-project-stats (project-id uint))
  (match (map-get? projects { project-id: project-id })
    project (some {
      credits-issued: (get credits-issued project),
      capacity-remaining: (- (get total-capacity project) (get credits-issued project)),
      utilization-rate: (/ (* (get credits-issued project) u100) (get total-capacity project))
    })
    none
  )
)

(define-read-only (get-user-portfolio (user principal))
  (let ((total-balance (ft-get-balance carbon-credit user)))
    {
      total-credits: total-balance,
      total-value: total-balance,
      liquid-balance: total-balance
    }
  )
)

(define-read-only (get-project-impact-data (project-id uint))
  (map-get? project-impact-data { project-id: project-id })
)

(define-read-only (get-enhanced-project-stats (project-id uint))
  (match (map-get? projects { project-id: project-id })
    project 
    (let ((impact-data (map-get? project-impact-data { project-id: project-id })))
      (some {
        credits-issued: (get credits-issued project),
        capacity-remaining: (- (get total-capacity project) (get credits-issued project)),
        utilization-rate: (/ (* (get credits-issued project) u100) (get total-capacity project)),
        has-impact-verification: (default-to false (get has-impact-measurement impact-data)),
        verified-co2-reduced: (default-to u0 (get verified-co2-reduced impact-data)),
        impact-multiplier: (default-to u100 (get impact-multiplier impact-data))
      })
    )
    none
  )
)

(define-public (batch-mint-credits (project-id uint) (amounts (list 20 uint)))
  (let ((project (unwrap! (map-get? projects { project-id: project-id }) ERR-PROJECT-NOT-FOUND)))
    (asserts! (is-eq (get owner project) tx-sender) ERR-NOT-TOKEN-OWNER)
    (asserts! (get verified project) ERR-PROJECT-NOT-VERIFIED)
    (ok (fold mint-credit-batch amounts { project-id: project-id, total: u0 }))
  )
)

(define-private (mint-credit-batch (amount uint) (context { project-id: uint, total: uint }))
  (let ((project-id (get project-id context))
        (current-total (get total context)))
    (match (mint-credits project-id amount)
      success { project-id: project-id, total: (+ current-total amount) }
      error context
    )
  )
)

(define-read-only (get-active-listings-by-project (project-id uint))
  (let ((listings (list)))
    (ok listings)
  )
)

(define-public (update-listing-price (listing-id uint) (new-price uint))
  (let ((listing (unwrap! (map-get? marketplace-listings { listing-id: listing-id }) ERR-LISTING-NOT-FOUND)))
    (asserts! (is-eq tx-sender (get seller listing)) ERR-NOT-TOKEN-OWNER)
    (asserts! (get active listing) ERR-LISTING-NOT-FOUND)
    (asserts! (> new-price u0) ERR-INVALID-AMOUNT)
    (map-set marketplace-listings 
      { listing-id: listing-id }
      (merge listing { price-per-credit: new-price })
    )
    (ok true)
  )
)

(define-public (update-project-impact (project-id uint) (verified-co2-reduced uint) (impact-multiplier uint))
  (let ((project (unwrap! (map-get? projects { project-id: project-id }) ERR-PROJECT-NOT-FOUND)))
    (asserts! (is-eq tx-sender CONTRACT-OWNER) ERR-OWNER-ONLY)
    (map-set project-impact-data
      { project-id: project-id }
      {
        has-impact-measurement: true,
        verified-co2-reduced: verified-co2-reduced,
        impact-multiplier: impact-multiplier,
        last-impact-update: stacks-block-height
      }
    )
    (ok true)
  )
)
