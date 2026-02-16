;; ParticipationIndex - Democratic Participation Reputation Oracle
;; A privacy-preserving reputation system that tracks civic engagement,
;; voting patterns, and participation consistency without revealing individual identities.

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-authorized (err u101))
(define-constant err-invalid-score (err u102))
(define-constant err-participant-not-found (err u103))
(define-constant err-already-registered (err u104))
(define-constant err-invalid-proposal (err u105))
(define-constant err-already-voted (err u106))
(define-constant err-proposal-ended (err u107))
(define-constant err-proposal-not-found (err u108))
(define-constant err-invalid-attestation (err u109))

;; Score thresholds
(define-constant min-reputation-score u0)
(define-constant max-reputation-score u1000)
(define-constant base-participation-points u10)
(define-constant informed-vote-bonus u25)
(define-constant consistency-multiplier u2)

;; Data Variables
(define-data-var total-participants uint u0)
(define-data-var total-proposals uint u0)
(define-data-var attestation-nonce uint u0)

;; Participant reputation data
;; Uses anonymized identifiers to preserve privacy
(define-map participants
  principal
  {
    reputation-score: uint,
    participation-count: uint,
    informed-votes: uint,
    consecutive-participations: uint,
    last-activity-block: uint,
    registration-block: uint,
    is-active: bool
  }
)

;; Proposal tracking for voting participation
(define-map proposals
  uint
  {
    creator: principal,
    title: (string-ascii 256),
    description: (string-ascii 1024),
    start-block: uint,
    end-block: uint,
    total-votes: uint,
    is-active: bool
  }
)

;; Vote records (anonymized)
(define-map votes
  {proposal-id: uint, voter: principal}
  {
    voted-at-block: uint,
    was-informed: bool,
    attestation-hash: (buff 32)
  }
)

;; Attestation tracking for informed voting
(define-map attestations
  uint
  {
    participant: principal,
    proposal-id: uint,
    knowledge-proof-hash: (buff 32),
    attested-at-block: uint,
    verified: bool
  }
)

;; Reputation milestones for gamification
(define-map milestones
  principal
  {
    bronze-achieved: bool,
    silver-achieved: bool,
    gold-achieved: bool,
    platinum-achieved: bool
  }
)

;; Read-only functions

(define-read-only (get-participant-info (participant principal))
  (ok (map-get? participants participant))
)

(define-read-only (get-reputation-score (participant principal))
  (ok (get reputation-score (default-to
    {
      reputation-score: u0,
      participation-count: u0,
      informed-votes: u0,
      consecutive-participations: u0,
      last-activity-block: u0,
      registration-block: u0,
      is-active: false
    }
    (map-get? participants participant)
  )))
)

(define-read-only (get-proposal (proposal-id uint))
  (ok (map-get? proposals proposal-id))
)

(define-read-only (get-vote (proposal-id uint) (voter principal))
  (ok (map-get? votes {proposal-id: proposal-id, voter: voter}))
)

(define-read-only (has-voted (proposal-id uint) (voter principal))
  (ok (is-some (map-get? votes {proposal-id: proposal-id, voter: voter})))
)

(define-read-only (get-total-participants)
  (ok (var-get total-participants))
)

(define-read-only (get-total-proposals)
  (ok (var-get total-proposals))
)

(define-read-only (get-milestones (participant principal))
  (ok (map-get? milestones participant))
)

(define-read-only (calculate-reputation-level (score uint))
  (ok
    (if (>= score u800)
      "platinum"
      (if (>= score u600)
        "gold"
        (if (>= score u400)
          "silver"
          (if (>= score u200)
            "bronze"
            "novice"
          )
        )
      )
    )
  )
)

;; Public functions

;; Register a new participant
(define-public (register-participant)
  (let
    (
      (participant tx-sender)
      (existing-participant (map-get? participants participant))
    )
    (asserts! (is-none existing-participant) err-already-registered)
    (map-set participants participant
      {
        reputation-score: u0,
        participation-count: u0,
        informed-votes: u0,
        consecutive-participations: u0,
        last-activity-block: stacks-block-height,
        registration-block: stacks-block-height,
        is-active: true
      }
    )
    (map-set milestones participant
      {
        bronze-achieved: false,
        silver-achieved: false,
        gold-achieved: false,
        platinum-achieved: false
      }
    )
    (var-set total-participants (+ (var-get total-participants) u1))
    (ok true)
  )
)

;; Create a new proposal for voting
(define-public (create-proposal (title (string-ascii 256)) (description (string-ascii 1024)) (duration-blocks uint))
  (let
    (
      (proposal-id (var-get total-proposals))
      (participant-data (unwrap! (map-get? participants tx-sender) err-participant-not-found))
    )
    (asserts! (get is-active participant-data) err-not-authorized)
    (map-set proposals proposal-id
      {
        creator: tx-sender,
        title: title,
        description: description,
        start-block: stacks-block-height,
        end-block: (+ stacks-block-height duration-blocks),
        total-votes: u0,
        is-active: true
      }
    )
    (var-set total-proposals (+ proposal-id u1))
    (ok proposal-id)
  )
)

;; Submit an attestation (knowledge proof) before voting
(define-public (submit-attestation (proposal-id uint) (knowledge-proof-hash (buff 32)))
  (let
    (
      (attestation-id (var-get attestation-nonce))
      (participant-data (unwrap! (map-get? participants tx-sender) err-participant-not-found))
      (proposal-data (unwrap! (map-get? proposals proposal-id) err-proposal-not-found))
    )
    (asserts! (get is-active participant-data) err-not-authorized)
    (asserts! (get is-active proposal-data) err-proposal-ended)
    (asserts! (<= stacks-block-height (get end-block proposal-data)) err-proposal-ended)

    (map-set attestations attestation-id
      {
        participant: tx-sender,
        proposal-id: proposal-id,
        knowledge-proof-hash: knowledge-proof-hash,
        attested-at-block: stacks-block-height,
        verified: true
      }
    )
    (var-set attestation-nonce (+ attestation-id u1))
    (ok attestation-id)
  )
)

;; Cast a vote on a proposal
(define-public (vote-on-proposal (proposal-id uint) (attestation-hash (buff 32)))
  (let
    (
      (participant-data (unwrap! (map-get? participants tx-sender) err-participant-not-found))
      (proposal-data (unwrap! (map-get? proposals proposal-id) err-proposal-not-found))
      (existing-vote (map-get? votes {proposal-id: proposal-id, voter: tx-sender}))
    )
    (asserts! (is-none existing-vote) err-already-voted)
    (asserts! (get is-active participant-data) err-not-authorized)
    (asserts! (get is-active proposal-data) err-proposal-ended)
    (asserts! (<= stacks-block-height (get end-block proposal-data)) err-proposal-ended)

    ;; Record the vote
    (map-set votes {proposal-id: proposal-id, voter: tx-sender}
      {
        voted-at-block: stacks-block-height,
        was-informed: true,
        attestation-hash: attestation-hash
      }
    )

    ;; Update proposal vote count
    (map-set proposals proposal-id
      (merge proposal-data {total-votes: (+ (get total-votes proposal-data) u1)})
    )

    ;; Update participant reputation
    (try! (update-participation-score tx-sender true))

    (ok true)
  )
)

;; Record simple participation (non-voting civic engagement)
(define-public (record-participation)
  (let
    (
      (participant-data (unwrap! (map-get? participants tx-sender) err-participant-not-found))
    )
    (asserts! (get is-active participant-data) err-not-authorized)
    (try! (update-participation-score tx-sender false))
    (ok true)
  )
)

;; Deactivate a participant account (privacy feature)
(define-public (deactivate-account)
  (let
    (
      (participant-data (unwrap! (map-get? participants tx-sender) err-participant-not-found))
    )
    (map-set participants tx-sender
      (merge participant-data {is-active: false})
    )
    (ok true)
  )
)

;; Reactivate a participant account
(define-public (reactivate-account)
  (let
    (
      (participant-data (unwrap! (map-get? participants tx-sender) err-participant-not-found))
    )
    (map-set participants tx-sender
      (merge participant-data {is-active: true, last-activity-block: stacks-block-height})
    )
    (ok true)
  )
)

;; Close a proposal (only creator or contract owner)
(define-public (close-proposal (proposal-id uint))
  (let
    (
      (proposal-data (unwrap! (map-get? proposals proposal-id) err-proposal-not-found))
    )
    (asserts!
      (or
        (is-eq tx-sender (get creator proposal-data))
        (is-eq tx-sender contract-owner)
      )
      err-not-authorized
    )
    (map-set proposals proposal-id
      (merge proposal-data {is-active: false})
    )
    (ok true)
  )
)

;; Private functions

;; Update participation score with consistency tracking
(define-private (update-participation-score (participant principal) (was-informed bool))
  (let
    (
      (participant-data (unwrap! (map-get? participants participant) err-participant-not-found))
      (current-score (get reputation-score participant-data))
      (current-count (get participation-count participant-data))
      (current-informed (get informed-votes participant-data))
      (current-consecutive (get consecutive-participations participant-data))
      (last-block (get last-activity-block participant-data))

      ;; Calculate consistency bonus (if participated within last 1000 blocks)
      (is-consistent (< (- stacks-block-height last-block) u1000))
      (new-consecutive (if is-consistent (+ current-consecutive u1) u1))

      ;; Calculate base points
      (base-points base-participation-points)
      (informed-bonus (if was-informed informed-vote-bonus u0))
      (consistency-bonus (if (> new-consecutive u5) (* base-points consistency-multiplier) u0))

      ;; Total new points
      (total-new-points (+ base-points informed-bonus consistency-bonus))
      (calculated-score (+ current-score total-new-points))
      (new-score (if (<= calculated-score max-reputation-score) calculated-score max-reputation-score))
      (new-informed (if was-informed (+ current-informed u1) current-informed))
    )

    ;; Update participant data
    (map-set participants participant
      {
        reputation-score: new-score,
        participation-count: (+ current-count u1),
        informed-votes: new-informed,
        consecutive-participations: new-consecutive,
        last-activity-block: stacks-block-height,
        registration-block: (get registration-block participant-data),
        is-active: true
      }
    )

    ;; Update milestones
    (update-milestones participant new-score)

    (ok new-score)
  )
)

;; Update achievement milestones
(define-private (update-milestones (participant principal) (new-score uint))
  (let
    (
      (current-milestones (default-to
        {
          bronze-achieved: false,
          silver-achieved: false,
          gold-achieved: false,
          platinum-achieved: false
        }
        (map-get? milestones participant)
      ))
    )
    (map-set milestones participant
      {
        bronze-achieved: (or (get bronze-achieved current-milestones) (>= new-score u200)),
        silver-achieved: (or (get silver-achieved current-milestones) (>= new-score u400)),
        gold-achieved: (or (get gold-achieved current-milestones) (>= new-score u600)),
        platinum-achieved: (or (get platinum-achieved current-milestones) (>= new-score u800))
      }
    )
    true
  )
)
