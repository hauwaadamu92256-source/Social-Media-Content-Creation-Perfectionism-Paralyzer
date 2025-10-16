;; Title: Authentic Personal Brand Contradiction Detector
;; Description: Measures the gap between genuine self-expression and algorithmic engagement optimization
;; Written by: hauwaadamu92256-source
;; Deployed by: Social Media Perfectionism Analysis System

;; Constants
(define-constant CONTRACT_OWNER tx-sender)
(define-constant ERR_UNAUTHORIZED (err u1))
(define-constant ERR_INVALID_INPUT (err u2))
(define-constant ERR_NOT_FOUND (err u3))
(define-constant ERR_ALREADY_EXISTS (err u4))
(define-constant MAX_AUTHENTICITY_SCORE u100)
(define-constant MAX_ENGAGEMENT_SCORE u100)
(define-constant CONTRADICTION_THRESHOLD u30)

;; Data Variables
(define-data-var next-content-id uint u1)
(define-data-var total-contradictions uint u0)
(define-data-var system-active bool true)

;; Data Maps
(define-map content-authenticity
  { content-id: uint }
  {
    creator: principal,
    authenticity-score: uint,
    engagement-optimization-score: uint,
    contradiction-level: uint,
    timestamp: uint,
    content-hash: (string-ascii 64),
    revision-count: uint
  }
)

(define-map user-authenticity-profile
  { user: principal }
  {
    total-content: uint,
    average-authenticity: uint,
    average-optimization: uint,
    total-contradictions: uint,
    authenticity-trend: (string-ascii 20),
    last-updated: uint
  }
)

(define-map contradiction-patterns
  { pattern-id: uint }
  {
    pattern-type: (string-ascii 50),
    frequency: uint,
    severity: uint,
    description: (string-ascii 200),
    first-detected: uint
  }
)

;; Private Functions
(define-private (calculate-contradiction-level (authenticity uint) (optimization uint))
  (if (>= authenticity optimization)
    u0
    (- optimization authenticity)
  )
)

(define-private (determine-authenticity-trend (current-avg uint) (new-score uint))
  (if (> new-score current-avg)
    "improving"
    (if (< new-score current-avg)
      "declining"
      "stable"
    )
  )
)

(define-private (update-user-profile (user principal) (auth-score uint) (opt-score uint) (contradiction uint))
  (let (
    (current-profile (default-to
      {
        total-content: u0,
        average-authenticity: u0,
        average-optimization: u0,
        total-contradictions: u0,
        authenticity-trend: "stable",
        last-updated: u0
      }
      (map-get? user-authenticity-profile { user: user })
    ))
    (new-total (+ (get total-content current-profile) u1))
    (new-avg-auth (/ (+ (* (get average-authenticity current-profile) (get total-content current-profile)) auth-score) new-total))
    (new-avg-opt (/ (+ (* (get average-optimization current-profile) (get total-content current-profile)) opt-score) new-total))
    (new-contradictions (+ (get total-contradictions current-profile) (if (> contradiction CONTRADICTION_THRESHOLD) u1 u0)))
  )
    (map-set user-authenticity-profile
      { user: user }
      {
        total-content: new-total,
        average-authenticity: new-avg-auth,
        average-optimization: new-avg-opt,
        total-contradictions: new-contradictions,
        authenticity-trend: (determine-authenticity-trend (get average-authenticity current-profile) auth-score),
        last-updated: stacks-block-height
      }
    )
  )
)

;; Public Functions

;; Calculate authenticity score for content
(define-public (calculate-authenticity-score 
  (content-hash (string-ascii 64))
  (authenticity-indicators uint)
  (personal-values-alignment uint)
  (spontaneity-level uint)
  )
  (let (
    (base-score (/ (+ authenticity-indicators personal-values-alignment spontaneity-level) u3))
    (adjusted-score (if (> base-score MAX_AUTHENTICITY_SCORE) MAX_AUTHENTICITY_SCORE base-score))
  )
    (asserts! (var-get system-active) ERR_UNAUTHORIZED)
    (asserts! (and (> authenticity-indicators u0) (<= authenticity-indicators u100)) ERR_INVALID_INPUT)
    (asserts! (and (> personal-values-alignment u0) (<= personal-values-alignment u100)) ERR_INVALID_INPUT)
    (asserts! (and (> spontaneity-level u0) (<= spontaneity-level u100)) ERR_INVALID_INPUT)
    
    (ok adjusted-score)
  )
)

;; Detect contradictions between authenticity and optimization
(define-public (detect-contradictions 
  (content-hash (string-ascii 64))
  (authenticity-score uint)
  (optimization-score uint)
  (revision-count uint)
  )
  (let (
    (content-id (var-get next-content-id))
    (contradiction-level (calculate-contradiction-level authenticity-score optimization-score))
    (is-significant-contradiction (> contradiction-level CONTRADICTION_THRESHOLD))
  )
    (asserts! (var-get system-active) ERR_UNAUTHORIZED)
    (asserts! (and (> authenticity-score u0) (<= authenticity-score MAX_AUTHENTICITY_SCORE)) ERR_INVALID_INPUT)
    (asserts! (and (> optimization-score u0) (<= optimization-score MAX_ENGAGEMENT_SCORE)) ERR_INVALID_INPUT)
    
    ;; Store content analysis
    (map-set content-authenticity
      { content-id: content-id }
      {
        creator: tx-sender,
        authenticity-score: authenticity-score,
        engagement-optimization-score: optimization-score,
        contradiction-level: contradiction-level,
        timestamp: stacks-block-height,
        content-hash: content-hash,
        revision-count: revision-count
      }
    )
    
    ;; Update user profile
    (update-user-profile tx-sender authenticity-score optimization-score contradiction-level)
    
    ;; Update global contradiction count
    (if is-significant-contradiction
      (var-set total-contradictions (+ (var-get total-contradictions) u1))
      true
    )
    
    ;; Increment content ID
    (var-set next-content-id (+ content-id u1))
    
    (ok {
      content-id: content-id,
      contradiction-level: contradiction-level,
      is-significant: is-significant-contradiction,
      authenticity-gap: (if (> optimization-score authenticity-score) (- optimization-score authenticity-score) u0)
    })
  )
)

;; Track optimization attempts
(define-public (track-optimization-attempts 
  (content-id uint)
  (optimization-type (string-ascii 50))
  (intensity-level uint)
  (time-spent-optimizing uint)
  )
  (let (
    (content-data (unwrap! (map-get? content-authenticity { content-id: content-id }) ERR_NOT_FOUND))
    (updated-optimization-score (+ (get engagement-optimization-score content-data) intensity-level))
    (new-contradiction-level (calculate-contradiction-level 
      (get authenticity-score content-data) 
      updated-optimization-score))
  )
    (asserts! (var-get system-active) ERR_UNAUTHORIZED)
    (asserts! (is-eq tx-sender (get creator content-data)) ERR_UNAUTHORIZED)
    (asserts! (and (> intensity-level u0) (<= intensity-level u50)) ERR_INVALID_INPUT)
    
    ;; Update content with new optimization data
    (map-set content-authenticity
      { content-id: content-id }
      (merge content-data {
        engagement-optimization-score: (if (> updated-optimization-score MAX_ENGAGEMENT_SCORE) 
          MAX_ENGAGEMENT_SCORE 
          updated-optimization-score),
        contradiction-level: new-contradiction-level,
        revision-count: (+ (get revision-count content-data) u1)
      })
    )
    
    (ok {
      optimization-type: optimization-type,
      new-optimization-level: updated-optimization-score,
      contradiction-increase: (if (> new-contradiction-level (get contradiction-level content-data))
        (- new-contradiction-level (get contradiction-level content-data))
        u0),
      time-invested: time-spent-optimizing
    })
  )
)

;; Measure engagement gap between authentic and optimized content
(define-public (measure-engagement-gap (authentic-engagement uint) (optimized-engagement uint))
  (let (
    (engagement-gap (if (> optimized-engagement authentic-engagement)
      (- optimized-engagement authentic-engagement)
      u0))
    (gap-percentage (if (> authentic-engagement u0)
      (/ (* engagement-gap u100) authentic-engagement)
      u0))
  )
    (asserts! (var-get system-active) ERR_UNAUTHORIZED)
    (asserts! (and (>= authentic-engagement u0) (<= authentic-engagement u1000)) ERR_INVALID_INPUT)
    (asserts! (and (>= optimized-engagement u0) (<= optimized-engagement u1000)) ERR_INVALID_INPUT)
    
    (ok {
      absolute-gap: engagement-gap,
      percentage-gap: gap-percentage,
      optimization-effectiveness: (if (> gap-percentage u0) "effective" "ineffective"),
      authenticity-cost: (if (> gap-percentage u20) "high" (if (> gap-percentage u10) "moderate" "low"))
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

;; Get content authenticity data
(define-read-only (get-content-authenticity (content-id uint))
  (map-get? content-authenticity { content-id: content-id })
)

;; Get user authenticity profile
(define-read-only (get-user-profile (user principal))
  (map-get? user-authenticity-profile { user: user })
)

;; Get contradiction statistics
(define-read-only (get-contradiction-stats)
  {
    total-contradictions: (var-get total-contradictions),
    total-content-analyzed: (- (var-get next-content-id) u1),
    contradiction-rate: (if (> (var-get next-content-id) u1)
      (/ (* (var-get total-contradictions) u100) (- (var-get next-content-id) u1))
      u0),
    system-active: (var-get system-active)
  }
)

;; Check if user has significant authenticity issues
(define-read-only (has-authenticity-crisis (user principal))
  (match (map-get? user-authenticity-profile { user: user })
    profile (
      let (
        (contradiction-rate (if (> (get total-content profile) u0)
          (/ (* (get total-contradictions profile) u100) (get total-content profile))
          u0))
        (authenticity-score (get average-authenticity profile))
      )
        {
          has-crisis: (or (> contradiction-rate u50) (< authenticity-score u30)),
          contradiction-rate: contradiction-rate,
          authenticity-level: authenticity-score,
          recommendation: (if (> contradiction-rate u50)
            "Focus on authentic expression"
            (if (< authenticity-score u30)
              "Reduce optimization pressure"
              "Maintain current balance"))
        }
    )
    { has-crisis: false, contradiction-rate: u0, authenticity-level: u0, recommendation: "No data available" }
  )
)

