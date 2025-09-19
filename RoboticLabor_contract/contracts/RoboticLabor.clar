
;; title: RoboticLabor
;; version: 1.0.0
;; summary: Synthetic assets smart contract providing industrial automation and robotics workforce exposure
;; description: This contract manages synthetic robotic labor assets, allowing users to mint, trade, and utilize robotic workforce tokens

;; traits
;;

;; token definitions
(define-fungible-token robotic-labor-token)

;; constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-token-owner (err u101))
(define-constant err-insufficient-balance (err u102))
(define-constant err-invalid-amount (err u103))
(define-constant err-robot-not-found (err u104))
(define-constant err-robot-not-available (err u105))
(define-constant err-invalid-robot-type (err u106))

;; Robot types
(define-constant robot-type-assembly u1)
(define-constant robot-type-welding u2)
(define-constant robot-type-packaging u3)
(define-constant robot-type-quality-control u4)
(define-constant robot-type-logistics u5)

;; data vars
(define-data-var token-name (string-ascii 32) "RoboticLabor")
(define-data-var token-symbol (string-ascii 10) "ROBOLAB")
(define-data-var token-decimals uint u6)
(define-data-var total-robots uint u0)
(define-data-var contract-paused bool false)

;; data maps
(define-map robot-registry
  uint
  {
    robot-type: uint,
    efficiency-rating: uint,
    hourly-rate: uint,
    owner: principal,
    is-active: bool,
    total-hours-worked: uint
  }
)

(define-map user-robot-count principal uint)
(define-map robot-availability uint bool)
(define-map robot-type-base-rates uint uint)

;; Initialize base rates for different robot types
(map-set robot-type-base-rates robot-type-assembly u1000)
(map-set robot-type-base-rates robot-type-welding u1200)
(map-set robot-type-base-rates robot-type-packaging u800)
(map-set robot-type-base-rates robot-type-quality-control u1500)
(map-set robot-type-base-rates robot-type-logistics u900)

;; public functions

;; Mint initial tokens to contract deployer
(define-public (initialize-contract (initial-supply uint))
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (ft-mint? robotic-labor-token initial-supply contract-owner)
  )
)

;; Transfer tokens
(define-public (transfer (amount uint) (sender principal) (recipient principal) (memo (optional (buff 34))))
  (begin
    (asserts! (is-eq tx-sender sender) err-not-token-owner)
    (asserts! (> amount u0) err-invalid-amount)
    (ft-transfer? robotic-labor-token amount sender recipient)
  )
)

;; Register a new robotic labor unit
(define-public (register-robot (robot-type uint) (efficiency-rating uint))
  (let
    (
      (robot-id (+ (var-get total-robots) u1))
      (base-rate (default-to u1000 (map-get? robot-type-base-rates robot-type)))
      (adjusted-rate (* base-rate (/ efficiency-rating u100)))
    )
    (asserts! (not (var-get contract-paused)) err-owner-only)
    (asserts! (and (>= robot-type u1) (<= robot-type u5)) err-invalid-robot-type)
    (asserts! (and (>= efficiency-rating u50) (<= efficiency-rating u200)) err-invalid-amount)

    (map-set robot-registry robot-id
      {
        robot-type: robot-type,
        efficiency-rating: efficiency-rating,
        hourly-rate: adjusted-rate,
        owner: tx-sender,
        is-active: true,
        total-hours-worked: u0
      }
    )
    (map-set robot-availability robot-id true)
    (var-set total-robots robot-id)
    (map-set user-robot-count tx-sender
      (+ (default-to u0 (map-get? user-robot-count tx-sender)) u1)
    )
    (ok robot-id)
  )
)

;; Rent a robot for work
(define-public (rent-robot (robot-id uint) (hours uint))
  (let
    (
      (robot-data (unwrap! (map-get? robot-registry robot-id) err-robot-not-found))
      (hourly-rate (get hourly-rate robot-data))
      (total-cost (* hourly-rate hours))
      (robot-owner (get owner robot-data))
    )
    (asserts! (not (var-get contract-paused)) err-owner-only)
    (asserts! (> hours u0) err-invalid-amount)
    (asserts! (get is-active robot-data) err-robot-not-available)
    (asserts! (default-to false (map-get? robot-availability robot-id)) err-robot-not-available)
    (asserts! (>= (ft-get-balance robotic-labor-token tx-sender) total-cost) err-insufficient-balance)

    ;; Transfer payment to robot owner
    (try! (ft-transfer? robotic-labor-token total-cost tx-sender robot-owner))

    ;; Update robot hours worked
    (map-set robot-registry robot-id
      (merge robot-data { total-hours-worked: (+ (get total-hours-worked robot-data) hours) })
    )

    ;; Temporarily mark robot as unavailable
    (map-set robot-availability robot-id false)

    (ok total-cost)
  )
)

;; Make robot available again after work completion
(define-public (complete-robot-work (robot-id uint))
  (let
    (
      (robot-data (unwrap! (map-get? robot-registry robot-id) err-robot-not-found))
    )
    (asserts! (is-eq tx-sender (get owner robot-data)) err-not-token-owner)
    (map-set robot-availability robot-id true)
    (ok true)
  )
)

;; Deactivate a robot
(define-public (deactivate-robot (robot-id uint))
  (let
    (
      (robot-data (unwrap! (map-get? robot-registry robot-id) err-robot-not-found))
    )
    (asserts! (is-eq tx-sender (get owner robot-data)) err-not-token-owner)
    (map-set robot-registry robot-id
      (merge robot-data { is-active: false })
    )
    (map-set robot-availability robot-id false)
    (ok true)
  )
)

;; Emergency pause contract (owner only)
(define-public (pause-contract)
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (var-set contract-paused true)
    (ok true)
  )
)

;; Resume contract operations (owner only)
(define-public (resume-contract)
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (var-set contract-paused false)
    (ok true)
  )
)

;; read only functions

;; Get token information
(define-read-only (get-name)
  (ok (var-get token-name))
)

(define-read-only (get-symbol)
  (ok (var-get token-symbol))
)

(define-read-only (get-decimals)
  (ok (var-get token-decimals))
)

(define-read-only (get-balance (who principal))
  (ok (ft-get-balance robotic-labor-token who))
)

(define-read-only (get-total-supply)
  (ok (ft-get-supply robotic-labor-token))
)

;; Get robot information
(define-read-only (get-robot-info (robot-id uint))
  (map-get? robot-registry robot-id)
)

(define-read-only (get-robot-availability (robot-id uint))
  (default-to false (map-get? robot-availability robot-id))
)

(define-read-only (get-user-robot-count (user principal))
  (default-to u0 (map-get? user-robot-count user))
)

(define-read-only (get-total-robots)
  (ok (var-get total-robots))
)

(define-read-only (is-contract-paused)
  (ok (var-get contract-paused))
)

;; Calculate rental cost for a robot
(define-read-only (calculate-rental-cost (robot-id uint) (hours uint))
  (let
    (
      (robot-data (unwrap! (map-get? robot-registry robot-id) err-robot-not-found))
      (hourly-rate (get hourly-rate robot-data))
    )
    (ok (* hourly-rate hours))
  )
)

;; Get base rate for robot type
(define-read-only (get-robot-type-base-rate (robot-type uint))
  (default-to u0 (map-get? robot-type-base-rates robot-type))
)

;; private functions

;; Validate robot type
(define-private (is-valid-robot-type (robot-type uint))
  (and (>= robot-type u1) (<= robot-type u5))
)

