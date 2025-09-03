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