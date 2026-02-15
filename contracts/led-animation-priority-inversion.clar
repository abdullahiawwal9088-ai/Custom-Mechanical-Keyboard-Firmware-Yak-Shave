;; title: led-animation-priority-inversion
;; version: 1.0.0
;; summary: Measures RGB underglow development time vs. actual productivity feature implementation
;; description: This contract tracks time spent on aesthetic features (LED animations) versus 
;;              functional features, helping developers maintain balanced priorities.

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u200))
(define-constant err-invalid-feature (err u201))
(define-constant err-feature-not-found (err u202))
(define-constant err-invalid-time (err u203))
(define-constant err-invalid-priority (err u204))
(define-constant err-invalid-category (err u205))

;; Feature categories
(define-constant category-aesthetic u1)
(define-constant category-functional u2)

;; Priority levels
(define-constant priority-low u1)
(define-constant priority-medium u2)
(define-constant priority-high u3)
(define-constant priority-critical u4)

;; Warning threshold: aesthetic work exceeds functional by 150%
(define-constant warning-ratio u150)

;; Data Variables
(define-data-var total-features uint u0)
(define-data-var total-aesthetic-time uint u0)
(define-data-var total-functional-time uint u0)
(define-data-var warnings-issued uint u0)

;; Data Maps

;; Feature tracking
(define-map features
  { feature-id: uint }
  {
    developer: principal,
    feature-name: (string-ascii 100),
    category: uint,
    priority: uint,
    time-spent-hours: uint,
    is-completed: bool,
    created-at: uint,
    completed-at: (optional uint)
  }
)

;; Developer statistics
(define-map developer-stats
  { developer: principal }
  {
    total-aesthetic-hours: uint,
    total-functional-hours: uint,
    aesthetic-features-count: uint,
    functional-features-count: uint,
    completed-features: uint,
    priority-inversion-count: uint,
    last-feature-id: uint
  }
)

;; Development milestones
(define-map milestones
  { milestone-id: uint }
  {
    developer: principal,
    milestone-name: (string-ascii 100),
    target-functional-hours: uint,
    actual-functional-hours: uint,
    achieved: bool,
    timestamp: uint
  }
)

;; Priority inversion tracking - high priority functional features delayed by aesthetic work
(define-map priority-inversions
  { inversion-id: uint }
  {
    developer: principal,
    aesthetic-feature-id: uint,
    delayed-functional-feature-id: uint,
    time-delta: uint,
    detected-at: uint
  }
)

;; Private Functions

;; Calculate aesthetic to functional time ratio (percentage)
(define-private (calculate-time-ratio (aesthetic-time uint) (functional-time uint))
  (if (is-eq functional-time u0)
    u999999 ;; Very high number if no functional work
    (/ (* aesthetic-time u100) functional-time)
  )
)

;; Check if developer has priority inversion issue
(define-private (has-priority-inversion (developer principal))
  (match (map-get? developer-stats { developer: developer })
    stats (>= (calculate-time-ratio 
      (get total-aesthetic-hours stats) 
      (get total-functional-hours stats)
    ) warning-ratio)
    false
  )
)

;; Update developer statistics
(define-private (update-dev-stats
  (developer principal)
  (category uint)
  (time-hours uint)
  (feature-id uint)
  (completed bool))
  (let
    (
      (current-stats (default-to
        {
          total-aesthetic-hours: u0,
          total-functional-hours: u0,
          aesthetic-features-count: u0,
          functional-features-count: u0,
          completed-features: u0,
          priority-inversion-count: u0,
          last-feature-id: u0
        }
        (map-get? developer-stats { developer: developer })
      ))
      (is-aesthetic (is-eq category category-aesthetic))
    )
    (map-set developer-stats
      { developer: developer }
      {
        total-aesthetic-hours: (if is-aesthetic
          (+ (get total-aesthetic-hours current-stats) time-hours)
          (get total-aesthetic-hours current-stats)
        ),
        total-functional-hours: (if (not is-aesthetic)
          (+ (get total-functional-hours current-stats) time-hours)
          (get total-functional-hours current-stats)
        ),
        aesthetic-features-count: (if is-aesthetic
          (+ (get aesthetic-features-count current-stats) u1)
          (get aesthetic-features-count current-stats)
        ),
        functional-features-count: (if (not is-aesthetic)
          (+ (get functional-features-count current-stats) u1)
          (get functional-features-count current-stats)
        ),
        completed-features: (if completed
          (+ (get completed-features current-stats) u1)
          (get completed-features current-stats)
        ),
        priority-inversion-count: (get priority-inversion-count current-stats),
        last-feature-id: feature-id
      }
    )
  )
)

;; Public Functions

;; Log a new feature being worked on
(define-public (log-feature
  (feature-name (string-ascii 100))
  (category uint)
  (priority uint)
  (time-spent-hours uint))
  (let
    (
      (feature-id (+ (var-get total-features) u1))
      (developer tx-sender)
    )
    ;; Validate inputs
    (asserts! (or (is-eq category category-aesthetic) 
                  (is-eq category category-functional)) err-invalid-category)
    (asserts! (and (>= priority priority-low) 
                   (<= priority priority-critical)) err-invalid-priority)
    (asserts! (> time-spent-hours u0) err-invalid-time)
    
    ;; Store feature
    (map-set features
      { feature-id: feature-id }
      {
        developer: developer,
        feature-name: feature-name,
        category: category,
        priority: priority,
        time-spent-hours: time-spent-hours,
        is-completed: false,
        created-at: stacks-block-height,
        completed-at: none
      }
    )
    
    ;; Update statistics
    (update-dev-stats developer category time-spent-hours feature-id false)
    
    ;; Update global counters
    (var-set total-features feature-id)
    (if (is-eq category category-aesthetic)
      (var-set total-aesthetic-time (+ (var-get total-aesthetic-time) time-spent-hours))
      (var-set total-functional-time (+ (var-get total-functional-time) time-spent-hours))
    )
    
    ;; Check for priority inversion
    (let
      ((has-inversion (has-priority-inversion developer)))
      (if has-inversion
        (var-set warnings-issued (+ (var-get warnings-issued) u1))
        true
      )
      (ok { feature-id: feature-id, warning-triggered: has-inversion })
    )
  )
)

;; Mark a feature as completed
(define-public (complete-feature (feature-id uint) (additional-hours uint))
  (match (map-get? features { feature-id: feature-id })
    feature
      (begin
        (asserts! (is-eq (get developer feature) tx-sender) err-owner-only)
        (asserts! (not (get is-completed feature)) err-invalid-feature)
        
        ;; Update feature
        (map-set features
          { feature-id: feature-id }
          (merge feature {
            is-completed: true,
            time-spent-hours: (+ (get time-spent-hours feature) additional-hours),
            completed-at: (some stacks-block-height)
          })
        )
        
        ;; Update stats for completion
        (update-dev-stats 
          tx-sender 
          (get category feature) 
          additional-hours 
          feature-id 
          true
        )
        
        (ok true)
      )
    err-feature-not-found
  )
)

;; Create a productivity milestone
(define-public (create-milestone
  (milestone-name (string-ascii 100))
  (target-functional-hours uint))
  (let
    (
      (stats (default-to 
        { total-aesthetic-hours: u0, total-functional-hours: u0, 
          aesthetic-features-count: u0, functional-features-count: u0, 
          completed-features: u0, priority-inversion-count: u0, last-feature-id: u0 }
        (map-get? developer-stats { developer: tx-sender })
      ))
      (milestone-id (+ u1 (get last-feature-id stats)))
    )
    (asserts! (> target-functional-hours u0) err-invalid-time)
    
    (map-set milestones
      { milestone-id: milestone-id }
      {
        developer: tx-sender,
        milestone-name: milestone-name,
        target-functional-hours: target-functional-hours,
        actual-functional-hours: u0,
        achieved: false,
        timestamp: stacks-block-height
      }
    )
    (ok milestone-id)
  )
)

;; Get recommendation based on current work balance
(define-public (get-recommendation)
  (match (map-get? developer-stats { developer: tx-sender })
    stats
      (let
        (
          (ratio (calculate-time-ratio 
            (get total-aesthetic-hours stats)
            (get total-functional-hours stats)
          ))
        )
        (ok {
          ratio: ratio,
          needs-rebalancing: (>= ratio warning-ratio),
          aesthetic-hours: (get total-aesthetic-hours stats),
          functional-hours: (get total-functional-hours stats)
        })
      )
    (ok { ratio: u0, needs-rebalancing: false, aesthetic-hours: u0, functional-hours: u0 })
  )
)

;; Read-only Functions

;; Get feature details
(define-read-only (get-feature (feature-id uint))
  (map-get? features { feature-id: feature-id })
)

;; Get developer statistics
(define-read-only (get-developer-stats (developer principal))
  (map-get? developer-stats { developer: developer })
)

;; Get milestone details
(define-read-only (get-milestone (milestone-id uint))
  (map-get? milestones { milestone-id: milestone-id })
)

;; Get global statistics
(define-read-only (get-global-stats)
  (ok {
    total-features: (var-get total-features),
    total-aesthetic-time: (var-get total-aesthetic-time),
    total-functional-time: (var-get total-functional-time),
    warnings-issued: (var-get warnings-issued),
    global-ratio: (calculate-time-ratio 
      (var-get total-aesthetic-time) 
      (var-get total-functional-time)
    )
  })
)

;; Calculate balance score (0-100, higher is better)
(define-read-only (get-balance-score (developer principal))
  (match (map-get? developer-stats { developer: developer })
    stats
      (let
        (
          (aesthetic (get total-aesthetic-hours stats))
          (functional (get total-functional-hours stats))
          (total (+ aesthetic functional))
        )
        (if (> total u0)
          ;; Score is 100 when perfectly balanced, decreases with imbalance
          (ok (if (> aesthetic functional)
            (/ (* functional u100) aesthetic)
            (/ (* aesthetic u100) functional)
          ))
          (ok u0)
        )
      )
    err-feature-not-found
  )
)

;; Check if developer is over-investing in aesthetics
(define-read-only (is-aesthetic-heavy (developer principal))
  (ok (has-priority-inversion developer))
)

