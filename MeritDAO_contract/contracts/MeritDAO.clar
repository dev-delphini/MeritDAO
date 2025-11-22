;; title: MeritDAO
;; version: 1.0.0
;; summary: Excellence recognition protocol enabling peer-driven voting for professional achievements
;; description: A decentralized system for recognizing professional achievements through peer voting,
;;              with tokenized recognition and reputation accumulation mechanics.

;; traits
;;

;; token definitions
;; Merit tokens are awarded for recognized achievements
(define-fungible-token merit-token)

;; constants
;;
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-member (err u101))
(define-constant err-already-member (err u102))
(define-constant err-proposal-not-found (err u103))
(define-constant err-already-voted (err u104))
(define-constant err-voting-closed (err u105))
(define-constant err-proposal-not-passed (err u106))
(define-constant err-already-executed (err u107))
(define-constant err-insufficient-votes (err u108))
(define-constant err-cannot-vote-own-proposal (err u109))

;; Voting parameters
(define-constant voting-period u1440) ;; ~10 days in blocks (assuming 10 min blocks)
(define-constant quorum-threshold u3) ;; Minimum votes needed
(define-constant approval-threshold u66) ;; 66% approval needed (out of 100)

;; data vars
;;
(define-data-var proposal-nonce uint u0)
(define-data-var total-members uint u0)

;; data maps
;;

;; Member registry with reputation scores
(define-map members
    principal
    {
        reputation: uint,
        joined-at: uint,
        total-votes-cast: uint,
        achievements-recognized: uint
    }
)

;; Achievement proposals
(define-map proposals
    uint ;; proposal-id
    {
        proposer: principal,
        nominee: principal,
        title: (string-ascii 100),
        description: (string-ascii 500),
        merit-amount: uint,
        votes-for: uint,
        votes-against: uint,
        created-at: uint,
        ends-at: uint,
        executed: bool,
        passed: bool
    }
)

;; Track who voted on what
(define-map votes
    { proposal-id: uint, voter: principal }
    { vote: bool } ;; true = for, false = against
)

;; public functions
;;

;; Register as a member
(define-public (register-member)
    (let
        (
            (caller tx-sender)
        )
        (asserts! (is-none (map-get? members caller)) err-already-member)
        (map-set members caller {
            reputation: u0,
            joined-at: stacks-block-height,
            total-votes-cast: u0,
            achievements-recognized: u0
        })
        (var-set total-members (+ (var-get total-members) u1))
        (ok true)
    )
)

;; Submit a proposal to recognize an achievement
(define-public (submit-achievement-proposal
    (nominee principal)
    (title (string-ascii 100))
    (description (string-ascii 500))
    (merit-amount uint))
    (let
        (
            (proposer tx-sender)
            (proposal-id (var-get proposal-nonce))
        )
        ;; Verify proposer is a member
        (asserts! (is-some (map-get? members proposer)) err-not-member)

        ;; Verify nominee is a member
        (asserts! (is-some (map-get? members nominee)) err-not-member)

        ;; Create proposal
        (map-set proposals proposal-id {
            proposer: proposer,
            nominee: nominee,
            title: title,
            description: description,
            merit-amount: merit-amount,
            votes-for: u0,
            votes-against: u0,
            created-at: stacks-block-height,
            ends-at: (+ stacks-block-height voting-period),
            executed: false,
            passed: false
        })

        (var-set proposal-nonce (+ proposal-id u1))
        (ok proposal-id)
    )
)

;; Vote on an achievement proposal
(define-public (vote-on-proposal (proposal-id uint) (vote-for bool))
    (let
        (
            (voter tx-sender)
            (proposal (unwrap! (map-get? proposals proposal-id) err-proposal-not-found))
            (member-data (unwrap! (map-get? members voter) err-not-member))
        )
        ;; Cannot vote on own proposal
        (asserts! (not (is-eq voter (get nominee proposal))) err-cannot-vote-own-proposal)

        ;; Check if already voted
        (asserts! (is-none (map-get? votes { proposal-id: proposal-id, voter: voter }))
            err-already-voted)

        ;; Check if voting is still open
        (asserts! (< stacks-block-height (get ends-at proposal)) err-voting-closed)

        ;; Record vote
        (map-set votes { proposal-id: proposal-id, voter: voter } { vote: vote-for })

        ;; Update proposal vote counts
        (map-set proposals proposal-id
            (merge proposal {
                votes-for: (if vote-for (+ (get votes-for proposal) u1) (get votes-for proposal)),
                votes-against: (if vote-for (get votes-against proposal) (+ (get votes-against proposal) u1))
            })
        )

        ;; Update voter stats
        (map-set members voter
            (merge member-data {
                total-votes-cast: (+ (get total-votes-cast member-data) u1)
            })
        )

        (ok true)
    )
)

;; Execute a passed proposal (mint merit tokens and update reputation)
(define-public (execute-proposal (proposal-id uint))
    (let
        (
            (proposal (unwrap! (map-get? proposals proposal-id) err-proposal-not-found))
            (nominee (get nominee proposal))
            (nominee-data (unwrap! (map-get? members nominee) err-not-member))
            (total-votes (+ (get votes-for proposal) (get votes-against proposal)))
            (approval-percentage (if (> total-votes u0)
                (/ (* (get votes-for proposal) u100) total-votes)
                u0))
        )
        ;; Check if already executed
        (asserts! (not (get executed proposal)) err-already-executed)

        ;; Check if voting period has ended
        (asserts! (>= stacks-block-height (get ends-at proposal)) err-voting-closed)

        ;; Check if quorum met
        (asserts! (>= total-votes quorum-threshold) err-insufficient-votes)

        ;; Check if proposal passed
        (asserts! (>= approval-percentage approval-threshold) err-proposal-not-passed)

        ;; Mark as executed and passed
        (map-set proposals proposal-id
            (merge proposal {
                executed: true,
                passed: true
            })
        )

        ;; Mint merit tokens to nominee
        (try! (ft-mint? merit-token (get merit-amount proposal) nominee))

        ;; Update nominee reputation
        (map-set members nominee
            (merge nominee-data {
                reputation: (+ (get reputation nominee-data) (get merit-amount proposal)),
                achievements-recognized: (+ (get achievements-recognized nominee-data) u1)
            })
        )

        (ok true)
    )
)

;; Transfer merit tokens
(define-public (transfer (amount uint) (sender principal) (recipient principal))
    (begin
        (asserts! (is-eq tx-sender sender) err-owner-only)
        (ft-transfer? merit-token amount sender recipient)
    )
)

;; read only functions
;;

;; Get member information
(define-read-only (get-member (member principal))
    (map-get? members member)
)

;; Get proposal details
(define-read-only (get-proposal (proposal-id uint))
    (map-get? proposals proposal-id)
)

;; Get vote for a specific voter and proposal
(define-read-only (get-vote (proposal-id uint) (voter principal))
    (map-get? votes { proposal-id: proposal-id, voter: voter })
)

;; Get merit token balance
(define-read-only (get-merit-balance (account principal))
    (ok (ft-get-balance merit-token account))
)

;; Get total merit tokens in circulation
(define-read-only (get-total-merit-supply)
    (ok (ft-get-supply merit-token))
)

;; Get total number of members
(define-read-only (get-total-members)
    (ok (var-get total-members))
)

;; Get current proposal nonce
(define-read-only (get-proposal-count)
    (ok (var-get proposal-nonce))
)

;; Check if proposal has passed (after voting ends)
(define-read-only (has-proposal-passed (proposal-id uint))
    (match (map-get? proposals proposal-id)
        proposal
        (let
            (
                (total-votes (+ (get votes-for proposal) (get votes-against proposal)))
                (approval-percentage (if (> total-votes u0)
                    (/ (* (get votes-for proposal) u100) total-votes)
                    u0))
            )
            (ok {
                passed: (and
                    (>= total-votes quorum-threshold)
                    (>= approval-percentage approval-threshold)
                    (>= stacks-block-height (get ends-at proposal))),
                votes-for: (get votes-for proposal),
                votes-against: (get votes-against proposal),
                approval-percentage: approval-percentage
            })
        )
        err-proposal-not-found
    )
)

;; Get proposal status
(define-read-only (get-proposal-status (proposal-id uint))
    (match (map-get? proposals proposal-id)
        proposal
        (ok {
            is-active: (< stacks-block-height (get ends-at proposal)),
            is-executed: (get executed proposal),
            is-passed: (get passed proposal),
            blocks-remaining: (if (< stacks-block-height (get ends-at proposal))
                (- (get ends-at proposal) stacks-block-height)
                u0)
        })
        err-proposal-not-found
    )
)

;; private functions
;;
