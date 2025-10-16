;; Title: Story Highlight Curation Anxiety Amplifier
;; Description: Generates existential dread about which life moments deserve permanent Instagram visibility
;; Written by: hauwaadamu92256-source
;; Deployed by: Social Media Perfectionism Analysis System

;; Constants
(define-constant CONTRACT_OWNER tx-sender)
(define-constant ERR_UNAUTHORIZED (err u1))
(define-constant ERR_INVALID_INPUT (err u2))
(define-constant ERR_NOT_FOUND (err u3))
(define-constant ERR_MOMENT_EXISTS (err u4))
(define-constant MAX_SIGNIFICANCE_SCORE u100)
(define-constant MAX_ANXIETY_LEVEL u100)
(define-constant HIGH_ANXIETY_THRESHOLD u70)
(define-constant PERMANENCE_WEIGHT_MULTIPLIER u2)

;; Data Variables
(define-data-var next-moment-id uint u1)
(define-data-var total-anxiety-generated uint u0)
(define-data-var curation-sessions uint u0)
(define-data-var system-active bool true)

;; Data Maps
(define-map life-moments
  { moment-id: uint }
  {
    creator: principal,
    moment-description: (string-ascii 200),
    significance-score: uint,
    anxiety-level: uint,
    permanence-impact: uint,
    curation-timestamp: uint,
    revision-cycles: uint,
    final-decision: (string-ascii 20),
    regret-probability: uint
  }
)

(define-map user-curation-profile
  { user: principal }
  {
    total-moments-curated: uint,
    average-anxiety-level: uint,
    decision-paralysis-count: uint,
    highlight-rejection-rate: uint,
    perfectionism-score: uint,
    last-curation-session: uint
  }
)

(define-map anxiety-triggers
  { trigger-id: uint }
  {
    trigger-type: (string-ascii 50),
    anxiety-multiplier: uint,
    prevalence: uint,
    description: (string-ascii 150),
    first-identified: uint
  }
)

(define-map curation-decisions
  { decision-id: uint }
  {
    user: principal,
    moment-id: uint,
    decision-time-minutes: uint,
    alternatives-considered: uint,
    final-choice: (string-ascii 20),
    confidence-level: uint,
    post-decision-anxiety: uint
  }
)

;; Private Functions
(define-private (calculate-permanence-impact (significance uint) (audience-size uint))
  (let (
    (base-impact (* significance PERMANENCE_WEIGHT_MULTIPLIER))
    (audience-factor (/ audience-size u10))
    (total-impact (+ base-impact audience-factor))
  )
    (if (> total-impact u100) u100 total-impact)
  )
)

(define-private (generate-anxiety-level (significance uint) (permanence-impact uint) (perfectionism-score uint))
  (let (
    (base-anxiety (/ (+ significance permanence-impact) u2))
    (perfectionism-modifier (/ perfectionism-score u5))
    (total-anxiety (+ base-anxiety perfectionism-modifier))
  )
    (if (> total-anxiety MAX_ANXIETY_LEVEL) MAX_ANXIETY_LEVEL total-anxiety)
  )
)

(define-private (calculate-regret-probability (anxiety uint) (confidence uint))
  (if (> confidence u0)
    (/ (* anxiety u100) confidence)
    u90
  )
)

(define-private (update-user-curation-stats (user principal) (anxiety uint) (decision-time uint))
  (let (
    (current-profile (default-to
      {
        total-moments-curated: u0,
        average-anxiety-level: u0,
        decision-paralysis-count: u0,
        highlight-rejection-rate: u0,
        perfectionism-score: u50,
        last-curation-session: u0
      }
      (map-get? user-curation-profile { user: user })
    ))
    (new-total (+ (get total-moments-curated current-profile) u1))
    (new-avg-anxiety (/ (+ (* (get average-anxiety-level current-profile) (get total-moments-curated current-profile)) anxiety) new-total))
    (paralysis-increment (if (> decision-time u60) u1 u0))
    (new-perfectionism (if (> anxiety HIGH_ANXIETY_THRESHOLD) 
      (+ (get perfectionism-score current-profile) u2)
      (get perfectionism-score current-profile)))
  )
    (map-set user-curation-profile
      { user: user }
      {
        total-moments-curated: new-total,
        average-anxiety-level: new-avg-anxiety,
        decision-paralysis-count: (+ (get decision-paralysis-count current-profile) paralysis-increment),
        highlight-rejection-rate: (get highlight-rejection-rate current-profile),
        perfectionism-score: (if (> new-perfectionism u100) u100 new-perfectionism),
        last-curation-session: stacks-block-height
      }
    )
  )
)

;; Public Functions

;; Assess moment significance for highlight curation
(define-public (assess-moment-significance
  (moment-description (string-ascii 200))
  (emotional-impact uint)
  (uniqueness-factor uint)
  (memory-longevity uint)
  (audience-relevance uint)
  )
  (let (
    (base-significance (/ (+ emotional-impact uniqueness-factor memory-longevity audience-relevance) u4))
    (adjusted-significance (if (> base-significance MAX_SIGNIFICANCE_SCORE) MAX_SIGNIFICANCE_SCORE base-significance))
  )
    (asserts! (var-get system-active) ERR_UNAUTHORIZED)
    (asserts! (and (> emotional-impact u0) (<= emotional-impact u100)) ERR_INVALID_INPUT)
    (asserts! (and (> uniqueness-factor u0) (<= uniqueness-factor u100)) ERR_INVALID_INPUT)
    (asserts! (and (> memory-longevity u0) (<= memory-longevity u100)) ERR_INVALID_INPUT)
    (asserts! (and (> audience-relevance u0) (<= audience-relevance u100)) ERR_INVALID_INPUT)
    
    (ok {
      significance-score: adjusted-significance,
      curation-recommendation: (if (> adjusted-significance u70) 
        "Highly suitable for highlights" 
        (if (> adjusted-significance u40) 
          "Consider for highlights" 
          "Low highlight priority")),
      expected-anxiety-level: (/ adjusted-significance u2)
    })
  )
)

;; Generate anxiety metrics for curation decisions
(define-public (generate-anxiety-metrics
  (moment-description (string-ascii 200))
  (significance-score uint)
  (audience-size uint)
  (perfectionism-level uint)
  )
  (let (
    (moment-id (var-get next-moment-id))
    (permanence-impact (calculate-permanence-impact significance-score audience-size))
    (anxiety-level (generate-anxiety-level significance-score permanence-impact perfectionism-level))
  )
    (asserts! (var-get system-active) ERR_UNAUTHORIZED)
    (asserts! (and (> significance-score u0) (<= significance-score MAX_SIGNIFICANCE_SCORE)) ERR_INVALID_INPUT)
    (asserts! (and (>= audience-size u0) (<= audience-size u10000)) ERR_INVALID_INPUT)
    (asserts! (and (> perfectionism-level u0) (<= perfectionism-level u100)) ERR_INVALID_INPUT)
    
    ;; Store moment data
    (map-set life-moments
      { moment-id: moment-id }
      {
        creator: tx-sender,
        moment-description: moment-description,
        significance-score: significance-score,
        anxiety-level: anxiety-level,
        permanence-impact: permanence-impact,
        curation-timestamp: stacks-block-height,
        revision-cycles: u0,
        final-decision: "pending",
        regret-probability: (calculate-regret-probability anxiety-level u50)
      }
    )
    
    ;; Update user stats
    (update-user-curation-stats tx-sender anxiety-level u0)
    
    ;; Update global anxiety counter
    (var-set total-anxiety-generated (+ (var-get total-anxiety-generated) anxiety-level))
    (var-set next-moment-id (+ moment-id u1))
    
    (ok {
      moment-id: moment-id,
      anxiety-level: anxiety-level,
      permanence-impact: permanence-impact,
      existential-dread-factor: (if (> anxiety-level HIGH_ANXIETY_THRESHOLD) "severe" "moderate"),
      curation-paralysis-risk: (if (> anxiety-level u80) "high" "manageable")
    })
  )
)

;; Analyze permanence impact of highlight decisions
(define-public (analyze-permanence-impact
  (moment-id uint)
  (visibility-duration-years uint)
  (audience-growth-projection uint)
  (content-aging-factor uint)
  )
  (let (
    (moment-data (unwrap! (map-get? life-moments { moment-id: moment-id }) ERR_NOT_FOUND))
    (permanence-multiplier (* visibility-duration-years audience-growth-projection))
    (aging-adjusted-impact (- u100 content-aging-factor))
    (total-permanence-impact (/ (* permanence-multiplier aging-adjusted-impact) u100))
  )
    (asserts! (var-get system-active) ERR_UNAUTHORIZED)
    (asserts! (is-eq tx-sender (get creator moment-data)) ERR_UNAUTHORIZED)
    (asserts! (and (> visibility-duration-years u0) (<= visibility-duration-years u50)) ERR_INVALID_INPUT)
    (asserts! (and (>= audience-growth-projection u0) (<= audience-growth-projection u1000)) ERR_INVALID_INPUT)
    
    ;; Update moment with permanence analysis
    (map-set life-moments
      { moment-id: moment-id }
      (merge moment-data {
        permanence-impact: (if (> total-permanence-impact u100) u100 total-permanence-impact),
        regret-probability: (calculate-regret-probability 
          (get anxiety-level moment-data) 
          (- u100 total-permanence-impact))
      })
    )
    
    (ok {
      permanence-score: total-permanence-impact,
      long-term-anxiety-projection: (/ (* (get anxiety-level moment-data) permanence-multiplier) u100),
      regret-likelihood: (calculate-regret-probability (get anxiety-level moment-data) (- u100 total-permanence-impact)),
      recommendation: (if (> total-permanence-impact u80) 
        "Extreme caution advised" 
        (if (> total-permanence-impact u50) 
          "Consider alternatives" 
          "Acceptable permanence risk"))
    })
  )
)

;; Track revision cycles and decision paralysis
(define-public (track-revision-cycles
  (moment-id uint)
  (decision-time-minutes uint)
  (alternatives-considered uint)
  (final-decision (string-ascii 20))
  (confidence-level uint)
  )
  (let (
    (moment-data (unwrap! (map-get? life-moments { moment-id: moment-id }) ERR_NOT_FOUND))
    (decision-id (+ (* moment-id u1000) (get revision-cycles moment-data)))
    (is-paralyzed (> decision-time-minutes u120))
    (post-decision-anxiety (if (< confidence-level u30) u80 u20))
  )
    (asserts! (var-get system-active) ERR_UNAUTHORIZED)
    (asserts! (is-eq tx-sender (get creator moment-data)) ERR_UNAUTHORIZED)
    (asserts! (and (> decision-time-minutes u0) (<= decision-time-minutes u1440)) ERR_INVALID_INPUT)
    (asserts! (and (> confidence-level u0) (<= confidence-level u100)) ERR_INVALID_INPUT)
    
    ;; Record curation decision
    (map-set curation-decisions
      { decision-id: decision-id }
      {
        user: tx-sender,
        moment-id: moment-id,
        decision-time-minutes: decision-time-minutes,
        alternatives-considered: alternatives-considered,
        final-choice: final-decision,
        confidence-level: confidence-level,
        post-decision-anxiety: post-decision-anxiety
      }
    )
    
    ;; Update moment with revision cycle
    (map-set life-moments
      { moment-id: moment-id }
      (merge moment-data {
        revision-cycles: (+ (get revision-cycles moment-data) u1),
        final-decision: final-decision
      })
    )
    
    ;; Update user curation stats
    (update-user-curation-stats tx-sender post-decision-anxiety decision-time-minutes)
    
    (ok {
      decision-id: decision-id,
      paralysis-detected: is-paralyzed,
      revision-count: (+ (get revision-cycles moment-data) u1),
      anxiety-aftermath: post-decision-anxiety,
      perfectionism-indicator: (if (and (> alternatives-considered u10) (> decision-time-minutes u60)) 
        "high" "normal")
    })
  )
)

;; Admin function to toggle system
(define-public (toggle-system (active bool))
  (begin
    (asserts! (is-eq tx-sender CONTRACT_OWNER) ERR_UNAUTHORIZED)
    (var-set system-active active)
    (ok active)
  )
)

;; Read-only functions

;; Get life moment data
(define-read-only (get-moment-data (moment-id uint))
  (map-get? life-moments { moment-id: moment-id })
)

;; Get user curation profile
(define-read-only (get-user-curation-profile (user principal))
  (map-get? user-curation-profile { user: user })
)

;; Get curation decision details
(define-read-only (get-decision-details (decision-id uint))
  (map-get? curation-decisions { decision-id: decision-id })
)

;; Get system-wide anxiety statistics
(define-read-only (get-anxiety-statistics)
  {
    total-anxiety-generated: (var-get total-anxiety-generated),
    total-moments-analyzed: (- (var-get next-moment-id) u1),
    curation-sessions: (var-get curation-sessions),
    average-anxiety-per-moment: (if (> (var-get next-moment-id) u1)
      (/ (var-get total-anxiety-generated) (- (var-get next-moment-id) u1))
      u0),
    system-active: (var-get system-active)
  }
)

;; Check if user has severe curation anxiety
(define-read-only (has-curation-anxiety-disorder (user principal))
  (match (map-get? user-curation-profile { user: user })
    profile (
      let (
        (anxiety-level (get average-anxiety-level profile))
        (paralysis-rate (if (> (get total-moments-curated profile) u0)
          (/ (* (get decision-paralysis-count profile) u100) (get total-moments-curated profile))
          u0))
        (perfectionism (get perfectionism-score profile))
      )
        {
          has-disorder: (or (> anxiety-level u75) (and (> paralysis-rate u40) (> perfectionism u80))),
          anxiety-severity: (if (> anxiety-level u85) "severe" (if (> anxiety-level u65) "moderate" "mild")),
          paralysis-frequency: paralysis-rate,
          perfectionism-level: perfectionism,
          treatment-recommendation: (if (> anxiety-level u75)
            "Consider reducing social media perfectionism"
            "Curation habits appear manageable")
        }
    )
    { has-disorder: false, anxiety-severity: "unknown", paralysis-frequency: u0, perfectionism-level: u0, treatment-recommendation: "No data available" }
  )
)

