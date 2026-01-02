;; ChainProof - Decentralized Identity & Reputation System
;; A Bitcoin-secured identity platform on Stacks

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-found (err u101))
(define-constant err-already-exists (err u102))
(define-constant err-unauthorized (err u103))
(define-constant err-invalid-proof (err u104))

;; Data Variables
(define-data-var platform-fee uint u1000000) ;; 1 STX in microSTX

;; Data Maps
(define-map identities 
  principal 
  {
    username: (string-ascii 50),
    bio: (string-utf8 280),
    avatar-url: (string-ascii 256),
    created-at: uint,
    verified: bool,
    reputation-score: uint
  }
)

(define-map proofs
  { owner: principal, proof-id: uint }
  {
    proof-type: (string-ascii 50),
    proof-data: (string-utf8 500),
    verified-by: (optional principal),
    created-at: uint,
    verified: bool
  }
)

(define-map proof-counter principal uint)

(define-map verifiers principal bool)

(define-map social-connections
  { from: principal, to: principal }
  {
    connected-at: uint,
    connection-type: (string-ascii 20)
  }
)

;; Read-only functions
(define-read-only (get-identity (user principal))
  (map-get? identities user)
)

(define-read-only (get-proof (owner principal) (proof-id uint))
  (map-get? proofs { owner: owner, proof-id: proof-id })
)

(define-read-only (get-proof-count (user principal))
  (default-to u0 (map-get? proof-counter user))
)

(define-read-only (is-verifier (user principal))
  (default-to false (map-get? verifiers user))
)

(define-read-only (get-connection (from principal) (to principal))
  (map-get? social-connections { from: from, to: to })
)

(define-read-only (get-platform-fee)
  (var-get platform-fee)
)

;; Public functions
(define-public (create-identity (username (string-ascii 50)) (bio (string-utf8 280)) (avatar-url (string-ascii 256)))
  (let ((caller tx-sender))
    (asserts! (is-none (map-get? identities caller)) err-already-exists)
    (ok (map-set identities caller {
      username: username,
      bio: bio,
      avatar-url: avatar-url,
      created-at: block-height,
      verified: false,
      reputation-score: u0
    }))
  )
)

(define-public (update-identity (username (string-ascii 50)) (bio (string-utf8 280)) (avatar-url (string-ascii 256)))
  (let ((caller tx-sender)
        (existing-identity (unwrap! (map-get? identities caller) err-not-found)))
    (ok (map-set identities caller (merge existing-identity {
      username: username,
      bio: bio,
      avatar-url: avatar-url
    })))
  )
)

(define-public (submit-proof (proof-type (string-ascii 50)) (proof-data (string-utf8 500)))
  (let (
    (caller tx-sender)
    (current-count (get-proof-count caller))
    (new-proof-id (+ current-count u1))
  )
    (asserts! (is-some (map-get? identities caller)) err-not-found)
    (map-set proofs 
      { owner: caller, proof-id: new-proof-id }
      {
        proof-type: proof-type,
        proof-data: proof-data,
        verified-by: none,
        created-at: block-height,
        verified: false
      }
    )
    (map-set proof-counter caller new-proof-id)
    (ok new-proof-id)
  )
)

(define-public (verify-proof (owner principal) (proof-id uint))
  (let (
    (caller tx-sender)
    (proof (unwrap! (map-get? proofs { owner: owner, proof-id: proof-id }) err-not-found))
    (identity (unwrap! (map-get? identities owner) err-not-found))
  )
    (asserts! (is-verifier caller) err-unauthorized)
    (asserts! (not (get verified proof)) err-invalid-proof)
    (map-set proofs 
      { owner: owner, proof-id: proof-id }
      (merge proof {
        verified: true,
        verified-by: (some caller)
      })
    )
    (map-set identities owner 
      (merge identity {
        reputation-score: (+ (get reputation-score identity) u10)
      })
    )
    (ok true)
  )
)

(define-public (connect (to principal) (connection-type (string-ascii 20)))
  (let ((caller tx-sender))
    (asserts! (is-some (map-get? identities caller)) err-not-found)
    (asserts! (is-some (map-get? identities to)) err-not-found)
    (asserts! (not (is-eq caller to)) err-unauthorized)
    (ok (map-set social-connections
      { from: caller, to: to }
      {
        connected-at: block-height,
        connection-type: connection-type
      }
    ))
  )
)

(define-public (disconnect (to principal))
  (let ((caller tx-sender))
    (ok (map-delete social-connections { from: caller, to: to }))
  )
)

;; Admin functions
(define-public (add-verifier (verifier principal))
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (ok (map-set verifiers verifier true))
  )
)

(define-public (remove-verifier (verifier principal))
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (ok (map-delete verifiers verifier))
  )
)

(define-public (set-platform-fee (new-fee uint))
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (ok (var-set platform-fee new-fee))
  )
)

(define-public (verify-identity (user principal))
  (let ((identity (unwrap! (map-get? identities user) err-not-found)))
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (ok (map-set identities user (merge identity { verified: true })))
  )
)