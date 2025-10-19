;; title: offset-automation
;; version: 1.0.0
;; summary: Automated carbon offset purchasing based on environmental impact triggers
;; description: This contract allows users to set up automated carbon offset purchases
;;              triggered by environmental impact metrics such as carbon emissions thresholds

;; traits
;;

;; token definitions
;;

;; constants
;;
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-found (err u101))
(define-constant err-invalid-amount (err u102))
(define-constant err-insufficient-balance (err u103))
(define-constant err-already-exists (err u104))
(define-constant err-trigger-not-met (err u105))
(define-constant err-unauthorized (err u106))

;; Minimum offset amount in micro-units (0.01 units)
(define-constant min-offset-amount u10000)

;; data vars
;;
(define-data-var total-offsets-purchased uint u0)
(define-data-var total-emissions-tracked uint u0)
(define-data-var offset-price-per-ton uint u1000000) ;; Price in micro-STX per ton of CO2

;; data maps
;;

;; User trigger configurations
(define-map user-triggers
    principal
    {
        threshold: uint,           ;; Emission threshold in kg CO2
        auto-purchase: bool,       ;; Whether to auto-purchase offsets
        offset-percentage: uint,   ;; Percentage of emissions to offset (1-100)
        balance: uint              ;; User's prepaid balance for offsets
    }
)

;; User emission records
(define-map user-emissions
    principal
    {
        total-emissions: uint,     ;; Total emissions tracked in kg CO2
        last-offset-amount: uint,  ;; Last offset purchase amount
        last-offset-block: uint    ;; Block height of last offset
    }
)

;; Offset transaction history
(define-map offset-history
    { user: principal, id: uint }
    {
        amount: uint,              ;; Amount of CO2 offset in kg
        cost: uint,                ;; Cost in micro-STX
        block-height: uint,        ;; When offset was purchased
        trigger-type: (string-ascii 20) ;; Type of trigger (manual/auto)
    }
)

;; Counter for offset transaction IDs per user
(define-map user-offset-counter
    principal
    uint
)

;; public functions
;;

;; Initialize or update user trigger configuration
(define-public (set-trigger (threshold uint) (auto-purchase bool) (offset-percentage uint))
    (begin
        (asserts! (and (> offset-percentage u0) (<= offset-percentage u100)) err-invalid-amount)
        (asserts! (> threshold u0) err-invalid-amount)
        (ok (map-set user-triggers
            tx-sender
            {
                threshold: threshold,
                auto-purchase: auto-purchase,
                offset-percentage: offset-percentage,
                balance: (default-to u0 (get balance (map-get? user-triggers tx-sender)))
            }
        ))
    )
)

;; Add funds to user's offset balance
(define-public (deposit-funds (amount uint))
    (let
        (
            (current-config (unwrap! (map-get? user-triggers tx-sender) err-not-found))
            (current-balance (get balance current-config))
        )
        (asserts! (> amount u0) err-invalid-amount)
        (try! (stx-transfer? amount tx-sender (as-contract tx-sender)))
        (ok (map-set user-triggers
            tx-sender
            (merge current-config { balance: (+ current-balance amount) })
        ))
    )
)

;; Record environmental impact (emissions in kg CO2)
(define-public (record-emissions (amount uint))
    (let
        (
            (current-emissions (default-to
                { total-emissions: u0, last-offset-amount: u0, last-offset-block: u0 }
                (map-get? user-emissions tx-sender)
            ))
            (new-total (+ (get total-emissions current-emissions) amount))
            (trigger-config (map-get? user-triggers tx-sender))
        )
        (asserts! (> amount u0) err-invalid-amount)

        ;; Update emissions record
        (map-set user-emissions
            tx-sender
            (merge current-emissions { total-emissions: new-total })
        )

        ;; Update global emissions tracking
        (var-set total-emissions-tracked (+ (var-get total-emissions-tracked) amount))

        ;; Check if auto-purchase trigger is met
        (match trigger-config
            config
            (if (and
                    (get auto-purchase config)
                    (>= new-total (get threshold config))
                )
                (begin
                    (try! (execute-offset-purchase tx-sender config))
                    (ok true)
                )
                (ok true)
            )
            (ok true)
        )
    )
)

;; Manually purchase carbon offsets
(define-public (purchase-offset (amount-kg uint))
    (let
        (
            (trigger-config (unwrap! (map-get? user-triggers tx-sender) err-not-found))
        )
        (asserts! (> amount-kg u0) err-invalid-amount)
        (asserts! (>= amount-kg min-offset-amount) err-invalid-amount)
        (execute-offset-purchase tx-sender trigger-config)
    )
)

;; Withdraw unused funds from offset balance
(define-public (withdraw-funds (amount uint))
    (let
        (
            (current-config (unwrap! (map-get? user-triggers tx-sender) err-not-found))
            (current-balance (get balance current-config))
        )
        (asserts! (> amount u0) err-invalid-amount)
        (asserts! (>= current-balance amount) err-insufficient-balance)

        (try! (as-contract (stx-transfer? amount tx-sender tx-sender)))
        (ok (map-set user-triggers
            tx-sender
            (merge current-config { balance: (- current-balance amount) })
        ))
    )
)

;; Owner function to update offset price
(define-public (set-offset-price (new-price uint))
    (begin
        (asserts! (is-eq tx-sender contract-owner) err-owner-only)
        (asserts! (> new-price u0) err-invalid-amount)
        (ok (var-set offset-price-per-ton new-price))
    )
)

;; read only functions
;;

;; Get user's trigger configuration
(define-read-only (get-user-trigger (user principal))
    (ok (map-get? user-triggers user))
)

;; Get user's emission record
(define-read-only (get-user-emissions (user principal))
    (ok (map-get? user-emissions user))
)

;; Get specific offset transaction from history
(define-read-only (get-offset-history (user principal) (id uint))
    (ok (map-get? offset-history { user: user, id: id }))
)

;; Get total number of offset transactions for a user
(define-read-only (get-user-offset-count (user principal))
    (ok (default-to u0 (map-get? user-offset-counter user)))
)

;; Calculate cost for a given amount of CO2 offset
(define-read-only (calculate-offset-cost (amount-kg uint))
    (ok (/ (* amount-kg (var-get offset-price-per-ton)) u1000))
)

;; Get current offset price per ton
(define-read-only (get-offset-price)
    (ok (var-get offset-price-per-ton))
)

;; Get total offsets purchased across all users
(define-read-only (get-total-offsets)
    (ok (var-get total-offsets-purchased))
)

;; Get total emissions tracked across all users
(define-read-only (get-total-emissions)
    (ok (var-get total-emissions-tracked))
)

;; Check if user's emissions meet their trigger threshold
(define-read-only (check-trigger-status (user principal))
    (let
        (
            (emissions (map-get? user-emissions user))
            (trigger (map-get? user-triggers user))
        )
        (match emissions
            emission-data
            (match trigger
                trigger-data
                (ok (>= (get total-emissions emission-data) (get threshold trigger-data)))
                (ok false)
            )
            (ok false)
        )
    )
)

;; private functions
;;

;; Execute the offset purchase
(define-private (execute-offset-purchase (user principal) (config (tuple (threshold uint) (auto-purchase bool) (offset-percentage uint) (balance uint))))
    (let
        (
            (emissions (default-to
                { total-emissions: u0, last-offset-amount: u0, last-offset-block: u0 }
                (map-get? user-emissions user)
            ))
            (offset-amount (/ (* (get total-emissions emissions) (get offset-percentage config)) u100))
            (cost (unwrap! (calculate-offset-cost offset-amount) err-invalid-amount))
            (current-balance (get balance config))
            (current-counter (default-to u0 (map-get? user-offset-counter user)))
        )
        (asserts! (>= offset-amount min-offset-amount) err-invalid-amount)
        (asserts! (>= current-balance cost) err-insufficient-balance)

        ;; Deduct cost from user balance
        (map-set user-triggers
            user
            (merge config { balance: (- current-balance cost) })
        )

        ;; Update emissions record
        (map-set user-emissions
            user
            {
                total-emissions: u0,  ;; Reset emissions after offset
                last-offset-amount: offset-amount,
                last-offset-block: stacks-block-height
            }
        )

        ;; Record transaction in history
        (map-set offset-history
            { user: user, id: current-counter }
            {
                amount: offset-amount,
                cost: cost,
                block-height: stacks-block-height,
                trigger-type: (if (get auto-purchase config) "auto" "manual")
            }
        )

        ;; Update counter
        (map-set user-offset-counter user (+ current-counter u1))

        ;; Update global totals
        (var-set total-offsets-purchased (+ (var-get total-offsets-purchased) offset-amount))

        (ok offset-amount)
    )
)
