;; title: keymap-revision-infinity-detector
;; version: 1.0.0
;; summary: Alerts when you've spent more time configuring keys than actually typing words
;; description: This contract tracks keymap configuration sessions and compares them against 
;;              actual productive typing time, providing alerts when the ratio becomes concerning.

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-invalid-session (err u101))
(define-constant err-session-not-found (err u102))
(define-constant err-invalid-threshold (err u103))
(define-constant err-already-exists (err u104))
(define-constant err-invalid-time (err u105))
(define-constant err-unauthorized (err u106))

;; Alert threshold - when config time is 3x more than typing time
(define-constant default-alert-ratio u300) ;; 300% = 3x

;; Data Variables
(define-data-var global-alert-threshold uint default-alert-ratio)
(define-data-var total-sessions uint u0)
(define-data-var total-alerts-triggered uint u0)

;; Data Maps

;; Session tracking: stores configuration and typing time for each session
(define-map sessions
  { session-id: uint }
  {
    user: principal,
    config-time-minutes: uint,
    typing-time-minutes: uint,
    word-count: uint,
    timestamp: uint,
    alert-triggered: bool,
    session-name: (string-ascii 50)
  }
)

;; User statistics
(define-map user-stats
  { user: principal }
  {
    total-config-time: uint,
    total-typing-time: uint,
    total-words-typed: uint,
    session-count: uint,
    alerts-received: uint,
    last-session-id: uint
  }
)

;; User preferences for alert thresholds
(define-map user-preferences
  { user: principal }
  {
    custom-alert-ratio: uint,
    alerts-enabled: bool
  }
)

;; Private Functions

;; Calculate the configuration to typing ratio (as percentage)
(define-private (calculate-ratio (config-time uint) (typing-time uint))
  (if (is-eq typing-time u0)
    u999999 ;; Return very high number if no typing time
    (/ (* config-time u100) typing-time)
  )
)

;; Check if an alert should be triggered based on ratio
(define-private (should-trigger-alert (ratio uint) (user principal))
  (let
    (
      (threshold (get-user-threshold user))
    )
    (>= ratio threshold)
  )
)

;; Get user's alert threshold (custom or global)
(define-private (get-user-threshold (user principal))
  (match (map-get? user-preferences { user: user })
    prefs (get custom-alert-ratio prefs)
    (var-get global-alert-threshold)
  )
)

;; Update user statistics after session
(define-private (update-user-stats 
  (user principal) 
  (config-time uint) 
  (typing-time uint) 
  (words uint)
  (session-id uint)
  (alert-triggered bool))
  (let
    (
      (current-stats (default-to 
        {
          total-config-time: u0,
          total-typing-time: u0,
          total-words-typed: u0,
          session-count: u0,
          alerts-received: u0,
          last-session-id: u0
        }
        (map-get? user-stats { user: user })
      ))
    )
    (map-set user-stats
      { user: user }
      {
        total-config-time: (+ (get total-config-time current-stats) config-time),
        total-typing-time: (+ (get total-typing-time current-stats) typing-time),
        total-words-typed: (+ (get total-words-typed current-stats) words),
        session-count: (+ (get session-count current-stats) u1),
        alerts-received: (if alert-triggered 
          (+ (get alerts-received current-stats) u1)
          (get alerts-received current-stats)
        ),
        last-session-id: session-id
      }
    )
  )
)

;; Public Functions

;; Record a new keymap configuration session
(define-public (record-session 
  (config-time-minutes uint) 
  (typing-time-minutes uint)
  (word-count uint)
  (session-name (string-ascii 50)))
  (let
    (
      (session-id (+ (var-get total-sessions) u1))
      (user tx-sender)
      (ratio (calculate-ratio config-time-minutes typing-time-minutes))
      (alert (should-trigger-alert ratio user))
    )
    ;; Validate inputs
    (asserts! (> config-time-minutes u0) err-invalid-time)
    (asserts! (> typing-time-minutes u0) err-invalid-time)
    
    ;; Store session data
    (map-set sessions
      { session-id: session-id }
      {
        user: user,
        config-time-minutes: config-time-minutes,
        typing-time-minutes: typing-time-minutes,
        word-count: word-count,
        timestamp: stacks-block-height,
        alert-triggered: alert,
        session-name: session-name
      }
    )
    
    ;; Update statistics
    (update-user-stats user config-time-minutes typing-time-minutes word-count session-id alert)
    
    ;; Update global counters
    (var-set total-sessions session-id)
    (if alert
      (var-set total-alerts-triggered (+ (var-get total-alerts-triggered) u1))
      true
    )
    
    (ok { session-id: session-id, alert-triggered: alert, ratio: ratio })
  )
)

;; Set custom alert threshold for a user
(define-public (set-alert-threshold (ratio uint))
  (begin
    (asserts! (>= ratio u100) err-invalid-threshold) ;; Minimum 100% (1:1 ratio)
    (map-set user-preferences
      { user: tx-sender }
      {
        custom-alert-ratio: ratio,
        alerts-enabled: true
      }
    )
    (ok true)
  )
)

;; Toggle alerts on/off for user
(define-public (toggle-alerts (enabled bool))
  (let
    (
      (current-prefs (default-to
        { custom-alert-ratio: (var-get global-alert-threshold), alerts-enabled: true }
        (map-get? user-preferences { user: tx-sender })
      ))
    )
    (map-set user-preferences
      { user: tx-sender }
      {
        custom-alert-ratio: (get custom-alert-ratio current-prefs),
        alerts-enabled: enabled
      }
    )
    (ok true)
  )
)

;; Update global alert threshold (owner only)
(define-public (set-global-threshold (new-threshold uint))
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (asserts! (>= new-threshold u100) err-invalid-threshold)
    (var-set global-alert-threshold new-threshold)
    (ok true)
  )
)

;; Read-only Functions

;; Get session details by ID
(define-read-only (get-session (session-id uint))
  (map-get? sessions { session-id: session-id })
)

;; Get user statistics
(define-read-only (get-user-statistics (user principal))
  (map-get? user-stats { user: user })
)

;; Get user preferences
(define-read-only (get-user-preferences (user principal))
  (map-get? user-preferences { user: user })
)

;; Get global statistics
(define-read-only (get-global-stats)
  (ok {
    total-sessions: (var-get total-sessions),
    total-alerts-triggered: (var-get total-alerts-triggered),
    global-alert-threshold: (var-get global-alert-threshold)
  })
)

;; Calculate current ratio for a user
(define-read-only (get-user-ratio (user principal))
  (match (map-get? user-stats { user: user })
    stats (ok (calculate-ratio 
      (get total-config-time stats) 
      (get total-typing-time stats)
    ))
    err-session-not-found
  )
)

;; Check if user would trigger alert with current stats
(define-read-only (would-trigger-alert (user principal))
  (match (get-user-ratio user)
    ratio-result (ok (should-trigger-alert ratio-result user))
    error-val (err u107)
  )
)

;; Get productivity score (words per minute of config time)
(define-read-only (get-productivity-score (user principal))
  (match (map-get? user-stats { user: user })
    stats 
      (if (> (get total-config-time stats) u0)
        (ok (/ (get total-words-typed stats) (get total-config-time stats)))
        (ok u0)
      )
    err-session-not-found
  )
)

