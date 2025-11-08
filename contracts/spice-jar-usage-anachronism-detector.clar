;; title: spice-jar-usage-anachronism-detector
;; version: 1.0.0
;; summary: Flags ingredients bought for 'one recipe' in 2018 still waiting for act two
;; description: Detects anachronistic spice jars and tracks their usage patterns over time

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u200))
(define-constant err-not-found (err u201))
(define-constant err-already-exists (err u202))
(define-constant err-invalid-input (err u203))
(define-constant err-unauthorized (err u204))
(define-constant err-invalid-date (err u205))

(define-constant blocks-per-year u52560) ;; Approximate blocks in a year
(define-constant anachronism-threshold u2) ;; Years of non-use to be considered anachronistic
(define-constant staleness-multiplier u100)

;; Data Variables
(define-data-var total-spice-jars uint u0)
(define-data-var total-anachronistic-jars uint u0)
(define-data-var total-active-jars uint u0)
(define-data-var global-usage-count uint u0)
(define-data-var last-audit-block uint u0)

;; Data Maps
(define-map spice-jars
  { jar-id: uint }
  {
    owner: principal,
    spice-name: (string-ascii 50),
    brand: (string-ascii 30),
    purchase-block: uint,
    purchase-year: uint,
    intended-recipe: (string-ascii 100),
    usage-count: uint,
    last-used-block: uint,
    is-anachronistic: bool,
    is-active: bool,
    staleness-score: uint
  }
)

(define-map usage-history
  { jar-id: uint, usage-index: uint }
  {
    used-at-block: uint,
    recipe-name: (string-ascii 100),
    recorded-by: principal
  }
)

(define-map owner-inventory
  { owner: principal, jar-id: uint }
  {
    is-owned: bool
  }
)

(define-map owner-stats
  { owner: principal }
  {
    total-jars: uint,
    anachronistic-jars: uint,
    active-jars: uint,
    total-usage-events: uint,
    avg-staleness: uint
  }
)

(define-map anachronism-reports
  { report-id: uint }
  {
    jar-id: uint,
    reported-at-block: uint,
    years-inactive: uint,
    staleness-score: uint,
    reporter: principal
  }
)

(define-map spice-categories
  { category-name: (string-ascii 30) }
  {
    total-jars: uint,
    anachronistic-count: uint
  }
)

;; Private Functions
(define-private (calculate-years-since (purchase-block uint) (current-block uint))
  (if (>= current-block purchase-block)
    (/ (- current-block purchase-block) blocks-per-year)
    u0
  )
)

(define-private (calculate-staleness (purchase-block uint) (last-used-block uint) (usage-count uint) (current-height uint))
  (let
    (
      (years-since-purchase (calculate-years-since purchase-block current-height))
      (years-since-use (calculate-years-since last-used-block current-height))
      (base-staleness (* years-since-use staleness-multiplier))
    )
    (if (is-eq usage-count u1)
      (+ base-staleness (* years-since-purchase u50))
      (/ base-staleness (max usage-count u1))
    )
  )
)

(define-private (is-jar-anachronistic (purchase-block uint) (last-used-block uint) (usage-count uint) (current-height uint))
  (let
    (
      (years-inactive (calculate-years-since last-used-block current-height))
    )
    (and 
      (>= years-inactive anachronism-threshold)
      (<= usage-count u1)
    )
  )
)

(define-private (max (a uint) (b uint))
  (if (> a b) a b)
)

(define-private (min (a uint) (b uint))
  (if (< a b) a b)
)

(define-private (update-owner-statistics (owner principal))
  (let
    (
      (current-stats (default-to
        {
          total-jars: u0,
          anachronistic-jars: u0,
          active-jars: u0,
          total-usage-events: u0,
          avg-staleness: u0
        }
        (map-get? owner-stats { owner: owner })
      ))
    )
    (ok true)
  )
)

;; Public Functions
(define-public (register-spice-jar 
    (jar-id uint) 
    (spice-name (string-ascii 50)) 
    (brand (string-ascii 30))
    (purchase-year uint)
    (intended-recipe (string-ascii 100)))
  (let
    (
      (caller tx-sender)
      (current-block stacks-block-height)
    )
    (asserts! (is-none (map-get? spice-jars { jar-id: jar-id })) err-already-exists)
    (asserts! (>= purchase-year u2018) err-invalid-date)
    (asserts! (<= purchase-year u2025) err-invalid-date)
    
    (map-set spice-jars
      { jar-id: jar-id }
      {
        owner: caller,
        spice-name: spice-name,
        brand: brand,
        purchase-block: current-block,
        purchase-year: purchase-year,
        intended-recipe: intended-recipe,
        usage-count: u1,
        last-used-block: current-block,
        is-anachronistic: false,
        is-active: true,
        staleness-score: u0
      }
    )
    
    (map-set owner-inventory
      { owner: caller, jar-id: jar-id }
      { is-owned: true }
    )
    
    (map-set usage-history
      { jar-id: jar-id, usage-index: u0 }
      {
        used-at-block: current-block,
        recipe-name: intended-recipe,
        recorded-by: caller
      }
    )
    
    (var-set total-spice-jars (+ (var-get total-spice-jars) u1))
    (var-set total-active-jars (+ (var-get total-active-jars) u1))
    (unwrap-panic (update-owner-statistics caller))
    (ok jar-id)
  )
)

(define-public (record-usage (jar-id uint) (recipe-name (string-ascii 100)))
  (let
    (
      (jar (unwrap! (map-get? spice-jars { jar-id: jar-id }) err-not-found))
      (caller tx-sender)
      (current-block stacks-block-height)
      (new-usage-count (+ (get usage-count jar) u1))
    )
    (asserts! (is-eq (get owner jar) caller) err-unauthorized)
    (asserts! (get is-active jar) err-invalid-input)
    
    (map-set spice-jars
      { jar-id: jar-id }
      (merge jar {
        usage-count: new-usage-count,
        last-used-block: current-block,
        staleness-score: (calculate-staleness (get purchase-block jar) current-block new-usage-count current-block)
      })
    )
    
    (map-set usage-history
      { jar-id: jar-id, usage-index: (get usage-count jar) }
      {
        used-at-block: current-block,
        recipe-name: recipe-name,
        recorded-by: caller
      }
    )
    
    (var-set global-usage-count (+ (var-get global-usage-count) u1))
    (unwrap-panic (update-owner-statistics caller))
    (ok new-usage-count)
  )
)

(define-public (flag-as-anachronistic (jar-id uint))
  (let
    (
      (jar (unwrap! (map-get? spice-jars { jar-id: jar-id }) err-not-found))
      (current-block stacks-block-height)
      (is-anachronistic (is-jar-anachronistic 
        (get purchase-block jar) 
        (get last-used-block jar) 
        (get usage-count jar)
        current-block))
    )
    (asserts! is-anachronistic err-invalid-input)
    (asserts! (not (get is-anachronistic jar)) err-already-exists)
    
    (map-set spice-jars
      { jar-id: jar-id }
      (merge jar { is-anachronistic: true })
    )
    
    (var-set total-anachronistic-jars (+ (var-get total-anachronistic-jars) u1))
    (var-set total-active-jars (- (var-get total-active-jars) u1))
    
    (let
      (
        (report-id (var-get total-anachronistic-jars))
        (years-inactive (calculate-years-since (get last-used-block jar) current-block))
      )
      (map-set anachronism-reports
        { report-id: report-id }
        {
          jar-id: jar-id,
          reported-at-block: current-block,
          years-inactive: years-inactive,
          staleness-score: (get staleness-score jar),
          reporter: tx-sender
        }
      )
    )
    
    (ok true)
  )
)

(define-public (revive-spice-jar (jar-id uint) (new-recipe (string-ascii 100)))
  (let
    (
      (jar (unwrap! (map-get? spice-jars { jar-id: jar-id }) err-not-found))
      (caller tx-sender)
    )
    (asserts! (is-eq (get owner jar) caller) err-unauthorized)
    (asserts! (get is-anachronistic jar) err-invalid-input)
    
    (record-usage jar-id new-recipe)
  )
)

(define-public (retire-spice-jar (jar-id uint))
  (let
    (
      (jar (unwrap! (map-get? spice-jars { jar-id: jar-id }) err-not-found))
      (caller tx-sender)
    )
    (asserts! (is-eq (get owner jar) caller) err-unauthorized)
    (asserts! (get is-active jar) err-invalid-input)
    
    (map-set spice-jars
      { jar-id: jar-id }
      (merge jar { is-active: false })
    )
    
    (if (get is-anachronistic jar)
      (var-set total-anachronistic-jars (- (var-get total-anachronistic-jars) u1))
      (var-set total-active-jars (- (var-get total-active-jars) u1))
    )
    
    (ok true)
  )
)

(define-public (update-staleness-scores (jar-id uint))
  (let
    (
      (jar (unwrap! (map-get? spice-jars { jar-id: jar-id }) err-not-found))
      (current-block stacks-block-height)
      (new-staleness (calculate-staleness 
        (get purchase-block jar) 
        (get last-used-block jar) 
        (get usage-count jar)
        current-block))
    )
    (map-set spice-jars
      { jar-id: jar-id }
      (merge jar { staleness-score: new-staleness })
    )
    (ok new-staleness)
  )
)

(define-public (perform-audit)
  (begin
    (var-set last-audit-block stacks-block-height)
    (ok {
      total-jars: (var-get total-spice-jars),
      anachronistic-jars: (var-get total-anachronistic-jars),
      active-jars: (var-get total-active-jars),
      audit-block: stacks-block-height
    })
  )
)

;; Read-Only Functions
(define-read-only (get-spice-jar-info (jar-id uint))
  (ok (map-get? spice-jars { jar-id: jar-id }))
)

(define-read-only (get-usage-record (jar-id uint) (usage-index uint))
  (ok (map-get? usage-history { jar-id: jar-id, usage-index: usage-index }))
)

(define-read-only (is-owner (jar-id uint) (user principal))
  (let
    (
      (jar (map-get? spice-jars { jar-id: jar-id }))
    )
    (ok (match jar
      jar-data (is-eq (get owner jar-data) user)
      false
    ))
  )
)

(define-read-only (check-if-anachronistic (jar-id uint))
  (let
    (
      (jar (unwrap! (map-get? spice-jars { jar-id: jar-id }) err-not-found))
      (current-block stacks-block-height)
    )
    (ok (is-jar-anachronistic 
      (get purchase-block jar) 
      (get last-used-block jar) 
      (get usage-count jar)
      current-block))
  )
)

(define-read-only (get-staleness-score (jar-id uint))
  (let
    (
      (jar (unwrap! (map-get? spice-jars { jar-id: jar-id }) err-not-found))
      (current-block stacks-block-height)
    )
    (ok (calculate-staleness 
      (get purchase-block jar) 
      (get last-used-block jar) 
      (get usage-count jar)
      current-block))
  )
)

(define-read-only (get-global-statistics)
  (ok {
    total-spice-jars: (var-get total-spice-jars),
    total-anachronistic-jars: (var-get total-anachronistic-jars),
    total-active-jars: (var-get total-active-jars),
    global-usage-count: (var-get global-usage-count),
    last-audit-block: (var-get last-audit-block)
  })
)

(define-read-only (get-owner-statistics (owner principal))
  (ok (map-get? owner-stats { owner: owner }))
)

(define-read-only (get-anachronism-report (report-id uint))
  (ok (map-get? anachronism-reports { report-id: report-id }))
)

(define-read-only (calculate-years-inactive (jar-id uint))
  (let
    (
      (jar (unwrap! (map-get? spice-jars { jar-id: jar-id }) err-not-found))
    )
    (ok (calculate-years-since (get last-used-block jar) stacks-block-height))
  )
)

(define-read-only (get-usage-count (jar-id uint))
  (let
    (
      (jar (unwrap! (map-get? spice-jars { jar-id: jar-id }) err-not-found))
    )
    (ok (get usage-count jar))
  )
)

(define-read-only (was-single-use (jar-id uint))
  (let
    (
      (jar (unwrap! (map-get? spice-jars { jar-id: jar-id }) err-not-found))
    )
    (ok (is-eq (get usage-count jar) u1))
  )
)


