;; title: tupperware-ecosystem-drift-analyzer
;; version: 1.0.0
;; summary: Models population loss of matching lids over time
;; description: Tracks Tupperware containers and lids, monitoring the mysterious drift phenomenon

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-found (err u101))
(define-constant err-already-exists (err u102))
(define-constant err-invalid-input (err u103))
(define-constant err-insufficient-balance (err u104))
(define-constant err-unauthorized (err u105))

;; Data Variables
(define-data-var total-containers uint u0)
(define-data-var total-lids uint u0)
(define-data-var total-matched-pairs uint u0)
(define-data-var drift-coefficient uint u0)
(define-data-var ecosystem-health-score uint u100)
(define-data-var last-audit-timestamp uint u0)

;; Data Maps
(define-map containers
  { container-id: uint }
  {
    owner: principal,
    size: (string-ascii 20),
    color: (string-ascii 20),
    has-lid: bool,
    lid-id: (optional uint),
    purchase-date: uint,
    last-used: uint,
    is-active: bool
  }
)

(define-map lids
  { lid-id: uint }
  {
    owner: principal,
    size: (string-ascii 20),
    color: (string-ascii 20),
    matched-container: (optional uint),
    purchase-date: uint,
    is-orphaned: bool,
    is-active: bool
  }
)

(define-map user-stats
  { user: principal }
  {
    total-containers: uint,
    total-lids: uint,
    matched-pairs: uint,
    orphaned-containers: uint,
    orphaned-lids: uint,
    drift-rate: uint
  }
)

(define-map drift-history
  { timestamp: uint }
  {
    total-containers: uint,
    total-lids: uint,
    matched-pairs: uint,
    drift-percentage: uint,
    recorded-by: principal
  }
)

;; Private Functions
(define-private (calculate-drift-rate (num-containers uint) (num-lids uint))
  (if (is-eq num-containers u0)
    u0
    (if (> num-lids num-containers)
      u0
      (/ (* (- num-containers num-lids) u100) num-containers)
    )
  )
)

(define-private (update-ecosystem-health)
  (let
    (
      (num-containers (var-get total-containers))
      (num-lids (var-get total-lids))
      (num-pairs (var-get total-matched-pairs))
      (drift (calculate-drift-rate num-containers num-lids))
    )
    (var-set drift-coefficient drift)
    (if (is-eq num-containers u0)
      (var-set ecosystem-health-score u100)
      (let ((health (- u100 (min drift u100))))
        (var-set ecosystem-health-score health)
      )
    )
    (ok true)
  )
)

(define-private (min (a uint) (b uint))
  (if (< a b) a b)
)

(define-private (max (a uint) (b uint))
  (if (> a b) a b)
)

;; Public Functions
(define-public (register-container (container-id uint) (size (string-ascii 20)) (color (string-ascii 20)))
  (let
    (
      (caller tx-sender)
      (current-time stacks-block-height)
    )
    (asserts! (is-none (map-get? containers { container-id: container-id })) err-already-exists)
    (map-set containers
      { container-id: container-id }
      {
        owner: caller,
        size: size,
        color: color,
        has-lid: false,
        lid-id: none,
        purchase-date: current-time,
        last-used: current-time,
        is-active: true
      }
    )
    (var-set total-containers (+ (var-get total-containers) u1))
    (unwrap-panic (update-user-stats caller))
    (update-ecosystem-health)
  )
)

(define-public (register-lid (lid-id uint) (size (string-ascii 20)) (color (string-ascii 20)))
  (let
    (
      (caller tx-sender)
      (current-time stacks-block-height)
    )
    (asserts! (is-none (map-get? lids { lid-id: lid-id })) err-already-exists)
    (map-set lids
      { lid-id: lid-id }
      {
        owner: caller,
        size: size,
        color: color,
        matched-container: none,
        purchase-date: current-time,
        is-orphaned: true,
        is-active: true
      }
    )
    (var-set total-lids (+ (var-get total-lids) u1))
    (unwrap-panic (update-user-stats caller))
    (update-ecosystem-health)
  )
)

(define-public (match-container-lid (container-id uint) (lid-id uint))
  (let
    (
      (container (unwrap! (map-get? containers { container-id: container-id }) err-not-found))
      (lid (unwrap! (map-get? lids { lid-id: lid-id }) err-not-found))
      (caller tx-sender)
    )
    (asserts! (is-eq (get owner container) caller) err-unauthorized)
    (asserts! (is-eq (get owner lid) caller) err-unauthorized)
    (asserts! (is-eq (get size container) (get size lid)) err-invalid-input)
    (asserts! (not (get has-lid container)) err-invalid-input)
    (asserts! (get is-orphaned lid) err-invalid-input)
    
    (map-set containers
      { container-id: container-id }
      (merge container { has-lid: true, lid-id: (some lid-id) })
    )
    (map-set lids
      { lid-id: lid-id }
      (merge lid { matched-container: (some container-id), is-orphaned: false })
    )
    (var-set total-matched-pairs (+ (var-get total-matched-pairs) u1))
    (unwrap-panic (update-user-stats caller))
    (update-ecosystem-health)
  )
)

(define-public (unmatch-container-lid (container-id uint))
  (let
    (
      (container (unwrap! (map-get? containers { container-id: container-id }) err-not-found))
      (lid-id-opt (get lid-id container))
      (caller tx-sender)
    )
    (asserts! (is-eq (get owner container) caller) err-unauthorized)
    (asserts! (get has-lid container) err-invalid-input)
    
    (match lid-id-opt
      lid-id-value
      (let
        ((lid (unwrap! (map-get? lids { lid-id: lid-id-value }) err-not-found)))
        (map-set containers
          { container-id: container-id }
          (merge container { has-lid: false, lid-id: none })
        )
        (map-set lids
          { lid-id: lid-id-value }
          (merge lid { matched-container: none, is-orphaned: true })
        )
        (var-set total-matched-pairs (- (var-get total-matched-pairs) u1))
        (unwrap-panic (update-user-stats caller))
        (update-ecosystem-health)
      )
      err-not-found
    )
  )
)

(define-public (report-lost-lid (container-id uint))
  (let
    (
      (container (unwrap! (map-get? containers { container-id: container-id }) err-not-found))
      (lid-id-opt (get lid-id container))
      (caller tx-sender)
    )
    (asserts! (is-eq (get owner container) caller) err-unauthorized)
    
    (match lid-id-opt
      lid-id-value
      (begin
        (map-set lids
          { lid-id: lid-id-value }
          (merge (unwrap! (map-get? lids { lid-id: lid-id-value }) err-not-found) { is-active: false })
        )
        (map-set containers
          { container-id: container-id }
          (merge container { has-lid: false, lid-id: none })
        )
        (var-set total-lids (- (var-get total-lids) u1))
        (if (get has-lid container)
          (var-set total-matched-pairs (- (var-get total-matched-pairs) u1))
          true
        )
        (unwrap-panic (update-user-stats caller))
        (update-ecosystem-health)
      )
      (ok true)
    )
  )
)

(define-public (record-drift-snapshot)
  (let
    (
      (current-time stacks-block-height)
      (num-containers (var-get total-containers))
      (num-lids (var-get total-lids))
      (pairs (var-get total-matched-pairs))
      (drift-pct (calculate-drift-rate num-containers num-lids))
    )
    (map-set drift-history
      { timestamp: current-time }
      {
        total-containers: num-containers,
        total-lids: num-lids,
        matched-pairs: pairs,
        drift-percentage: drift-pct,
        recorded-by: tx-sender
      }
    )
    (var-set last-audit-timestamp current-time)
    (ok true)
  )
)

(define-private (update-user-stats (user principal))
  (let
    (
      (current-stats (default-to
        {
          total-containers: u0,
          total-lids: u0,
          matched-pairs: u0,
          orphaned-containers: u0,
          orphaned-lids: u0,
          drift-rate: u0
        }
        (map-get? user-stats { user: user })
      ))
    )
    (ok true)
  )
)

;; Read-Only Functions
(define-read-only (get-container-info (container-id uint))
  (ok (map-get? containers { container-id: container-id }))
)

(define-read-only (get-lid-info (lid-id uint))
  (ok (map-get? lids { lid-id: lid-id }))
)

(define-read-only (get-ecosystem-stats)
  (ok {
    total-containers: (var-get total-containers),
    total-lids: (var-get total-lids),
    matched-pairs: (var-get total-matched-pairs),
    drift-coefficient: (var-get drift-coefficient),
    health-score: (var-get ecosystem-health-score)
  })
)

(define-read-only (get-user-statistics (user principal))
  (ok (map-get? user-stats { user: user }))
)

(define-read-only (get-drift-snapshot (timestamp uint))
  (ok (map-get? drift-history { timestamp: timestamp }))
)

(define-read-only (calculate-user-drift (user principal))
  (let
    (
      (stats (default-to
        { total-containers: u0, total-lids: u0, matched-pairs: u0, orphaned-containers: u0, orphaned-lids: u0, drift-rate: u0 }
        (map-get? user-stats { user: user })
      ))
    )
    (ok (calculate-drift-rate (get total-containers stats) (get total-lids stats)))
  )
)

(define-read-only (is-ecosystem-healthy)
  (ok (>= (var-get ecosystem-health-score) u70))
)

(define-read-only (get-last-audit-time)
  (ok (var-get last-audit-timestamp))
)


