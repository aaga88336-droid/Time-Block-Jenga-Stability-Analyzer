;; Buffer-Bravery-Index
;; Quantifies your willingness to leave white space unfilled
;; This contract tracks and rewards intentional schedule gaps

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u200))
(define-constant err-invalid-duration (err u201))
(define-constant err-not-found (err u202))
(define-constant err-buffer-violated (err u203))
(define-constant err-already-exists (err u204))
(define-constant err-invalid-buffer (err u205))

;; Buffer size categories
(define-constant buffer-tiny u5)      ;; 5 blocks
(define-constant buffer-small u15)    ;; 15 blocks
(define-constant buffer-medium u30)   ;; 30 blocks
(define-constant buffer-large u60)    ;; 60 blocks
(define-constant buffer-xlarge u120)  ;; 120 blocks

;; Bravery score multipliers
(define-constant multiplier-tiny u1)
(define-constant multiplier-small u2)
(define-constant multiplier-medium u3)
(define-constant multiplier-large u5)
(define-constant multiplier-xlarge u8)

;; Data variables
(define-data-var total-buffers-created uint u0)
(define-data-var total-buffers-maintained uint u0)
(define-data-var global-bravery-score uint u0)

;; Data maps
(define-map buffer-zones
  { user: principal, buffer-id: uint }
  {
    duration: uint,
    start-time: uint,
    end-time: uint,
    violated: bool,
    bravery-points: uint,
    category: uint
  }
)

(define-map user-buffer-stats
  { user: principal }
  {
    total-buffers: uint,
    active-buffers: uint,
    maintained-buffers: uint,
    violated-buffers: uint,
    bravery-score: uint,
    longest-buffer: uint,
    consistency-streak: uint
  }
)

(define-map user-buffer-counter
  { user: principal }
  { count: uint }
)

(define-map weekly-bravery
  { user: principal, week: uint }
  { score: uint, buffers: uint }
)

(define-map buffer-achievements
  { user: principal, achievement-id: uint }
  { name: (string-ascii 50), earned-at: uint, bonus-points: uint }
)

;; Private functions

(define-private (get-buffer-category (duration uint))
  (if (< duration buffer-tiny)
    u0
    (if (< duration buffer-small)
      u1
      (if (< duration buffer-medium)
        u2
        (if (< duration buffer-large)
          u3
          (if (< duration buffer-xlarge)
            u4
            u5
          )
        )
      )
    )
  )
)

(define-private (calculate-bravery-points (duration uint) (category uint))
  (let
    (
      (base-points duration)
      (multiplier (if (is-eq category u1)
                    multiplier-tiny
                    (if (is-eq category u2)
                      multiplier-small
                      (if (is-eq category u3)
                        multiplier-medium
                        (if (is-eq category u4)
                          multiplier-large
                          (if (is-eq category u5)
                            multiplier-xlarge
                            u1
                          )
                        )
                      )
                    )))
    )
    (* base-points multiplier)
  )
)

(define-private (check-consistency-streak (user principal) (current-streak uint))
  (if (>= current-streak u10)
    u100
    (if (>= current-streak u5)
      u50
      u0
    )
  )
)

;; Public functions

(define-public (create-buffer (duration uint))
  (let
    (
      (caller tx-sender)
      (current-time stacks-block-height)
      (user-counter (default-to { count: u0 } (map-get? user-buffer-counter { user: caller })))
      (buffer-id (get count user-counter))
      (category (get-buffer-category duration))
      (bravery-points (calculate-bravery-points duration category))
      (user-stats (default-to
        { total-buffers: u0, active-buffers: u0, maintained-buffers: u0, violated-buffers: u0, bravery-score: u0, longest-buffer: u0, consistency-streak: u0 }
        (map-get? user-buffer-stats { user: caller })
      ))
      (end-time (+ current-time duration))
    )
    ;; Validate duration
    (asserts! (> duration u0) err-invalid-duration)
    (asserts! (> category u0) err-invalid-buffer)
    
    ;; Create buffer zone
    (map-set buffer-zones
      { user: caller, buffer-id: buffer-id }
      {
        duration: duration,
        start-time: current-time,
        end-time: end-time,
        violated: false,
        bravery-points: bravery-points,
        category: category
      }
    )
    
    ;; Update user statistics
    (let
      (
        (new-longest (if (> duration (get longest-buffer user-stats))
                       duration
                       (get longest-buffer user-stats)))
        (new-streak (+ (get consistency-streak user-stats) u1))
      )
      (map-set user-buffer-stats
        { user: caller }
        {
          total-buffers: (+ (get total-buffers user-stats) u1),
          active-buffers: (+ (get active-buffers user-stats) u1),
          maintained-buffers: (get maintained-buffers user-stats),
          violated-buffers: (get violated-buffers user-stats),
          bravery-score: (+ (get bravery-score user-stats) bravery-points),
          longest-buffer: new-longest,
          consistency-streak: new-streak
        }
      )
    )
    
    ;; Update counter
    (map-set user-buffer-counter
      { user: caller }
      { count: (+ buffer-id u1) }
    )
    
    ;; Update global stats
    (var-set total-buffers-created (+ (var-get total-buffers-created) u1))
    (var-set global-bravery-score (+ (var-get global-bravery-score) bravery-points))
    
    (ok buffer-id)
  )
)

(define-public (mark-buffer-violated (buffer-id uint))
  (let
    (
      (caller tx-sender)
      (buffer-data (map-get? buffer-zones { user: caller, buffer-id: buffer-id }))
    )
    (asserts! (is-some buffer-data) err-not-found)
    (asserts! (not (get violated (unwrap-panic buffer-data))) err-already-exists)
    
    ;; Mark buffer as violated
    (map-set buffer-zones
      { user: caller, buffer-id: buffer-id }
      (merge (unwrap-panic buffer-data) { violated: true })
    )
    
    ;; Update user statistics
    (let
      (
        (user-stats (unwrap-panic (map-get? user-buffer-stats { user: caller })))
        (lost-points (get bravery-points (unwrap-panic buffer-data)))
      )
      (map-set user-buffer-stats
        { user: caller }
        (merge user-stats
          {
            active-buffers: (- (get active-buffers user-stats) u1),
            violated-buffers: (+ (get violated-buffers user-stats) u1),
            bravery-score: (if (>= (get bravery-score user-stats) lost-points)
                             (- (get bravery-score user-stats) lost-points)
                             u0),
            consistency-streak: u0
          }
        )
      )
    )
    
    (ok true)
  )
)

(define-public (complete-buffer (buffer-id uint))
  (let
    (
      (caller tx-sender)
      (current-time stacks-block-height)
      (buffer-data (map-get? buffer-zones { user: caller, buffer-id: buffer-id }))
    )
    (asserts! (is-some buffer-data) err-not-found)
    
    (let
      (
        (buffer (unwrap-panic buffer-data))
      )
      (asserts! (not (get violated buffer)) err-buffer-violated)
      (asserts! (>= current-time (get end-time buffer)) err-invalid-buffer)
      
      ;; Update user statistics
      (let
        (
          (user-stats (unwrap-panic (map-get? user-buffer-stats { user: caller })))
          (bonus-points (/ (get bravery-points buffer) u2))
        )
        (map-set user-buffer-stats
          { user: caller }
          (merge user-stats
            {
              active-buffers: (- (get active-buffers user-stats) u1),
              maintained-buffers: (+ (get maintained-buffers user-stats) u1),
              bravery-score: (+ (get bravery-score user-stats) bonus-points)
            }
          )
        )
        
        ;; Update global maintained count
        (var-set total-buffers-maintained (+ (var-get total-buffers-maintained) u1))
        
        (ok bonus-points)
      )
    )
  )
)

(define-public (award-consistency-bonus)
  (let
    (
      (caller tx-sender)
      (user-stats (map-get? user-buffer-stats { user: caller }))
    )
    (asserts! (is-some user-stats) err-not-found)
    
    (let
      (
        (stats (unwrap-panic user-stats))
        (streak (get consistency-streak stats))
        (bonus (check-consistency-streak caller streak))
      )
      (asserts! (> bonus u0) err-invalid-buffer)
      
      (map-set user-buffer-stats
        { user: caller }
        (merge stats { bravery-score: (+ (get bravery-score stats) bonus) })
      )
      
      (ok bonus)
    )
  )
)

;; Read-only functions

(define-read-only (get-bravery-score (user principal))
  (ok (get bravery-score (default-to
    { total-buffers: u0, active-buffers: u0, maintained-buffers: u0, violated-buffers: u0, bravery-score: u0, longest-buffer: u0, consistency-streak: u0 }
    (map-get? user-buffer-stats { user: user })
  )))
)

(define-read-only (get-user-buffer-stats (user principal))
  (ok (map-get? user-buffer-stats { user: user }))
)

(define-read-only (get-buffer-details (user principal) (buffer-id uint))
  (ok (map-get? buffer-zones { user: user, buffer-id: buffer-id }))
)

(define-read-only (get-active-buffers (user principal))
  (ok (get active-buffers (default-to
    { total-buffers: u0, active-buffers: u0, maintained-buffers: u0, violated-buffers: u0, bravery-score: u0, longest-buffer: u0, consistency-streak: u0 }
    (map-get? user-buffer-stats { user: user })
  )))
)

(define-read-only (get-maintenance-rate (user principal))
  (let
    (
      (user-stats (map-get? user-buffer-stats { user: user }))
    )
    (if (is-some user-stats)
      (let
        (
          (stats (unwrap-panic user-stats))
          (total (get total-buffers stats))
          (maintained (get maintained-buffers stats))
        )
        (ok (if (> total u0)
          (/ (* maintained u100) total)
          u0
        ))
      )
      (ok u0)
    )
  )
)

(define-read-only (get-consistency-streak (user principal))
  (ok (get consistency-streak (default-to
    { total-buffers: u0, active-buffers: u0, maintained-buffers: u0, violated-buffers: u0, bravery-score: u0, longest-buffer: u0, consistency-streak: u0 }
    (map-get? user-buffer-stats { user: user })
  )))
)

(define-read-only (get-longest-buffer (user principal))
  (ok (get longest-buffer (default-to
    { total-buffers: u0, active-buffers: u0, maintained-buffers: u0, violated-buffers: u0, bravery-score: u0, longest-buffer: u0, consistency-streak: u0 }
    (map-get? user-buffer-stats { user: user })
  )))
)

(define-read-only (get-total-buffers-created)
  (ok (var-get total-buffers-created))
)

(define-read-only (get-total-buffers-maintained)
  (ok (var-get total-buffers-maintained))
)

(define-read-only (get-global-bravery-score)
  (ok (var-get global-bravery-score))
)

(define-read-only (calculate-bravery-rank (user principal))
  (let
    (
      (user-stats (map-get? user-buffer-stats { user: user }))
    )
    (if (is-some user-stats)
      (let
        (
          (score (get bravery-score (unwrap-panic user-stats)))
        )
        (ok (if (< score u100)
          "novice"
          (if (< score u500)
            "brave"
            (if (< score u1000)
              "courageous"
              (if (< score u5000)
                "fearless"
                "legendary"
              )
            )
          )
        ))
      )
      (ok "unranked")
    )
  )
)

;; title: buffer-bravery-index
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

