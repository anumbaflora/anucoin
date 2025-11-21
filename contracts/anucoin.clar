;; Anucoin fungible token smart contract
;;
;; This contract defines a basic fungible token called "Anucoin".
;; It uses Clarity's built-in fungible token primitives and exposes
;; convenience functions for minting, transferring, and querying balances.

(define-fungible-token anucoin)

;; --------------------
;; Constants & errors
;; --------------------

(define-constant ERR-OWNER-ALREADY-SET (err u100))
(define-constant ERR-OWNER-NOT-SET (err u101))
(define-constant ERR-UNAUTHORIZED (err u102))
(define-constant ERR-MINT-FAILED (err u103))
(define-constant ERR-TRANSFER-FAILED (err u104))

;; --------------------
;; Persistent state
;; --------------------

;; The owner is the only account allowed to mint new Anucoin tokens.
;;
;; It is stored as an optional principal so that the contract can be
;; deployed without knowing the owner up-front, and set later.

(define-data-var owner (optional principal) none)

;; Total supply of all minted tokens. This is updated whenever minting succeeds.
(define-data-var total-supply uint u0)

;; --------------------
;; Read-only helpers
;; --------------------

(define-read-only (get-owner)
  (ok (var-get owner)))

(define-read-only (get-total-supply)
  (ok (var-get total-supply)))

(define-read-only (get-balance (who principal))
  (ok (ft-get-balance anucoin who)))

;; --------------------
;; Owner management
;; --------------------

;; One-time owner initialization. Once set, the owner cannot be changed.
;; Common pattern is to call this once after deployment with the deployer's principal.

(define-public (set-owner (new-owner principal))
  (match (var-get owner)
    owner-principal
      ;; Owner already set
      ERR-OWNER-ALREADY-SET
    (begin
      (var-set owner (some new-owner))
      (ok new-owner))))

;; --------------------
;; Token operations
;; --------------------

;; Mint new tokens to a recipient. Only the owner may call this.

(define-public (mint (amount uint) (recipient principal))
  (match (var-get owner)
    owner-principal
      (if (is-eq owner-principal tx-sender)
          (begin
            (match (ft-mint? anucoin amount recipient)
              minted-amount
                (begin
                  (var-set total-supply (+ (var-get total-supply) amount))
                  (ok minted-amount))
              ;; If mint failed for any reason, surface a contract error
              mint-error
                ERR-MINT-FAILED))
          ERR-UNAUTHORIZED)
    ERR-OWNER-NOT-SET))

;; Transfer tokens from the caller (tx-sender) to the recipient.

(define-public (transfer (amount uint) (recipient principal))
  (match (ft-transfer? anucoin amount tx-sender recipient none)
    transferred-amount
      (ok transferred-amount)
    transfer-error
      ERR-TRANSFER-FAILED))
