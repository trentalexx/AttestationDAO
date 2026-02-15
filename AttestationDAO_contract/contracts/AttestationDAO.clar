;; title: AttestationDAO
;; version: 1.0.0
;; summary: Professional capability endorsement platform using stake-weighted peer attestation
;; description: A decentralized platform for immutable reputation accreditation mechanics
;; where peers can endorse capabilities with stake-weighted voting power

;; traits
;;

;; token definitions
;;

;; constants
;;
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-found (err u101))
(define-constant err-already-exists (err u102))
(define-constant err-insufficient-stake (err u103))
(define-constant err-self-attestation (err u104))
(define-constant err-invalid-capability (err u105))
(define-constant err-unauthorized (err u106))
(define-constant err-invalid-amount (err u107))

;; Minimum stake required to participate (in microSTX)
(define-constant min-stake-amount u1000000) ;; 1 STX

;; data vars
;;
(define-data-var next-capability-id uint u1)
(define-data-var next-attestation-id uint u1)

;; data maps
;;

;; User stakes - tracks how much each user has staked
(define-map user-stakes
  principal
  uint
)

;; Capabilities registry - defines professional capabilities
(define-map capabilities
  uint ;; capability-id
  {
    name: (string-ascii 50),
    description: (string-utf8 256),
    creator: principal,
    created-at: uint
  }
)

;; Attestations - peer endorsements of capabilities
(define-map attestations
  uint ;; attestation-id
  {
    attester: principal,
    attestee: principal,
    capability-id: uint,
    stake-weight: uint,
    comment: (string-utf8 256),
    created-at: uint
  }
)

;; User capability scores - aggregated reputation scores
(define-map user-capability-scores
  { user: principal, capability-id: uint }
  {
    total-score: uint,
    attestation-count: uint
  }
)

;; Track attestations by attester and attestee
(define-map attestation-exists
  { attester: principal, attestee: principal, capability-id: uint }
  bool
)

;; public functions
;;

;; Stake tokens to gain voting power for attestations
(define-public (stake (amount uint))
  (let
    (
      (current-stake (default-to u0 (map-get? user-stakes tx-sender)))
    )
    (asserts! (> amount u0) err-invalid-amount)
    (try! (stx-transfer? amount tx-sender (as-contract tx-sender)))
    (map-set user-stakes tx-sender (+ current-stake amount))
    (ok true)
  )
)

;; Unstake tokens (withdraw stake)
(define-public (unstake (amount uint))
  (let
    (
      (current-stake (default-to u0 (map-get? user-stakes tx-sender)))
    )
    (asserts! (> amount u0) err-invalid-amount)
    (asserts! (>= current-stake amount) err-insufficient-stake)
    (try! (as-contract (stx-transfer? amount tx-sender (unwrap-panic (get-sender)))))
    (map-set user-stakes tx-sender (- current-stake amount))
    (ok true)
  )
)

;; Create a new capability category
(define-public (create-capability (name (string-ascii 50)) (description (string-utf8 256)))
  (let
    (
      (capability-id (var-get next-capability-id))
    )
    (map-set capabilities capability-id {
      name: name,
      description: description,
      creator: tx-sender,
      created-at: stacks-block-height
    })
    (var-set next-capability-id (+ capability-id u1))
    (ok capability-id)
  )
)

;; Attest to someone's capability (stake-weighted endorsement)
(define-public (attest-capability
    (attestee principal)
    (capability-id uint)
    (comment (string-utf8 256)))
  (let
    (
      (attester tx-sender)
      (attestation-id (var-get next-attestation-id))
      (stake-weight (default-to u0 (map-get? user-stakes attester)))
      (existing-score (default-to { total-score: u0, attestation-count: u0 }
                        (map-get? user-capability-scores { user: attestee, capability-id: capability-id })))
    )
    ;; Validations
    (asserts! (is-some (map-get? capabilities capability-id)) err-invalid-capability)
    (asserts! (>= stake-weight min-stake-amount) err-insufficient-stake)
    (asserts! (not (is-eq attester attestee)) err-self-attestation)
    (asserts! (is-none (map-get? attestation-exists { attester: attester, attestee: attestee, capability-id: capability-id }))
              err-already-exists)

    ;; Record attestation
    (map-set attestations attestation-id {
      attester: attester,
      attestee: attestee,
      capability-id: capability-id,
      stake-weight: stake-weight,
      comment: comment,
      created-at: stacks-block-height
    })

    ;; Mark attestation as existing
    (map-set attestation-exists
      { attester: attester, attestee: attestee, capability-id: capability-id }
      true)

    ;; Update user capability score
    (map-set user-capability-scores
      { user: attestee, capability-id: capability-id }
      {
        total-score: (+ (get total-score existing-score) stake-weight),
        attestation-count: (+ (get attestation-count existing-score) u1)
      })

    (var-set next-attestation-id (+ attestation-id u1))
    (ok attestation-id)
  )
)

;; read only functions
;;

;; Get user's current stake
(define-read-only (get-user-stake (user principal))
  (ok (default-to u0 (map-get? user-stakes user)))
)

;; Get capability details
(define-read-only (get-capability (capability-id uint))
  (ok (map-get? capabilities capability-id))
)

;; Get attestation details
(define-read-only (get-attestation (attestation-id uint))
  (ok (map-get? attestations attestation-id))
)

;; Get user's reputation score for a specific capability
(define-read-only (get-user-capability-score (user principal) (capability-id uint))
  (ok (map-get? user-capability-scores { user: user, capability-id: capability-id }))
)

;; Check if attestation exists between two users for a capability
(define-read-only (has-attested (attester principal) (attestee principal) (capability-id uint))
  (ok (default-to false (map-get? attestation-exists { attester: attester, attestee: attestee, capability-id: capability-id })))
)

;; Get current capability ID counter
(define-read-only (get-next-capability-id)
  (ok (var-get next-capability-id))
)

;; Get current attestation ID counter
(define-read-only (get-next-attestation-id)
  (ok (var-get next-attestation-id))
)

;; private functions
;;

;; Helper to get tx-sender for contract calls
(define-private (get-sender)
  (ok tx-sender)
)
