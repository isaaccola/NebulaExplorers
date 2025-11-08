;; Nebula Explorers
;; A cosmic frontier where space pioneers navigate anomalies and discover stellar rewards

;; ===========================================
;; COSMIC CONSTANTS
;; ===========================================

(define-constant mission-commander tx-sender)
(define-constant err-commander-only (err u100))
(define-constant err-anomaly-not-found (err u101))
(define-constant err-already-explored (err u102))
(define-constant err-anomaly-closed (err u103))
(define-constant err-insufficient-fuel (err u104))
(define-constant err-anomaly-not-closed (err u105))
(define-constant err-invalid-anomaly (err u106))
(define-constant err-no-rewards-available (err u107))
(define-constant err-invalid-coordinates (err u400))
(define-constant err-invalid-route (err u401))
(define-constant err-invalid-duration (err u402))
(define-constant err-empty-route (err u403))
(define-constant err-already-catalogued (err u404))
(define-constant err-route-already-validated (err u405))
(define-constant err-invalid-deposit (err u406))
(define-constant err-insufficient-station-reserves (err u407))

;; ===========================================
;; COSMIC VARIABLES
;; ===========================================

(define-data-var next-anomaly-id uint u1)
(define-data-var station-deposit uint u1000000)
(define-data-var station-reserves uint u0)

;; ===========================================
;; COSMIC MAPS
;; ===========================================

(define-map anomaly-records 
  { anomaly-id: uint }
  {
    stellar-coordinates: (string-ascii 200),
    safe-route: (string-ascii 100),
    mission-lead: principal,
    launch-block: uint,
    return-block: uint,
    reward-cache: uint,
    explorers-deployed: uint,
    successful-navigators: uint,
    is-closed: bool,
    is-catalogued: bool
  }
)

(define-map explorer-routes
  { anomaly-id: uint, explorer: principal }
  { 
    navigation-route: (string-ascii 100),
    explored-at: uint,
    is-successful: (optional bool),
    rewards-collected: bool
  }
)

(define-map anomaly-navigators
  { anomaly-id: uint }
  { 
    successful-explorers: (list 100 principal),
    rewards-per-explorer: uint
  }
)

(define-map explorer-logs
  { explorer: principal }
  {
    missions-taken: uint,
    missions-completed: uint,
    total-rewards: uint,
    success-chain: uint,
    record-chain: uint
  }
)

;; ===========================================
;; COSMIC READ-ONLY FUNCTIONS
;; ===========================================

(define-read-only (get-anomaly-record (anomaly-id uint))
  (map-get? anomaly-records { anomaly-id: anomaly-id })
)

(define-read-only (get-anomaly-data (anomaly-id uint))
  (match (get-anomaly-record anomaly-id)
    anomaly-data (some {
      stellar-coordinates: (get stellar-coordinates anomaly-data),
      mission-lead: (get mission-lead anomaly-data),
      return-block: (get return-block anomaly-data),
      reward-cache: (get reward-cache anomaly-data),
      explorers-deployed: (get explorers-deployed anomaly-data),
      is-closed: (get is-closed anomaly-data)
    })
    none
  )
)

(define-read-only (get-explorer-route (anomaly-id uint) (explorer principal))
  (map-get? explorer-routes { anomaly-id: anomaly-id, explorer: explorer })
)

(define-read-only (get-anomaly-navigators (anomaly-id uint))
  (map-get? anomaly-navigators { anomaly-id: anomaly-id })
)

(define-read-only (get-explorer-log (explorer principal))
  (default-to 
    { missions-taken: u0, missions-completed: u0, total-rewards: u0, success-chain: u0, record-chain: u0 }
    (map-get? explorer-logs { explorer: explorer })
  )
)

(define-read-only (get-current-anomaly-id)
  (- (var-get next-anomaly-id) u1)
)

(define-read-only (get-next-anomaly-id)
  (var-get next-anomaly-id)
)

(define-read-only (get-station-deposit)
  (var-get station-deposit)
)

(define-read-only (get-station-reserves)
  (stx-get-balance (as-contract tx-sender))
)

(define-read-only (is-anomaly-open (anomaly-id uint))
  (match (get-anomaly-record anomaly-id)
    anomaly-data (and 
      (>= block-height (get launch-block anomaly-data))
      (< block-height (get return-block anomaly-data))
      (not (get is-closed anomaly-data))
    )
    false
  )
)

(define-read-only (can-collect-rewards (anomaly-id uint) (explorer principal))
  (match (get-explorer-route anomaly-id explorer)
    route-data (and
      (is-some (get is-successful route-data))
      (is-eq (unwrap-panic (get is-successful route-data)) true)
      (not (get rewards-collected route-data))
    )
    false
  )
)

;; ===========================================
;; COSMIC PRIVATE FUNCTIONS
;; ===========================================

(define-private (update-explorer-log (explorer principal) (completed bool) (rewards uint))
  (let ((current-log (get-explorer-log explorer)))
    (let ((new-chain (if completed (+ (get success-chain current-log) u1) u0)))
      (map-set explorer-logs
        { explorer: explorer }
        {
          missions-taken: (+ (get missions-taken current-log) u1),
          missions-completed: (if completed (+ (get missions-completed current-log) u1) (get missions-completed current-log)),
          total-rewards: (+ (get total-rewards current-log) rewards),
          success-chain: new-chain,
          record-chain: (if (> new-chain (get record-chain current-log)) 
                           new-chain 
                           (get record-chain current-log))
        }
      )
    )
  )
)

(define-private (catalogue-navigators (anomaly-id uint))
  (match (get-anomaly-record anomaly-id)
    anomaly-data (begin
      (map-set anomaly-records
        { anomaly-id: anomaly-id }
        (merge anomaly-data { is-catalogued: true })
      )
      true
    )
    false
  )
)

(define-private (route-matches (route1 (string-ascii 100)) (route2 (string-ascii 100)))
  (is-eq route1 route2)
)

;; ===========================================
;; COSMIC PUBLIC FUNCTIONS
;; ===========================================

(define-public (discover-anomaly (stellar-coordinates (string-ascii 200)) (safe-route (string-ascii 100)) (mission-blocks uint))
  (let ((anomaly-id (var-get next-anomaly-id)))
    (asserts! (> mission-blocks u0) err-invalid-duration)
    (asserts! (> (len stellar-coordinates) u0) err-invalid-coordinates)
    (asserts! (> (len safe-route) u0) err-invalid-route)
    
    (try! (stx-transfer? (var-get station-deposit) tx-sender (as-contract tx-sender)))
    
    (map-set anomaly-records
      { anomaly-id: anomaly-id }
      {
        stellar-coordinates: stellar-coordinates,
        safe-route: safe-route,
        mission-lead: tx-sender,
        launch-block: block-height,
        return-block: (+ block-height mission-blocks),
        reward-cache: (var-get station-deposit),
        explorers-deployed: u0,
        successful-navigators: u0,
        is-closed: false,
        is-catalogued: false
      }
    )
    
    (var-set next-anomaly-id (+ anomaly-id u1))
    
    (ok anomaly-id)
  )
)

(define-public (explore-anomaly (anomaly-id uint) (navigation-route (string-ascii 100)))
  (let ((anomaly-data (unwrap! (get-anomaly-record anomaly-id) err-anomaly-not-found)))
    (asserts! (is-anomaly-open anomaly-id) err-anomaly-closed)
    (asserts! (is-none (get-explorer-route anomaly-id tx-sender)) err-already-explored)
    (asserts! (> (len navigation-route) u0) err-empty-route)
    
    (try! (stx-transfer? (var-get station-deposit) tx-sender (as-contract tx-sender)))
    
    (map-set anomaly-records
      { anomaly-id: anomaly-id }
      (merge anomaly-data { 
        reward-cache: (+ (get reward-cache anomaly-data) (var-get station-deposit)),
        explorers-deployed: (+ (get explorers-deployed anomaly-data) u1)
      })
    )
    
    (map-set explorer-routes
      { anomaly-id: anomaly-id, explorer: tx-sender }
      { 
        navigation-route: navigation-route, 
        explored-at: block-height,
        is-successful: none,
        rewards-collected: false
      }
    )
    
    (ok true)
  )
)

(define-public (close-anomaly (anomaly-id uint))
  (let ((anomaly-data (unwrap! (get-anomaly-record anomaly-id) err-anomaly-not-found)))
    (asserts! (>= block-height (get return-block anomaly-data)) err-anomaly-not-closed)
    (asserts! (not (get is-closed anomaly-data)) err-anomaly-closed)
    
    (map-set anomaly-records
      { anomaly-id: anomaly-id }
      (merge anomaly-data { is-closed: true })
    )
    
    (catalogue-navigators anomaly-id)
    
    (ok true)
  )
)

(define-public (catalogue-anomaly (anomaly-id uint))
  (let ((anomaly-data (unwrap! (get-anomaly-record anomaly-id) err-anomaly-not-found)))
    (asserts! (get is-closed anomaly-data) err-anomaly-not-closed)
    (asserts! (not (get is-catalogued anomaly-data)) err-already-catalogued)
    
    (map-set anomaly-records
      { anomaly-id: anomaly-id }
      (merge anomaly-data { is-catalogued: true })
    )
    
    (ok true)
  )
)

(define-public (validate-route (anomaly-id uint) (explorer principal))
  (let (
    (anomaly-data (unwrap! (get-anomaly-record anomaly-id) err-anomaly-not-found))
    (route-data (unwrap! (get-explorer-route anomaly-id explorer) err-anomaly-not-found))
  )
    (asserts! (get is-closed anomaly-data) err-anomaly-not-closed)
    (asserts! (is-none (get is-successful route-data)) err-route-already-validated)
    
    (let ((is-successful (route-matches (get navigation-route route-data) (get safe-route anomaly-data))))
      (map-set explorer-routes
        { anomaly-id: anomaly-id, explorer: explorer }
        (merge route-data { is-successful: (some is-successful) })
      )
      
      (update-explorer-log explorer is-successful u0)
      
      (ok is-successful)
    )
  )
)

(define-public (collect-rewards (anomaly-id uint))
  (let (
    (anomaly-data (unwrap! (get-anomaly-record anomaly-id) err-anomaly-not-found))
    (route-data (unwrap! (get-explorer-route anomaly-id tx-sender) err-anomaly-not-found))
  )
    (asserts! (get is-catalogued anomaly-data) err-anomaly-not-closed)
    (asserts! (can-collect-rewards anomaly-id tx-sender) err-no-rewards-available)
    
    (let (
      (total-cache (get reward-cache anomaly-data))
      (explorers (get explorers-deployed anomaly-data))
      (reward-amount (if (> explorers u0) (/ total-cache u2) u0))
    )
      
      (try! (as-contract (stx-transfer? reward-amount tx-sender tx-sender)))
      
      (map-set explorer-routes
        { anomaly-id: anomaly-id, explorer: tx-sender }
        (merge route-data { rewards-collected: true })
      )
      
      (let ((current-log (get-explorer-log tx-sender)))
        (map-set explorer-logs
          { explorer: tx-sender }
          (merge current-log { 
            total-rewards: (+ (get total-rewards current-log) reward-amount) 
          })
        )
      )
      
      (ok reward-amount)
    )
  )
)

;; ===========================================
;; COMMANDER FUNCTIONS
;; ===========================================

(define-public (set-station-deposit (new-deposit uint))
  (begin
    (asserts! (is-eq tx-sender mission-commander) err-commander-only)
    (asserts! (> new-deposit u0) err-invalid-deposit)
    (var-set station-deposit new-deposit)
    (ok true)
  )
)

(define-public (emergency-close-anomaly (anomaly-id uint))
  (begin
    (asserts! (is-eq tx-sender mission-commander) err-commander-only)
    (let ((anomaly-data (unwrap! (get-anomaly-record anomaly-id) err-anomaly-not-found)))
      (map-set anomaly-records
        { anomaly-id: anomaly-id }
        (merge anomaly-data { is-closed: true, is-catalogued: true })
      )
      (ok true)
    )
  )
)

(define-public (withdraw-station-reserves (amount uint))
  (begin
    (asserts! (is-eq tx-sender mission-commander) err-commander-only)
    (let ((current-reserves (stx-get-balance (as-contract tx-sender))))
      (asserts! (<= amount current-reserves) err-insufficient-station-reserves)
      (try! (as-contract (stx-transfer? amount tx-sender mission-commander)))
      (ok amount)
    )
  )
)