;; BitCapital Pro - Bitcoin-Native Lending Protocol
;;
;; Summary:
;; BitCapital Pro is a sophisticated Bitcoin-native lending protocol built on 
;; Stacks that enables users to unlock liquidity from their Bitcoin holdings 
;; while maintaining custody and exposure to Bitcoin's price appreciation.
;;
;; Description:
;; BitCapital Pro leverages the security and finality of the Bitcoin blockchain 
;; through Stacks' unique Proof-of-Transfer consensus mechanism to create a 
;; trustless lending environment. The protocol combines institutional-grade 
;; risk management with decentralized governance, offering:
;;
;;   - Bitcoin-Collateralized Lending - Native BTC and STX collateral support
;;   - Adaptive Risk Engine - Dynamic collateral ratios based on market volatility
;;   - Automated Liquidation Protection - Smart contract-enforced position management
;;   - Transparent Interest Rates - Algorithm-driven fair pricing mechanisms
;;   - Cross-Chain Asset Support - Extensible framework for Bitcoin ecosystem tokens
;;
;; Built with Bitcoin's ethos of sound money and decentralization, BitCapital Pro 
;; represents the next evolution of Bitcoin-based decentralized finance, enabling 
;; Bitcoiners to leverage their holdings without compromising on security or custody.
;;

;; PROTOCOL CONFIGURATION

(define-constant CONTRACT_OWNER tx-sender)
(define-constant PROTOCOL_VERSION u1)

;; ERROR CONSTANTS

(define-constant ERR_NOT_AUTHORIZED (err u100))
(define-constant ERR_INSUFFICIENT_COLLATERAL (err u101))
(define-constant ERR_INVALID_AMOUNT (err u102))
(define-constant ERR_ALREADY_INITIALIZED (err u103))
(define-constant ERR_NOT_INITIALIZED (err u104))
(define-constant ERR_LOAN_NOT_FOUND (err u105))
(define-constant ERR_LOAN_NOT_ACTIVE (err u106))
(define-constant ERR_INVALID_LOAN_ID (err u107))
(define-constant ERR_INVALID_PRICE (err u108))
(define-constant ERR_UNSUPPORTED_ASSET (err u109))
(define-constant ERR_LIQUIDATION_REQUIRED (err u110))

;; PROTOCOL ASSETS

(define-constant SUPPORTED_ASSETS (list "BTC" "STX"))

;; PROTOCOL STATE VARIABLES

(define-data-var protocol-initialized bool false)
(define-data-var min-collateral-ratio uint u150) ;; 150% minimum collateral
(define-data-var liquidation-threshold uint u125) ;; 125% liquidation trigger
(define-data-var base-interest-rate uint u5) ;; 5% base annual rate
(define-data-var total-value-locked uint u0)
(define-data-var next-loan-id uint u1)

;; DATA MAPS

;; Core loan data structure
(define-map loans
  { loan-id: uint }
  {
    borrower: principal,
    collateral-asset: (string-ascii 3),
    collateral-amount: uint,
    loan-amount: uint,
    interest-rate: uint,
    creation-height: uint,
    last-update-height: uint,
    status: (string-ascii 10),
  }
)

;; User loan tracking
(define-map user-loans
  { borrower: principal }
  { loan-ids: (list 20 uint) }
)

;; Asset price oracle
(define-map asset-prices
  { asset: (string-ascii 3) }
  {
    price: uint,
    last-updated: uint,
  }
)

;; UTILITY FUNCTIONS

;; Calculate USD value of collateral
(define-private (get-collateral-value
    (asset (string-ascii 3))
    (amount uint)
  )
  (match (map-get? asset-prices { asset: asset })
    price-data (* amount (get price price-data))
    u0
  )
)

;; Calculate collateral ratio (collateral-value / loan-amount * 100)
(define-private (calculate-collateral-ratio
    (collateral-asset (string-ascii 3))
    (collateral-amount uint)
    (loan-amount uint)
  )
  (let ((collateral-value (get-collateral-value collateral-asset collateral-amount)))
    (if (> loan-amount u0)
      (/ (* collateral-value u100) loan-amount)
      u0
    )
  )
)

;; Calculate accrued interest
(define-private (calculate-interest
    (principal uint)
    (rate uint)
    (blocks uint)
  )
  (let (
      (daily-rate (/ rate u365))
      (block-rate (/ daily-rate u144))
    )
    ;; ~144 blocks per day
    (/ (* (* principal block-rate) blocks) u100)
  )
)

;; Validate loan ID
(define-private (is-valid-loan-id (loan-id uint))
  (and (> loan-id u0) (< loan-id (var-get next-loan-id)))
)

;; Check if asset is supported
(define-private (is-supported-asset (asset (string-ascii 3)))
  (is-some (index-of SUPPORTED_ASSETS asset))
)

;; ADMINISTRATIVE FUNCTIONS

;; Initialize the protocol
(define-public (initialize-protocol)
  (begin
    (asserts! (is-eq tx-sender CONTRACT_OWNER) ERR_NOT_AUTHORIZED)
    (asserts! (not (var-get protocol-initialized)) ERR_ALREADY_INITIALIZED)
    (var-set protocol-initialized true)
    (ok true)
  )
)

;; Update asset price (oracle function)
(define-public (update-asset-price
    (asset (string-ascii 3))
    (price uint)
  )
  (begin
    (asserts! (is-eq tx-sender CONTRACT_OWNER) ERR_NOT_AUTHORIZED)
    (asserts! (is-supported-asset asset) ERR_UNSUPPORTED_ASSET)
    (asserts! (> price u0) ERR_INVALID_PRICE)
    (map-set asset-prices { asset: asset } {
      price: price,
      last-updated: stacks-block-height,
    })
    (ok true)
  )
)

;; Update collateral ratio
(define-public (set-collateral-ratio (new-ratio uint))
  (begin
    (asserts! (is-eq tx-sender CONTRACT_OWNER) ERR_NOT_AUTHORIZED)
    (asserts! (>= new-ratio u110) ERR_INVALID_AMOUNT)
    (var-set min-collateral-ratio new-ratio)
    (ok true)
  )
)

;; Update liquidation threshold
(define-public (set-liquidation-threshold (new-threshold uint))
  (begin
    (asserts! (is-eq tx-sender CONTRACT_OWNER) ERR_NOT_AUTHORIZED)
    (asserts! (>= new-threshold u105) ERR_INVALID_AMOUNT)
    (var-set liquidation-threshold new-threshold)
    (ok true)
  )
)

;; CORE LENDING FUNCTIONS

;; Create a new loan
(define-public (create-loan
    (collateral-asset (string-ascii 3))
    (collateral-amount uint)
    (loan-amount uint)
  )
  (let (
      (loan-id (var-get next-loan-id))
      (current-ratio (calculate-collateral-ratio collateral-asset collateral-amount loan-amount))
    )
    (begin
      (asserts! (var-get protocol-initialized) ERR_NOT_INITIALIZED)
      (asserts! (is-supported-asset collateral-asset) ERR_UNSUPPORTED_ASSET)
      (asserts! (> collateral-amount u0) ERR_INVALID_AMOUNT)
      (asserts! (> loan-amount u0) ERR_INVALID_AMOUNT)
      (asserts! (>= current-ratio (var-get min-collateral-ratio))
        ERR_INSUFFICIENT_COLLATERAL
      )

      ;; Create loan record
      (map-set loans { loan-id: loan-id } {
        borrower: tx-sender,
        collateral-asset: collateral-asset,
        collateral-amount: collateral-amount,
        loan-amount: loan-amount,
        interest-rate: (var-get base-interest-rate),
        creation-height: stacks-block-height,
        last-update-height: stacks-block-height,
        status: "active",
      })

      ;; Update user loan tracking
      (match (map-get? user-loans { borrower: tx-sender })
        existing-loans (map-set user-loans { borrower: tx-sender } { loan-ids: (unwrap! (as-max-len? (append (get loan-ids existing-loans) loan-id) u20)
          ERR_INVALID_AMOUNT
        ) }
        )
        (map-set user-loans { borrower: tx-sender } { loan-ids: (list loan-id) })
      )

      ;; Update protocol state
      (var-set next-loan-id (+ loan-id u1))
      (var-set total-value-locked
        (+ (var-get total-value-locked) collateral-amount)
      )

      (ok loan-id)
    )
  )
)

;; Repay loan and release collateral
(define-public (repay-loan (loan-id uint))
  (let (
      (loan-data (unwrap! (map-get? loans { loan-id: loan-id }) ERR_LOAN_NOT_FOUND))
      (blocks-elapsed (- stacks-block-height (get last-update-height loan-data)))
      (interest-owed (calculate-interest (get loan-amount loan-data)
        (get interest-rate loan-data) blocks-elapsed
      ))
      (total-repayment (+ (get loan-amount loan-data) interest-owed))
    )
    (begin
      (asserts! (is-valid-loan-id loan-id) ERR_INVALID_LOAN_ID)
      (asserts! (is-eq (get borrower loan-data) tx-sender) ERR_NOT_AUTHORIZED)
      (asserts! (is-eq (get status loan-data) "active") ERR_LOAN_NOT_ACTIVE)

      ;; Mark loan as repaid
      (map-set loans { loan-id: loan-id }
        (merge loan-data {
          status: "repaid",
          last-update-height: stacks-block-height,
        })
      )

      ;; Update total value locked
      (var-set total-value-locked
        (- (var-get total-value-locked) (get collateral-amount loan-data))
      )

      (ok total-repayment)
    )
  )
)

;; Liquidate undercollateralized loan
(define-public (liquidate-loan (loan-id uint))
  (let (
      (loan-data (unwrap! (map-get? loans { loan-id: loan-id }) ERR_LOAN_NOT_FOUND))
      (current-ratio (calculate-collateral-ratio (get collateral-asset loan-data)
        (get collateral-amount loan-data) (get loan-amount loan-data)
      ))
    )
    (begin
      (asserts! (is-valid-loan-id loan-id) ERR_INVALID_LOAN_ID)
      (asserts! (is-eq (get status loan-data) "active") ERR_LOAN_NOT_ACTIVE)
      (asserts! (<= current-ratio (var-get liquidation-threshold))
        ERR_LIQUIDATION_REQUIRED
      )

      ;; Mark loan as liquidated
      (map-set loans { loan-id: loan-id }
        (merge loan-data {
          status: "liquidated",
          last-update-height: stacks-block-height,
        })
      )

      (ok true)
    )
  )
)

;; READ-ONLY FUNCTIONS

;; Get loan details
(define-read-only (get-loan (loan-id uint))
  (map-get? loans { loan-id: loan-id })
)

;; Get user's loans
(define-read-only (get-user-loans (user principal))
  (map-get? user-loans { borrower: user })
)

;; Get asset price
(define-read-only (get-asset-price (asset (string-ascii 3)))
  (map-get? asset-prices { asset: asset })
)

;; Get protocol statistics
(define-read-only (get-protocol-stats)
  {
    total-value-locked: (var-get total-value-locked),
    total-loans: (- (var-get next-loan-id) u1),
    min-collateral-ratio: (var-get min-collateral-ratio),
    liquidation-threshold: (var-get liquidation-threshold),
    base-interest-rate: (var-get base-interest-rate),
    protocol-initialized: (var-get protocol-initialized),
  }
)

;; Get supported assets
(define-read-only (get-supported-assets)
  SUPPORTED_ASSETS
)

;; Calculate loan health (collateral ratio)
(define-read-only (get-loan-health (loan-id uint))
  (match (map-get? loans { loan-id: loan-id })
    loan-data (ok (calculate-collateral-ratio (get collateral-asset loan-data)
      (get collateral-amount loan-data) (get loan-amount loan-data)
    ))
    ERR_LOAN_NOT_FOUND
  )
)
