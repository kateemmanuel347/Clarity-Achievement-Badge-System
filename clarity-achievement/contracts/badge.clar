;; Achievement and Badge System Smart Contract
;; Robust implementation with full feature set

;; Constants
(define-constant CONTRACT-OWNER tx-sender)
(define-constant ERR-UNAUTHORIZED (err u401))
(define-constant ERR-NOT-FOUND (err u404))
(define-constant ERR-INVALID-INPUT (err u400))
(define-constant ERR-ALREADY-EXISTS (err u409))
(define-constant ERR-INSUFFICIENT-POINTS (err u402))

;; Data Structures
(define-map achievements
  { achievement-id: uint }
  {
    name: (string-ascii 50),
    description: (string-ascii 200),
    points: uint,
    icon: (string-ascii 100),
    created-at: uint,
    active: bool
  }
)

(define-map user-achievements
  { user: principal, achievement-id: uint }
  {
    earned-at: uint,
    progress: uint
  }
)

(define-map badges
  { badge-id: uint }
  {
    name: (string-ascii 50),
    description: (string-ascii 200),
    required-points: uint,
    icon: (string-ascii 100),
    created-at: uint,
    active: bool
  }
)

(define-map user-badges
  { user: principal, badge-id: uint }
  { earned-at: uint }
)

(define-map user-points
  { user: principal }
  { total-points: uint }
)

(define-map achievement-counter
  { key: (string-ascii 10) }
  { count: uint }
)

(define-map badge-counter
  { key: (string-ascii 10) }
  { count: uint }
)

;; Helper Functions
(define-private (get-next-achievement-id)
  (let ((current (default-to { count: u0 } (map-get? achievement-counter { key: "counter" }))))
    (+ (get count current) u1)
  )
)

(define-private (get-next-badge-id)
  (let ((current (default-to { count: u0 } (map-get? badge-counter { key: "counter" }))))
    (+ (get count current) u1)
  )
)

(define-private (is-owner)
  (is-eq tx-sender CONTRACT-OWNER)
)

(define-private (get-user-points (user principal))
  (default-to u0 (get total-points (map-get? user-points { user: user })))
)

;; Achievement Management Functions
(define-public (create-achievement (name (string-ascii 50)) (description (string-ascii 200)) (points uint) (icon (string-ascii 100)))
  (if (is-owner)
    (let ((achievement-id (get-next-achievement-id)))
      (map-set achievements
        { achievement-id: achievement-id }
        {
          name: name,
          description: description,
          points: points,
          icon: icon,
          created-at: block-height,
          active: true
        }
      )
      (map-set achievement-counter { key: "counter" } { count: achievement-id })
      (ok achievement-id)
    )
    ERR-UNAUTHORIZED
  )
)

(define-public (award-achievement (user principal) (achievement-id uint))
  (if (is-owner)
    (match (map-get? achievements { achievement-id: achievement-id })
      achievement
      (if (get active achievement)
        (if (is-none (map-get? user-achievements { user: user, achievement-id: achievement-id }))
          (let ((current-points (get-user-points user)))
            (map-set user-achievements
              { user: user, achievement-id: achievement-id }
              { earned-at: block-height, progress: u100 }
            )
            (map-set user-points
              { user: user }
              { total-points: (+ current-points (get points achievement)) }
            )
            (ok true)
          )
          ERR-ALREADY-EXISTS
        )
        ERR-INVALID-INPUT
      )
      ERR-NOT-FOUND
    )
    ERR-UNAUTHORIZED
  )
)

(define-public (revoke-achievement (user principal) (achievement-id uint))
  (if (is-owner)
    (match (map-get? user-achievements { user: user, achievement-id: achievement-id })
      user-ach
      (match (map-get? achievements { achievement-id: achievement-id })
        achievement
        (let ((current-points (get-user-points user)))
          (map-delete user-achievements { user: user, achievement-id: achievement-id })
          (map-set user-points
            { user: user }
            { total-points: (if (>= current-points (get points achievement)) (- current-points (get points achievement)) u0) }
          )
          (ok true)
        )
        ERR-NOT-FOUND
      )
      ERR-NOT-FOUND
    )
    ERR-UNAUTHORIZED
  )
)

;; Badge Management Functions
(define-public (create-badge (name (string-ascii 50)) (description (string-ascii 200)) (required-points uint) (icon (string-ascii 100)))
  (if (is-owner)
    (let ((badge-id (get-next-badge-id)))
      (map-set badges
        { badge-id: badge-id }
        {
          name: name,
          description: description,
          required-points: required-points,
          icon: icon,
          created-at: block-height,
          active: true
        }
      )
      (map-set badge-counter { key: "counter" } { count: badge-id })
      (ok badge-id)
    )
    ERR-UNAUTHORIZED
  )
)

(define-public (check-and-award-badges (user principal))
  (if (is-owner)
    (let ((user-pts (get-user-points user)))
      (ok user-pts)
    )
    ERR-UNAUTHORIZED
  )
)

;; Query Functions
(define-read-only (get-achievement (achievement-id uint))
  (map-get? achievements { achievement-id: achievement-id })
)

(define-read-only (get-user-achievement (user principal) (achievement-id uint))
  (map-get? user-achievements { user: user, achievement-id: achievement-id })
)

(define-read-only (get-badge (badge-id uint))
  (map-get? badges { badge-id: badge-id })
)

(define-read-only (get-user-badge (user principal) (badge-id uint))
  (map-get? user-badges { user: user, badge-id: badge-id })
)

(define-read-only (get-user-total-points (user principal))
  (ok (get-user-points user))
)

(define-read-only (get-achievement-count)
  (ok (default-to u0 (get count (map-get? achievement-counter { key: "counter" }))))
)

(define-read-only (get-badge-count)
  (ok (default-to u0 (get count (map-get? badge-counter { key: "counter" }))))
)

;; Admin Functions
(define-public (deactivate-achievement (achievement-id uint))
  (if (is-owner)
    (match (map-get? achievements { achievement-id: achievement-id })
      achievement
      (begin
        (map-set achievements
          { achievement-id: achievement-id }
          (merge achievement { active: false })
        )
        (ok true)
      )
      ERR-NOT-FOUND
    )
    ERR-UNAUTHORIZED
  )
)

(define-public (deactivate-badge (badge-id uint))
  (if (is-owner)
    (match (map-get? badges { badge-id: badge-id })
      badge
      (begin
        (map-set badges
          { badge-id: badge-id }
          (merge badge { active: false })
        )
        (ok true)
      )
      ERR-NOT-FOUND
    )
    ERR-UNAUTHORIZED
  )
)
