
;; title: ZoningVote
;; version: 1.0.0
;; summary: A voting system smart contract for zoning change approval
;; description: This contract allows authorized users to create zoning proposals,
;;              enables stakeholders to vote on them, and tracks voting results

;; traits
;;

;; token definitions
;;

;; constants
(define-constant CONTRACT-OWNER tx-sender)
(define-constant ERR-OWNER-ONLY (err u100))
(define-constant ERR-NOT-AUTHORIZED (err u101))
(define-constant ERR-PROPOSAL-NOT-FOUND (err u102))
(define-constant ERR-ALREADY-VOTED (err u103))
(define-constant ERR-VOTING-CLOSED (err u104))
(define-constant ERR-INVALID-PROPOSAL (err u105))
(define-constant ERR-PROPOSAL-ALREADY-EXISTS (err u106))

;; data vars
(define-data-var proposal-counter uint u0)
(define-data-var contract-admin principal CONTRACT-OWNER)

;; data maps
;; Map to store proposal details
(define-map proposals
    { proposal-id: uint }
    {
        title: (string-ascii 100),
        description: (string-ascii 500),
        creator: principal,
        yes-votes: uint,
        no-votes: uint,
        voting-end-block: uint,
        is-active: bool
    }
)

;; Map to track who has voted on which proposal
(define-map votes
    { proposal-id: uint, voter: principal }
    { vote: bool } ;; true for yes, false for no
)

;; Map to track authorized voters
(define-map authorized-voters
    { voter: principal }
    { is-authorized: bool }
)

;; public functions

;; Function to add an authorized voter (only admin)
(define-public (add-authorized-voter (voter principal))
    (begin
        (asserts! (is-eq tx-sender (var-get contract-admin)) ERR-OWNER-ONLY)
        (ok (map-set authorized-voters { voter: voter } { is-authorized: true }))
    )
)

;; Function to remove an authorized voter (only admin)
(define-public (remove-authorized-voter (voter principal))
    (begin
        (asserts! (is-eq tx-sender (var-get contract-admin)) ERR-OWNER-ONLY)
        (ok (map-set authorized-voters { voter: voter } { is-authorized: false }))
    )
)

;; Function to create a new zoning proposal (only authorized voters)
(define-public (create-proposal (title (string-ascii 100)) (description (string-ascii 500)) (voting-duration uint))
    (let
        (
            (proposal-id (+ (var-get proposal-counter) u1))
            (voting-end-block (+ block-height voting-duration))
        )
        ;; Check if caller is authorized
        (asserts! (default-to false (get is-authorized (map-get? authorized-voters { voter: tx-sender }))) ERR-NOT-AUTHORIZED)
        
        ;; Create the proposal
        (map-set proposals
            { proposal-id: proposal-id }
            {
                title: title,
                description: description,
                creator: tx-sender,
                yes-votes: u0,
                no-votes: u0,
                voting-end-block: voting-end-block,
                is-active: true
            }
        )
        
        ;; Increment proposal counter
        (var-set proposal-counter proposal-id)
        
        (ok proposal-id)
    )
)

;; Function to cast a vote on a proposal
(define-public (cast-vote (proposal-id uint) (vote bool))
    (let
        (
            (proposal (unwrap! (map-get? proposals { proposal-id: proposal-id }) ERR-PROPOSAL-NOT-FOUND))
            (existing-vote (map-get? votes { proposal-id: proposal-id, voter: tx-sender }))
        )
        ;; Check if caller is authorized
        (asserts! (default-to false (get is-authorized (map-get? authorized-voters { voter: tx-sender }))) ERR-NOT-AUTHORIZED)
        
        ;; Check if proposal exists and is active
        (asserts! (get is-active proposal) ERR-VOTING-CLOSED)
        
        ;; Check if voting period is still active
        (asserts! (<= block-height (get voting-end-block proposal)) ERR-VOTING-CLOSED)
        
        ;; Check if user hasn't voted already
        (asserts! (is-none existing-vote) ERR-ALREADY-VOTED)
        
        ;; Record the vote
        (map-set votes { proposal-id: proposal-id, voter: tx-sender } { vote: vote })
        
        ;; Update vote counts
        (if vote
            ;; Yes vote
            (map-set proposals
                { proposal-id: proposal-id }
                (merge proposal { yes-votes: (+ (get yes-votes proposal) u1) })
            )
            ;; No vote
            (map-set proposals
                { proposal-id: proposal-id }
                (merge proposal { no-votes: (+ (get no-votes proposal) u1) })
            )
        )
        
        (ok true)
    )
)

;; Function to close a proposal (only creator or admin)
(define-public (close-proposal (proposal-id uint))
    (let
        (
            (proposal (unwrap! (map-get? proposals { proposal-id: proposal-id }) ERR-PROPOSAL-NOT-FOUND))
        )
        ;; Check if caller is creator or admin
        (asserts! (or (is-eq tx-sender (get creator proposal)) (is-eq tx-sender (var-get contract-admin))) ERR-NOT-AUTHORIZED)
        
        ;; Close the proposal
        (ok (map-set proposals
            { proposal-id: proposal-id }
            (merge proposal { is-active: false })
        ))
    )
)

;; read only functions

;; Function to get proposal details
(define-read-only (get-proposal (proposal-id uint))
    (map-get? proposals { proposal-id: proposal-id })
)

;; Function to check if a user has voted on a proposal
(define-read-only (has-voted (proposal-id uint) (voter principal))
    (is-some (map-get? votes { proposal-id: proposal-id, voter: voter }))
)

;; Function to get a user's vote on a proposal
(define-read-only (get-vote (proposal-id uint) (voter principal))
    (map-get? votes { proposal-id: proposal-id, voter: voter })
)

;; Function to check if a user is authorized to vote
(define-read-only (is-authorized-voter (voter principal))
    (default-to false (get is-authorized (map-get? authorized-voters { voter: voter })))
)

;; Function to get current proposal counter
(define-read-only (get-proposal-counter)
    (var-get proposal-counter)
)

;; Function to get proposal results
(define-read-only (get-proposal-results (proposal-id uint))
    (match (map-get? proposals { proposal-id: proposal-id })
        proposal (ok {
            proposal-id: proposal-id,
            title: (get title proposal),
            yes-votes: (get yes-votes proposal),
            no-votes: (get no-votes proposal),
            total-votes: (+ (get yes-votes proposal) (get no-votes proposal)),
            is-active: (get is-active proposal),
            voting-end-block: (get voting-end-block proposal),
            passed: (> (get yes-votes proposal) (get no-votes proposal))
        })
        ERR-PROPOSAL-NOT-FOUND
    )
)

;; Function to get contract admin
(define-read-only (get-contract-admin)
    (var-get contract-admin)
)

;; private functions

;; Initialize contract with the deployer as first authorized voter
(map-set authorized-voters { voter: CONTRACT-OWNER } { is-authorized: true })
