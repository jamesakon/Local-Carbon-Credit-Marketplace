;; title: CarbonImpactTracker
;; version: 1.0.0
;; summary: Automated Carbon Impact Tracking System
;; description: Real-time CO2e reduction calculation and impact verification for environmental projects

(define-constant CONTRACT-OWNER tx-sender)
(define-constant ERR-OWNER-ONLY (err u300))
(define-constant ERR-PROJECT-NOT-FOUND (err u301))
(define-constant ERR-INVALID-PROJECT-TYPE (err u302))
(define-constant ERR-INSUFFICIENT-DATA (err u303))
(define-constant ERR-IMPACT-NOT-VERIFIED (err u304))
(define-constant ERR-INVALID-PARAMETERS (err u305))
(define-constant ERR-MEASUREMENT-EXISTS (err u306))

(define-constant CO2-PER-TREE u22)
(define-constant CO2-PER-MWH-SOLAR u467)
(define-constant CO2-PER-MWH-WIND u533)
(define-constant EFFICIENCY-BASELINE u100)
(define-constant BLOCKS-PER-YEAR u52560)

(define-data-var next-measurement-id uint u1)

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

(define-map authorized-verifiers
  { verifier: principal }
  { active: bool, specialization: (string-utf8 128) }
)

(define-public (add-impact-verifier (verifier principal) (specialization (string-utf8 128)))
  (begin
    (asserts! (is-eq tx-sender CONTRACT-OWNER) ERR-OWNER-ONLY)
    (ok (map-set authorized-verifiers 
      { verifier: verifier }
      { active: true, specialization: specialization }))
  )
)

(define-public (measure-reforestation-impact (project-id uint) (trees-planted uint) (project-area uint))
  (let ((co2-reduced (* trees-planted CO2-PER-TREE))
        (blocks-elapsed (- stacks-block-height (default-to stacks-block-height (get measurement-timestamp (map-get? impact-measurements { project-id: project-id })))))
        (time-multiplier (/ blocks-elapsed BLOCKS-PER-YEAR)))
    (asserts! (> trees-planted u0) ERR-INVALID-PARAMETERS)
    (asserts! (> project-area u0) ERR-INVALID-PARAMETERS)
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
    (asserts! (> capacity-mwh u0) ERR-INVALID-PARAMETERS)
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
    (asserts! (> capacity-mwh u0) ERR-INVALID-PARAMETERS)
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
    (asserts! (> efficiency-improvement u0) ERR-INVALID-PARAMETERS)
    (asserts! (<= efficiency-improvement u100) ERR-INVALID-PARAMETERS)
    (asserts! (> baseline-consumption u0) ERR-INVALID-PARAMETERS)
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
  (let ((measurement (unwrap! (map-get? impact-measurements { project-id: project-id }) ERR-PROJECT-NOT-FOUND))
        (verifier-info (unwrap! (map-get? authorized-verifiers { verifier: tx-sender }) ERR-OWNER-ONLY)))
    (asserts! (get active verifier-info) ERR-OWNER-ONLY)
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
      ERR-PROJECT-NOT-FOUND
    )
  )
)

(define-public (update-impact-calculation (project-id uint))
  (let ((measurement (unwrap! (map-get? impact-measurements { project-id: project-id }) ERR-PROJECT-NOT-FOUND))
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

(define-read-only (get-verifier-info (verifier principal))
  (map-get? authorized-verifiers { verifier: verifier })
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

(define-private (is-authorized-verifier (verifier principal))
  (match (map-get? authorized-verifiers { verifier: verifier })
    info (get active info)
    false
  )
)
