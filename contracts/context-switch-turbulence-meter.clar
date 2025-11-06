;; Context-Switch-Turbulence-Meter
;; Scores risk of collapse after each micro-interruption
;; This contract tracks context switches and calculates turbulence scores

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-invalid-severity (err u101))
(define-constant err-not-found (err u102))
(define-constant err-already-exists (err u103))
(define-constant err-invalid-duration (err u104))

;; Severity levels
(define-constant severity-low u1)
(define-constant severity-medium u2)
(define-constant severity-high u3)
(define-constant severity-critical u4)

;; Turbulence thresholds
(define-constant threshold-stable u100)
(define-constant threshold-moderate u250)
(define-constant threshold-high u500)
(define-constant threshold-critical u1000)

;; Data variables
(define-data-var total-switches uint u0)
(define-data-var global-turbulence uint u0)

;; Data maps
(define-map context-switches
  { user: principal, switch-id: uint }
  {
    severity: uint,
    timestamp: uint,
    duration: uint,
    turbulence-impact: uint,
    recovered: bool
  }
)

(define-map user-statistics
  { user: principal }
  {
    total-switches: uint,
    cumulative-turbulence: uint,
    last-switch-time: uint,
    recovery-count: uint,
    stability-rating: uint
  }
)

(define-map user-switch-counter
  { user: principal }
  { count: uint }
)

(define-map daily-turbulence
  { user: principal, day: uint }
  { turbulence: uint, switch-count: uint }
)

;; Private functions

(define-private (calculate-turbulence-impact (severity uint) (time-since-last uint))
  (let
    (
      (base-impact (* severity u25))
      (frequency-multiplier (if (<= time-since-last u10) u2 u1))
    )
    (* base-impact frequency-multiplier)
  )
)

(define-private (get-stability-rating (turbulence uint))
  (if (<= turbulence threshold-stable)
    u5
    (if (<= turbulence threshold-moderate)
      u4
      (if (<= turbulence threshold-high)
        u3
        (if (<= turbulence threshold-critical)
          u2
          u1
        )
      )
    )
  )
)

(define-private (calculate-recovery-time (severity uint) (current-turbulence uint))
  (let
    (
      (base-recovery (* severity u5))
      (turbulence-factor (/ current-turbulence u10))
    )
    (+ base-recovery turbulence-factor)
  )
)

;; Public functions

(define-public (record-context-switch (severity uint) (duration uint))
  (let
    (
      (caller tx-sender)
      (current-time stacks-block-height)
      (user-counter (default-to { count: u0 } (map-get? user-switch-counter { user: caller })))
      (switch-id (get count user-counter))
      (user-stats (default-to 
        { total-switches: u0, cumulative-turbulence: u0, last-switch-time: u0, recovery-count: u0, stability-rating: u5 }
        (map-get? user-statistics { user: caller })
      ))
      (time-since-last (if (> (get last-switch-time user-stats) u0)
                         (- current-time (get last-switch-time user-stats))
                         u100))
      (turbulence-impact (calculate-turbulence-impact severity time-since-last))
      (new-cumulative-turbulence (+ (get cumulative-turbulence user-stats) turbulence-impact))
      (new-stability-rating (get-stability-rating new-cumulative-turbulence))
    )
    ;; Validate severity
    (asserts! (and (>= severity severity-low) (<= severity severity-critical)) err-invalid-severity)
    (asserts! (> duration u0) err-invalid-duration)
    
    ;; Record the context switch
    (map-set context-switches
      { user: caller, switch-id: switch-id }
      {
        severity: severity,
        timestamp: current-time,
        duration: duration,
        turbulence-impact: turbulence-impact,
        recovered: false
      }
    )
    
    ;; Update user statistics
    (map-set user-statistics
      { user: caller }
      {
        total-switches: (+ (get total-switches user-stats) u1),
        cumulative-turbulence: new-cumulative-turbulence,
        last-switch-time: current-time,
        recovery-count: (get recovery-count user-stats),
        stability-rating: new-stability-rating
      }
    )
    
    ;; Update counter
    (map-set user-switch-counter
      { user: caller }
      { count: (+ switch-id u1) }
    )
    
    ;; Update global stats
    (var-set total-switches (+ (var-get total-switches) u1))
    (var-set global-turbulence (+ (var-get global-turbulence) turbulence-impact))
    
    (ok switch-id)
  )
)

(define-public (mark-switch-recovered (switch-id uint))
  (let
    (
      (caller tx-sender)
      (switch-data (map-get? context-switches { user: caller, switch-id: switch-id }))
    )
    (asserts! (is-some switch-data) err-not-found)
    (asserts! (not (get recovered (unwrap-panic switch-data))) err-already-exists)
    
    (map-set context-switches
      { user: caller, switch-id: switch-id }
      (merge (unwrap-panic switch-data) { recovered: true })
    )
    
    ;; Update recovery count
    (let
      (
        (user-stats (unwrap-panic (map-get? user-statistics { user: caller })))
      )
      (map-set user-statistics
        { user: caller }
        (merge user-stats { recovery-count: (+ (get recovery-count user-stats) u1) })
      )
    )
    
    (ok true)
  )
)

(define-public (apply-turbulence-decay (decay-amount uint))
  (let
    (
      (caller tx-sender)
      (user-stats (map-get? user-statistics { user: caller }))
    )
    (asserts! (is-some user-stats) err-not-found)
    
    (let
      (
        (stats (unwrap-panic user-stats))
        (current-turbulence (get cumulative-turbulence stats))
        (new-turbulence (if (>= current-turbulence decay-amount)
                          (- current-turbulence decay-amount)
                          u0))
        (new-stability (get-stability-rating new-turbulence))
      )
      (map-set user-statistics
        { user: caller }
        (merge stats 
          { 
            cumulative-turbulence: new-turbulence,
            stability-rating: new-stability
          }
        )
      )
      (ok new-turbulence)
    )
  )
)

;; Read-only functions

(define-read-only (get-turbulence-score (user principal))
  (ok (get cumulative-turbulence (default-to 
    { total-switches: u0, cumulative-turbulence: u0, last-switch-time: u0, recovery-count: u0, stability-rating: u5 }
    (map-get? user-statistics { user: user })
  )))
)

(define-read-only (get-stability-rating-for-user (user principal))
  (ok (get stability-rating (default-to 
    { total-switches: u0, cumulative-turbulence: u0, last-switch-time: u0, recovery-count: u0, stability-rating: u5 }
    (map-get? user-statistics { user: user })
  )))
)

(define-read-only (get-user-statistics (user principal))
  (ok (map-get? user-statistics { user: user }))
)

(define-read-only (get-switch-details (user principal) (switch-id uint))
  (ok (map-get? context-switches { user: user, switch-id: switch-id }))
)

(define-read-only (get-total-switches)
  (ok (var-get total-switches))
)

(define-read-only (get-global-turbulence)
  (ok (var-get global-turbulence))
)

(define-read-only (calculate-risk-level (user principal))
  (let
    (
      (user-stats (map-get? user-statistics { user: user }))
    )
    (if (is-some user-stats)
      (let
        (
          (turbulence (get cumulative-turbulence (unwrap-panic user-stats)))
        )
        (ok (if (<= turbulence threshold-stable)
          "stable"
          (if (<= turbulence threshold-moderate)
            "moderate"
            (if (<= turbulence threshold-high)
              "high"
              "critical"
            )
          )
        ))
      )
      (ok "no-data")
    )
  )
)

(define-read-only (get-recovery-percentage (user principal))
  (let
    (
      (user-stats (map-get? user-statistics { user: user }))
    )
    (if (is-some user-stats)
      (let
        (
          (stats (unwrap-panic user-stats))
          (total (get total-switches stats))
          (recovered (get recovery-count stats))
        )
        (ok (if (> total u0)
          (/ (* recovered u100) total)
          u0
        ))
      )
      (ok u0)
    )
  )
)

;; title: context-switch-turbulence-meter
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

