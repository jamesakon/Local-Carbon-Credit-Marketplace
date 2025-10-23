;; title: Carboncredit
;; version: 2.1.0
;; summary: Local Carbon Credit Marketplace & Impact Tracking
;; description: Unified contract for carbon credit marketplace, trading, and verified environmental impact measurement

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
(define-constant ERR-NOT-AUTHORIZED (err u112))
(define-constant ERR-BENEFICIARY-NOT-FOUND (err u113))
(define-constant ERR-INVALID-BENEFICIARY-COUNT (err u114))
(define-constant ERR-WEIGHT-SUM-INVALID (err u115))
(define-constant ERR-AUCTION-NOT-FOUND (err u116))
(define-constant ERR-AUCTION-EXPIRED (err u117))
(define-constant ERR-AUCTION-ACTIVE (err u118))
(define-constant ERR-BID-TOO-LOW (err u119))
(define-constant ERR-NOT-AUCTION-SELLER (err u120))
(define-constant ERR-INVALID-AUCTION-DURATION (err u121))
(define-constant ERR-IMPACT-OWNER-ONLY (err u300))
(define-constant ERR-IMPACT-PROJECT-NOT-FOUND (err u301))
(define-constant ERR-INVALID-PROJECT-TYPE (err u302))
(define-constant ERR-INSUFFICIENT-IMPACT-DATA (err u303))
(define-constant ERR-IMPACT-NOT-VERIFIED (err u304))
(define-constant ERR-INVALID-IMPACT-PARAMETERS (err u305))
(define-constant ERR-GOVERNANCE-NOT-FOUND (err u400))
(define-constant ERR-GOVERNANCE-VOTING-EXPIRED (err u401))
(define-constant ERR-GOVERNANCE-INSUFFICIENT-POWER (err u402))
(define-constant ERR-GOVERNANCE-ALREADY-VOTED (err u403))
(define-constant ERR-GOVERNANCE-QUORUM-NOT-MET (err u404))
(define-constant ERR-GOVERNANCE-REJECTED (err u405))
(define-constant ERR-GOVERNANCE-EXECUTION-FAILED (err u406))
(define-constant CO2-PER-TREE u22)
(define-constant CO2-PER-MWH-SOLAR u467)
(define-constant CO2-PER-MWH-WIND u533)
(define-constant EFFICIENCY-BASELINE u100)
(define-constant BLOCKS-PER-YEAR u52560)
(define-constant GOVERNANCE-VOTING-DURATION u1440)
(define-constant GOVERNANCE-QUORUM-THRESHOLD u1)
(define-constant GOVERNANCE-APPROVAL-THRESHOLD u66)

(define-data-var token-name (string-ascii 32) "Carbon Credit")
(define-data-var token-symbol (string-ascii 32) "CC")
(define-data-var token-decimals uint u6)
(define-data-var next-project-id uint u1)
(define-data-var next-listing-id uint u1)
(define-data-var next-auction-id uint u1)
(define-data-var next-proposal-id uint u1)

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

(define-map beneficiary-registry
  { project-id: uint }
  { beneficiaries: (list 50 principal), weights: (list 50 uint), total-weight: uint }
)

(define-map beneficiary-info
  { project-id: uint, beneficiary: principal }
  { weight: uint, registered: bool }
)

(define-map auctions
  { auction-id: uint }
  {
    seller: principal,
    project-id: uint,
    quantity: uint,
    start-block: uint,
    end-block: uint,
    min-bid: uint,
    status: (string-ascii 20)
  }
)

(define-map highest-bids
  { auction-id: uint }
  { bidder: principal, amount: uint }
)

(define-map impact-measurements
  { project-id: uint }
  {
    project-type: (string-utf8 128),
    baseline-co2: uint,
    actual-co2-reduced: uint,
    measurement-timestamp: uint,
    verification-status: bool,
    parameters: {
      trees-planted: uint,
      energy-capacity: uint,
      efficiency-improvement: uint,
      project-area: uint
    },
    verifier: (optional principal)
  }
)

(define-map impact-history
  { project-id: uint, timestamp: uint }
  {
    co2-reduced: uint,
    measurement-method: (string-utf8 64),
    verified: bool
  }
)

(define-map authorized-impact-verifiers
  { verifier: principal }
  { active: bool, specialization: (string-utf8 128) }
)

(define-map governance-proposals
  { proposal-id: uint }
  {
    proposer: principal,
    title: (string-utf8 256),
    description: (string-utf8 512),
    status: (string-ascii 20),
    votes-for: uint,
    votes-against: uint,
    start-block: uint,
    end-block: uint,
    total-participants: uint
  }
)

(define-map governance-votes
  { proposal-id: uint, voter: principal }
  { vote-type: (string-ascii 10), voting-power: uint }
)

(define-map governance-voting-power
  { user: principal }
  { locked-amount: uint, release-block: uint }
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

(define-private (register-beneficiary-info-at-index (weight uint) (context { project-id: uint, index: uint, beneficiaries: (list 50 principal) }))
  (let ((project-id (get project-id context))
        (index (get index context))
        (beneficiaries (get beneficiaries context))
        (beneficiary (unwrap-panic (element-at beneficiaries index))))
    (map-set beneficiary-info
      { project-id: project-id, beneficiary: beneficiary }
      { weight: weight, registered: true })
    { project-id: project-id, index: (+ index u1), beneficiaries: beneficiaries }
  )
)

(define-public (register-beneficiaries (project-id uint) (beneficiaries (list 50 principal)) (weights (list 50 uint)))
  (let ((project (unwrap! (map-get? projects { project-id: project-id }) ERR-PROJECT-NOT-FOUND))
        (beneficiary-count (len beneficiaries))
        (weight-count (len weights))
        (total-weight (fold + weights u0)))
    (asserts! (is-eq tx-sender (get owner project)) ERR-NOT-AUTHORIZED)
    (asserts! (is-eq beneficiary-count weight-count) ERR-INVALID-BENEFICIARY-COUNT)
    (asserts! (> beneficiary-count u0) ERR-INVALID-BENEFICIARY-COUNT)
    (asserts! (<= beneficiary-count u50) ERR-INVALID-BENEFICIARY-COUNT)
    (asserts! (> total-weight u0) ERR-WEIGHT-SUM-INVALID)
    (map-set beneficiary-registry
      { project-id: project-id }
      { beneficiaries: beneficiaries, weights: weights, total-weight: total-weight })
    (fold register-beneficiary-info-at-index 
      weights
      { project-id: project-id, index: u0, beneficiaries: beneficiaries })
    (ok true)
  )
)

;; Note: These functions drop element at index n from a list
;; They work by slicing before and after the index, though proper concatenation is limited
(define-private (list-drop-nth-principal (lst (list 50 principal)) (n uint))
  (let ((len-lst (len lst)))
    (if (is-eq n u0)
      (match (slice? lst u1 len-lst) s s (list))
      (if (is-eq n (- len-lst u1))
        (match (slice? lst u0 n) s s (list))
        (match (slice? lst u0 n)
          before before
          (list)
        )
      )
    )
  )
)

(define-private (list-drop-nth-uint (lst (list 50 uint)) (n uint))
  (let ((len-lst (len lst)))
    (if (is-eq n u0)
      (match (slice? lst u1 len-lst) s s (list))
      (if (is-eq n (- len-lst u1))
        (match (slice? lst u0 n) s s (list))
        (match (slice? lst u0 n)
          before before
          (list)
        )
      )
    )
  )
)

(define-private (distribute-to-beneficiary-at-index (weight uint) (context { project-id: uint, index: uint, beneficiaries: (list 50 principal), total-amount: uint, total-weight: uint }))
  (let ((project-id (get project-id context))
        (index (get index context))
        (beneficiaries (get beneficiaries context))
        (total-amount (get total-amount context))
        (total-weight (get total-weight context))
        (beneficiary (unwrap-panic (element-at beneficiaries index)))
        (beneficiary-amount (/ (* total-amount weight) total-weight))
        (current-balance (default-to u0 (get balance (map-get? project-credits { project-id: project-id, owner: beneficiary })))))
    (map-set project-credits
      { project-id: project-id, owner: beneficiary }
      { balance: (+ current-balance beneficiary-amount) })
    { project-id: project-id, index: (+ index u1), beneficiaries: beneficiaries, total-amount: total-amount, total-weight: total-weight }
  )
)

(define-public (batch-transfer-to-beneficiaries (project-id uint) (total-amount uint))
  (let ((project (unwrap! (map-get? projects { project-id: project-id }) ERR-PROJECT-NOT-FOUND))
        (registry (unwrap! (map-get? beneficiary-registry { project-id: project-id }) ERR-BENEFICIARY-NOT-FOUND))
        (sender-balance (default-to u0 (get balance (map-get? project-credits { project-id: project-id, owner: tx-sender }))))
        (beneficiaries (get beneficiaries registry))
        (weights (get weights registry))
        (total-weight (get total-weight registry)))
    (asserts! (>= sender-balance total-amount) ERR-INSUFFICIENT-BALANCE)
    (asserts! (> total-amount u0) ERR-INVALID-AMOUNT)
    (map-set project-credits
      { project-id: project-id, owner: tx-sender }
      { balance: (- sender-balance total-amount) })
    (fold distribute-to-beneficiary-at-index 
      weights
      { project-id: project-id, index: u0, beneficiaries: beneficiaries, total-amount: total-amount, total-weight: total-weight })
    (ok total-amount)
  )
)


(define-public (unregister-beneficiary (project-id uint) (beneficiary principal))
  (let ((project (unwrap! (map-get? projects { project-id: project-id }) ERR-PROJECT-NOT-FOUND))
        (registry (unwrap! (map-get? beneficiary-registry { project-id: project-id }) ERR-BENEFICIARY-NOT-FOUND))
        (beneficiaries (get beneficiaries registry))
        (weights (get weights registry))
        (beneficiary-index (index-of beneficiaries beneficiary)))
    (asserts! (is-eq tx-sender (get owner project)) ERR-NOT-AUTHORIZED)
    (asserts! (is-some beneficiary-index) ERR-BENEFICIARY-NOT-FOUND)
    (let ((index (unwrap-panic beneficiary-index))
          (new-beneficiaries (list-drop-nth-principal beneficiaries index))
          (new-weights (list-drop-nth-uint weights index))
          (new-total-weight (fold + new-weights u0)))
      (map-set beneficiary-registry
        { project-id: project-id }
        { beneficiaries: new-beneficiaries, weights: new-weights, total-weight: new-total-weight })
      (map-delete beneficiary-info { project-id: project-id, beneficiary: beneficiary })
      (ok true)
    )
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

(define-public (create-auction (project-id uint) (quantity uint) (duration-blocks uint) (min-bid uint))
  (let ((auction-id (var-get next-auction-id))
        (seller-balance (default-to u0 (get balance (map-get? project-credits { project-id: project-id, owner: tx-sender }))))
        (end-block (+ stacks-block-height duration-blocks)))
    (asserts! (> quantity u0) ERR-INVALID-AMOUNT)
    (asserts! (>= seller-balance quantity) ERR-INSUFFICIENT-BALANCE)
    (asserts! (>= duration-blocks u144) ERR-INVALID-AUCTION-DURATION)
    (asserts! (<= duration-blocks u4320) ERR-INVALID-AUCTION-DURATION)
    (asserts! (> min-bid u0) ERR-INVALID-AMOUNT)
    (map-set project-credits { project-id: project-id, owner: tx-sender } { balance: (- seller-balance quantity) })
    (map-set auctions
      { auction-id: auction-id }
      {
        seller: tx-sender,
        project-id: project-id,
        quantity: quantity,
        start-block: stacks-block-height,
        end-block: end-block,
        min-bid: min-bid,
        status: "active"
      }
    )
    (var-set next-auction-id (+ auction-id u1))
    (ok auction-id)
  )
)

(define-public (place-bid (auction-id uint) (bid-amount uint))
  (let ((auction (unwrap! (map-get? auctions { auction-id: auction-id }) ERR-AUCTION-NOT-FOUND))
        (current-highest (map-get? highest-bids { auction-id: auction-id })))
    (asserts! (is-eq (get status auction) "active") ERR-AUCTION-EXPIRED)
    (asserts! (< stacks-block-height (get end-block auction)) ERR-AUCTION-EXPIRED)
    (asserts! (> bid-amount u0) ERR-INVALID-AMOUNT)
    (asserts! (>= bid-amount (get min-bid auction)) ERR-BID-TOO-LOW)
    (match current-highest
      highest-bid (asserts! (> bid-amount (get amount highest-bid)) ERR-BID-TOO-LOW)
      true
    )
    (map-set highest-bids { auction-id: auction-id } { bidder: tx-sender, amount: bid-amount })
    (ok true)
  )
)

(define-public (finalize-auction (auction-id uint))
  (let ((auction (unwrap! (map-get? auctions { auction-id: auction-id }) ERR-AUCTION-NOT-FOUND))
        (highest-bid (unwrap! (map-get? highest-bids { auction-id: auction-id }) ERR-AUCTION-NOT-FOUND))
        (winner (get bidder highest-bid))
        (winning-amount (get amount highest-bid))
        (seller (get seller auction))
        (project-id (get project-id auction))
        (quantity (get quantity auction))
        (winner-balance (default-to u0 (get balance (map-get? project-credits { project-id: project-id, owner: winner }))))
    )
    (asserts! (is-eq (get status auction) "active") ERR-AUCTION-EXPIRED)
    (asserts! (>= stacks-block-height (get end-block auction)) ERR-AUCTION-ACTIVE)
    (asserts! (is-eq tx-sender winner) ERR-NOT-AUTHORIZED)
    (try! (stx-transfer? winning-amount tx-sender seller))
    (map-set project-credits { project-id: project-id, owner: winner } { balance: (+ winner-balance quantity) })
    (map-set auctions { auction-id: auction-id } (merge auction { status: "finalized" }))
    (ok { winner: winner, amount: winning-amount })
  )
)

(define-public (cancel-auction (auction-id uint))
  (let ((auction (unwrap! (map-get? auctions { auction-id: auction-id }) ERR-AUCTION-NOT-FOUND))
        (highest-bid (map-get? highest-bids { auction-id: auction-id }))
        (seller (get seller auction))
        (project-id (get project-id auction))
        (quantity (get quantity auction))
        (seller-balance (default-to u0 (get balance (map-get? project-credits { project-id: project-id, owner: seller }))))
    )
    (asserts! (is-eq tx-sender seller) ERR-NOT-AUCTION-SELLER)
    (asserts! (is-eq (get status auction) "active") ERR-AUCTION-EXPIRED)
    (asserts! (is-none highest-bid) ERR-AUCTION-ACTIVE)
    (map-set project-credits { project-id: project-id, owner: seller } { balance: (+ seller-balance quantity) })
    (map-set auctions { auction-id: auction-id } (merge auction { status: "cancelled" }))
    (ok true)
  )
)

(define-public (reclaim-auction (auction-id uint))
  (let ((auction (unwrap! (map-get? auctions { auction-id: auction-id }) ERR-AUCTION-NOT-FOUND))
        (seller (get seller auction))
        (project-id (get project-id auction))
        (quantity (get quantity auction))
        (seller-balance (default-to u0 (get balance (map-get? project-credits { project-id: project-id, owner: seller }))))
    )
    (asserts! (is-eq tx-sender seller) ERR-NOT-AUCTION-SELLER)
    (asserts! (is-eq (get status auction) "active") ERR-AUCTION-EXPIRED)
    (asserts! (>= stacks-block-height (get end-block auction)) ERR-AUCTION-ACTIVE)
    (map-set project-credits { project-id: project-id, owner: seller } { balance: (+ seller-balance quantity) })
    (map-set auctions { auction-id: auction-id } (merge auction { status: "cancelled" }))
    (ok true)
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

(define-public (lock-credits-for-governance (amount uint) (duration-blocks uint))
  (let ((current-balance (ft-get-balance carbon-credit tx-sender))
        (existing-lock (map-get? governance-voting-power { user: tx-sender }))
        (release-block (+ stacks-block-height duration-blocks)))
    (asserts! (> amount u0) ERR-INVALID-AMOUNT)
    (asserts! (>= current-balance amount) ERR-INSUFFICIENT-BALANCE)
    (asserts! (> duration-blocks u0) ERR-INVALID-AMOUNT)
    (try! (ft-transfer? carbon-credit amount tx-sender (as-contract tx-sender)))
    (map-set governance-voting-power
      { user: tx-sender }
      { locked-amount: amount, release-block: release-block }
    )
    (ok { amount: amount, release-block: release-block })
  )
)

(define-public (unlock-credits-from-governance)
  (let ((lock-info (unwrap! (map-get? governance-voting-power { user: tx-sender }) ERR-GOVERNANCE-NOT-FOUND))
        (locked-amount (get locked-amount lock-info))
        (release-block (get release-block lock-info)))
    (asserts! (>= stacks-block-height release-block) ERR-INVALID-AMOUNT)
    (try! (as-contract (ft-transfer? carbon-credit locked-amount tx-sender tx-sender)))
    (map-delete governance-voting-power { user: tx-sender })
    (ok locked-amount)
  )
)

(define-public (create-governance-proposal (title (string-utf8 256)) (description (string-utf8 512)))
  (let ((proposal-id (var-get next-proposal-id))
        (user-voting-power (default-to u0 (get locked-amount (map-get? governance-voting-power { user: tx-sender })))))
    (asserts! (> user-voting-power u0) ERR-GOVERNANCE-INSUFFICIENT-POWER)
    (map-set governance-proposals
      { proposal-id: proposal-id }
      {
        proposer: tx-sender,
        title: title,
        description: description,
        status: "active",
        votes-for: u0,
        votes-against: u0,
        start-block: stacks-block-height,
        end-block: (+ stacks-block-height GOVERNANCE-VOTING-DURATION),
        total-participants: u0
      }
    )
    (var-set next-proposal-id (+ proposal-id u1))
    (ok proposal-id)
  )
)

(define-public (vote-on-proposal (proposal-id uint) (vote-type (string-ascii 10)))
  (let ((proposal (unwrap! (map-get? governance-proposals { proposal-id: proposal-id }) ERR-GOVERNANCE-NOT-FOUND))
        (user-voting-power (unwrap! (map-get? governance-voting-power { user: tx-sender }) ERR-GOVERNANCE-INSUFFICIENT-POWER))
        (existing-vote (map-get? governance-votes { proposal-id: proposal-id, voter: tx-sender }))
        (locked-amount (get locked-amount user-voting-power))
        (new-votes-for (if (is-eq vote-type "for") (+ (get votes-for proposal) locked-amount) (get votes-for proposal)))
        (new-votes-against (if (is-eq vote-type "against") (+ (get votes-against proposal) locked-amount) (get votes-against proposal))))
    (asserts! (is-eq (get status proposal) "active") ERR-GOVERNANCE-VOTING-EXPIRED)
    (asserts! (< stacks-block-height (get end-block proposal)) ERR-GOVERNANCE-VOTING-EXPIRED)
    (asserts! (is-none existing-vote) ERR-GOVERNANCE-ALREADY-VOTED)
    (asserts! (or (is-eq vote-type "for") (is-eq vote-type "against")) ERR-INVALID-AMOUNT)
    (map-set governance-votes
      { proposal-id: proposal-id, voter: tx-sender }
      { vote-type: vote-type, voting-power: locked-amount }
    )
    (map-set governance-proposals
      { proposal-id: proposal-id }
      (merge proposal {
        votes-for: new-votes-for,
        votes-against: new-votes-against,
        total-participants: (+ (get total-participants proposal) u1)
      })
    )
    (ok { proposal-id: proposal-id, vote-type: vote-type, power: locked-amount })
  )
)

(define-public (finalize-governance-proposal (proposal-id uint))
  (let ((proposal (unwrap! (map-get? governance-proposals { proposal-id: proposal-id }) ERR-GOVERNANCE-NOT-FOUND))
        (votes-for (get votes-for proposal))
        (votes-against (get votes-against proposal))
        (total-votes (+ votes-for votes-against))
        (approval-rate (if (> total-votes u0) (/ (* votes-for u100) total-votes) u0)))
    (asserts! (is-eq (get status proposal) "active") ERR-INVALID-AMOUNT)
    (asserts! (>= stacks-block-height (get end-block proposal)) ERR-GOVERNANCE-VOTING-EXPIRED)
    (asserts! (> total-votes u0) ERR-GOVERNANCE-QUORUM-NOT-MET)
    (let ((final-status (if (>= approval-rate GOVERNANCE-APPROVAL-THRESHOLD) "approved" "rejected")))
      (map-set governance-proposals
        { proposal-id: proposal-id }
        (merge proposal { status: final-status })
      )
      (ok { proposal-id: proposal-id, status: final-status, approval-rate: approval-rate })
    )
  )
)

(define-read-only (get-beneficiary-distribution (project-id uint))
  (map-get? beneficiary-registry { project-id: project-id })
)

(define-read-only (get-beneficiary-weight (project-id uint) (beneficiary principal))
  (let ((registry (map-get? beneficiary-registry { project-id: project-id })))
    (match registry
      reg
      (let ((beneficiaries (get beneficiaries reg))
            (weights (get weights reg))
            (beneficiary-index (index-of beneficiaries beneficiary)))
        (match beneficiary-index
          idx (element-at weights idx)
          none
        )
      )
      none
    )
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

(define-read-only (get-auction-details (auction-id uint))
  (map-get? auctions { auction-id: auction-id })
)

(define-read-only (get-highest-bid (auction-id uint))
  (map-get? highest-bids { auction-id: auction-id })
)

(define-read-only (is-auction-active (auction-id uint))
  (match (map-get? auctions { auction-id: auction-id })
    auction (and (is-eq (get status auction) "active") (< stacks-block-height (get end-block auction)))
    false
  )
)

(define-public (add-impact-verifier (verifier principal) (specialization (string-utf8 128)))
  (begin
    (asserts! (is-eq tx-sender CONTRACT-OWNER) ERR-IMPACT-OWNER-ONLY)
    (ok (map-set authorized-impact-verifiers
      { verifier: verifier }
      { active: true, specialization: specialization }))
  )
)

(define-public (measure-reforestation-impact (project-id uint) (trees-planted uint) (project-area uint))
  (let ((co2-reduced (* trees-planted CO2-PER-TREE))
        (blocks-elapsed (- stacks-block-height (default-to stacks-block-height (get measurement-timestamp (map-get? impact-measurements { project-id: project-id })))))
        (time-multiplier (/ blocks-elapsed BLOCKS-PER-YEAR)))
    (asserts! (> trees-planted u0) ERR-INVALID-IMPACT-PARAMETERS)
    (asserts! (> project-area u0) ERR-INVALID-IMPACT-PARAMETERS)
    (map-set impact-measurements
      { project-id: project-id }
      {
        project-type: u"Reforestation",
        baseline-co2: u0,
        actual-co2-reduced: (* co2-reduced time-multiplier),
        measurement-timestamp: stacks-block-height,
        verification-status: false,
        parameters: {
          trees-planted: trees-planted,
          energy-capacity: u0,
          efficiency-improvement: u0,
          project-area: project-area
        },
        verifier: none
      }
    )
    (map-set impact-history
      { project-id: project-id, timestamp: stacks-block-height }
      {
        co2-reduced: (* co2-reduced time-multiplier),
        measurement-method: u"Automated-Reforestation",
        verified: false
      }
    )
    (ok (* co2-reduced time-multiplier))
  )
)

(define-public (measure-solar-impact (project-id uint) (capacity-mwh uint))
  (let ((annual-co2-reduced (* capacity-mwh CO2-PER-MWH-SOLAR))
        (blocks-elapsed (- stacks-block-height (default-to stacks-block-height (get measurement-timestamp (map-get? impact-measurements { project-id: project-id })))))
        (time-multiplier (/ blocks-elapsed BLOCKS-PER-YEAR)))
    (asserts! (> capacity-mwh u0) ERR-INVALID-IMPACT-PARAMETERS)
    (map-set impact-measurements
      { project-id: project-id }
      {
        project-type: u"Solar Energy",
        baseline-co2: (* capacity-mwh CO2-PER-MWH-SOLAR),
        actual-co2-reduced: (* annual-co2-reduced time-multiplier),
        measurement-timestamp: stacks-block-height,
        verification-status: false,
        parameters: {
          trees-planted: u0,
          energy-capacity: capacity-mwh,
          efficiency-improvement: u0,
          project-area: u0
        },
        verifier: none
      }
    )
    (map-set impact-history
      { project-id: project-id, timestamp: stacks-block-height }
      {
        co2-reduced: (* annual-co2-reduced time-multiplier),
        measurement-method: u"Automated-Solar",
        verified: false
      }
    )
    (ok (* annual-co2-reduced time-multiplier))
  )
)

(define-public (measure-wind-impact (project-id uint) (capacity-mwh uint))
  (let ((annual-co2-reduced (* capacity-mwh CO2-PER-MWH-WIND))
        (blocks-elapsed (- stacks-block-height (default-to stacks-block-height (get measurement-timestamp (map-get? impact-measurements { project-id: project-id })))))
        (time-multiplier (/ blocks-elapsed BLOCKS-PER-YEAR)))
    (asserts! (> capacity-mwh u0) ERR-INVALID-IMPACT-PARAMETERS)
    (map-set impact-measurements
      { project-id: project-id }
      {
        project-type: u"Wind Energy",
        baseline-co2: (* capacity-mwh CO2-PER-MWH-WIND),
        actual-co2-reduced: (* annual-co2-reduced time-multiplier),
        measurement-timestamp: stacks-block-height,
        verification-status: false,
        parameters: {
          trees-planted: u0,
          energy-capacity: capacity-mwh,
          efficiency-improvement: u0,
          project-area: u0
        },
        verifier: none
      }
    )
    (map-set impact-history
      { project-id: project-id, timestamp: stacks-block-height }
      {
        co2-reduced: (* annual-co2-reduced time-multiplier),
        measurement-method: u"Automated-Wind",
        verified: false
      }
    )
    (ok (* annual-co2-reduced time-multiplier))
  )
)

(define-public (measure-efficiency-impact (project-id uint) (efficiency-improvement uint) (baseline-consumption uint))
  (let ((co2-reduced (/ (* baseline-consumption efficiency-improvement) u100)))
    (asserts! (> efficiency-improvement u0) ERR-INVALID-IMPACT-PARAMETERS)
    (asserts! (<= efficiency-improvement u100) ERR-INVALID-IMPACT-PARAMETERS)
    (asserts! (> baseline-consumption u0) ERR-INVALID-IMPACT-PARAMETERS)
    (map-set impact-measurements
      { project-id: project-id }
      {
        project-type: u"Energy Efficiency",
        baseline-co2: baseline-consumption,
        actual-co2-reduced: co2-reduced,
        measurement-timestamp: stacks-block-height,
        verification-status: false,
        parameters: {
          trees-planted: u0,
          energy-capacity: u0,
          efficiency-improvement: efficiency-improvement,
          project-area: u0
        },
        verifier: none
      }
    )
    (map-set impact-history
      { project-id: project-id, timestamp: stacks-block-height }
      {
        co2-reduced: co2-reduced,
        measurement-method: u"Automated-Efficiency",
        verified: false
      }
    )
    (ok co2-reduced)
  )
)

(define-public (verify-impact-measurement (project-id uint))
  (let ((measurement (unwrap! (map-get? impact-measurements { project-id: project-id }) ERR-IMPACT-PROJECT-NOT-FOUND))
        (verifier-info (unwrap! (map-get? authorized-impact-verifiers { verifier: tx-sender }) ERR-IMPACT-OWNER-ONLY)))
    (asserts! (get active verifier-info) ERR-IMPACT-OWNER-ONLY)
    (map-set impact-measurements
      { project-id: project-id }
      (merge measurement {
        verification-status: true,
        verifier: (some tx-sender)
      })
    )
    (map-set impact-history
      { project-id: project-id, timestamp: (get measurement-timestamp measurement) }
      (merge (default-to
        { co2-reduced: u0, measurement-method: u"", verified: false }
        (map-get? impact-history { project-id: project-id, timestamp: (get measurement-timestamp measurement) })
      ) { verified: true })
    )
    (ok true)
  )
)

(define-public (calculate-total-impact (project-id uint))
  (let ((current-measurement (map-get? impact-measurements { project-id: project-id })))
    (match current-measurement
      measurement
      (if (get verification-status measurement)
        (ok (get actual-co2-reduced measurement))
        ERR-IMPACT-NOT-VERIFIED
      )
      ERR-IMPACT-PROJECT-NOT-FOUND
    )
  )
)

(define-public (update-impact-calculation (project-id uint))
  (let ((measurement (unwrap! (map-get? impact-measurements { project-id: project-id }) ERR-IMPACT-PROJECT-NOT-FOUND))
        (project-type (get project-type measurement))
        (params (get parameters measurement))
        (blocks-elapsed (- stacks-block-height (get measurement-timestamp measurement)))
        (time-multiplier (/ blocks-elapsed BLOCKS-PER-YEAR)))
    (if (is-eq project-type u"Reforestation")
      (measure-reforestation-impact project-id (get trees-planted params) (get project-area params))
      (if (is-eq project-type u"Solar Energy")
        (measure-solar-impact project-id (get energy-capacity params))
        (if (is-eq project-type u"Wind Energy")
          (measure-wind-impact project-id (get energy-capacity params))
          (if (is-eq project-type u"Energy Efficiency")
            (measure-efficiency-impact project-id (get efficiency-improvement params) (get baseline-co2 measurement))
            ERR-INVALID-PROJECT-TYPE
          )
        )
      )
    )
  )
)

(define-read-only (get-impact-measurement (project-id uint))
  (map-get? impact-measurements { project-id: project-id })
)

(define-read-only (get-impact-history (project-id uint) (timestamp uint))
  (map-get? impact-history { project-id: project-id, timestamp: timestamp })
)

(define-read-only (get-verified-co2-reduction (project-id uint))
  (match (map-get? impact-measurements { project-id: project-id })
    measurement
    (if (get verification-status measurement)
      (some (get actual-co2-reduced measurement))
      none
    )
    none
  )
)

(define-read-only (get-impact-efficiency-ratio (project-id uint))
  (match (map-get? impact-measurements { project-id: project-id })
    measurement
    (let ((actual (get actual-co2-reduced measurement))
          (baseline (get baseline-co2 measurement)))
      (if (> baseline u0)
        (some (/ (* actual u100) baseline))
        none
      )
    )
    none
  )
)

(define-read-only (get-impact-verifier-info (verifier principal))
  (map-get? authorized-impact-verifiers { verifier: verifier })
)

(define-read-only (is-impact-verified (project-id uint))
  (match (map-get? impact-measurements { project-id: project-id })
    measurement (get verification-status measurement)
    false
  )
)

(define-read-only (calculate-credit-multiplier (project-id uint))
  (match (map-get? impact-measurements { project-id: project-id })
    measurement
    (if (get verification-status measurement)
      (let ((efficiency (default-to u100 (get-impact-efficiency-ratio project-id))))
        (if (>= efficiency u150)
          u120
          (if (>= efficiency u120)
            u110
            u100
          )
        )
      )
      u100
    )
    u100
  )
)

(define-read-only (get-governance-proposal (proposal-id uint))
  (map-get? governance-proposals { proposal-id: proposal-id })
)

(define-read-only (get-user-voting-power (user principal))
  (map-get? governance-voting-power { user: user })
)

(define-read-only (get-user-vote (proposal-id uint) (user principal))
  (map-get? governance-votes { proposal-id: proposal-id, voter: user })
)

(define-read-only (is-proposal-active (proposal-id uint))
  (match (map-get? governance-proposals { proposal-id: proposal-id })
    proposal
    (and
      (is-eq (get status proposal) "active")
      (< stacks-block-height (get end-block proposal))
    )
    false
  )
)

(define-read-only (get-proposal-approval-percentage (proposal-id uint))
  (match (map-get? governance-proposals { proposal-id: proposal-id })
    proposal
    (let ((votes-for (get votes-for proposal))
          (votes-against (get votes-against proposal))
          (total-votes (+ votes-for votes-against)))
      (if (> total-votes u0)
        (some (/ (* votes-for u100) total-votes))
        none
      )
    )
    none
  )
)

(define-read-only (get-all-proposals-count)
  (- (var-get next-proposal-id) u1)
)
