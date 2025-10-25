;; Freelancer Escrow Service Protocol
;; Manages project contracts, milestone payments, and dispute resolution

;; Error codes
(define-constant ERR-NOT-AUTHORIZED (err u400))
(define-constant ERR-CONTRACT-EXISTS (err u401))
(define-constant ERR-CONTRACT-NOT-FOUND (err u402))
(define-constant ERR-INSUFFICIENT-ESCROW (err u403))
(define-constant ERR-CONTRACT-TERMINATED (err u404))
(define-constant ERR-INVALID-DELIVERABLE (err u405))
(define-constant ERR-ALREADY-REVIEWED (err u406))

;; Data structures
(define-map project-contracts
    { contract-id: uint, client: principal }
    {
        total-budget: uint,
        milestone-payment: uint,
        project-start: uint,
        project-deadline: uint,
        contract-active: bool
    }
)

(define-map work-deliverables
    { deliverable-id: uint, contract-id: uint }
    {
        work-value: uint,
        deliverable-notes: (string-ascii 256),
        approval-status: (string-ascii 20),
        reviewed: bool,
        contract-id: uint
    }
)

;; Storage variables
(define-data-var next-contract-id uint u1)
(define-data-var next-deliverable-id uint u1)
(define-data-var platform-moderator principal tx-sender)
(define-data-var total-escrow-held uint u0)
(define-data-var total-payments-released uint u0)

;; Administrative functions
(define-public (set-platform-moderator (new-moderator principal))
    (begin
        (asserts! (is-eq tx-sender (var-get platform-moderator)) ERR-NOT-AUTHORIZED)
        (ok (var-set platform-moderator new-moderator))
    )
)

;; Contract management functions
(define-public (create-project-contract (total-budget uint) (milestone-payment uint) (project-timeline uint))
    (let
        (
            (contract-id (var-get next-contract-id))
            (project-start block-height)
            (project-deadline (+ block-height project-timeline))
        )
        (asserts! (> total-budget u0) (err u407))
        (asserts! (> milestone-payment u0) (err u408))
        (asserts! (> project-timeline u0) (err u409))
        
        (map-insert project-contracts
            { contract-id: contract-id, client: tx-sender }
            {
                total-budget: total-budget,
                milestone-payment: milestone-payment,
                project-start: project-start,
                project-deadline: project-deadline,
                contract-active: true
            }
        )
        
        (var-set next-contract-id (+ contract-id u1))
        (ok contract-id)
    )
)

(define-public (fund-escrow (contract-id uint))
    (let
        (
            (contract (unwrap! (get-contract contract-id) ERR-CONTRACT-NOT-FOUND))
            (escrow-amount (get milestone-payment contract))
        )
        (asserts! (unwrap! (is-contract-valid contract-id) ERR-CONTRACT-NOT-FOUND) ERR-CONTRACT-TERMINATED)
        (try! (stx-transfer? escrow-amount tx-sender (var-get platform-moderator)))
        (var-set total-escrow-held (+ (var-get total-escrow-held) escrow-amount))
        (ok true)
    )
)

;; Deliverable management functions
(define-public (submit-deliverable (contract-id uint) (work-value uint) (deliverable-notes (string-ascii 256)))
    (let
        (
            (deliverable-id (var-get next-deliverable-id))
            (contract (unwrap! (get-contract contract-id) ERR-CONTRACT-NOT-FOUND))
        )
        (asserts! (unwrap! (is-contract-valid contract-id) ERR-CONTRACT-NOT-FOUND) ERR-CONTRACT-TERMINATED)
        (asserts! (<= work-value (get total-budget contract)) ERR-INVALID-DELIVERABLE)
        
        (map-insert work-deliverables
            { deliverable-id: deliverable-id, contract-id: contract-id }
            {
                work-value: work-value,
                deliverable-notes: deliverable-notes,
                approval-status: "PENDING_REVIEW",
                reviewed: false,
                contract-id: contract-id
            }
        )
        
        (var-set next-deliverable-id (+ deliverable-id u1))
        (ok deliverable-id)
    )
)

(define-public (review-deliverable (deliverable-id uint) (contract-id uint) (approved bool))
    (let
        (
            (deliverable (unwrap! (get-deliverable deliverable-id) ERR-INVALID-DELIVERABLE))
            (client (unwrap! (get-client contract-id) ERR-CONTRACT-NOT-FOUND))
        )
        (asserts! (is-eq tx-sender (var-get platform-moderator)) ERR-NOT-AUTHORIZED)
        (asserts! (not (get reviewed deliverable)) ERR-ALREADY-REVIEWED)
        
        (if approved
            (begin
                (try! (stx-transfer? (get work-value deliverable) (var-get platform-moderator) client))
                (var-set total-payments-released (+ (var-get total-payments-released) (get work-value deliverable)))
                (map-set work-deliverables
                    { deliverable-id: deliverable-id, contract-id: contract-id }
                    (merge-deliverable deliverable { approval-status: "APPROVED", reviewed: true })
                )
                (ok true)
            )
            (begin
                (map-set work-deliverables
                    { deliverable-id: deliverable-id, contract-id: contract-id }
                    (merge-deliverable deliverable { approval-status: "REJECTED", reviewed: true })
                )
                (ok true)
            )
        )
    )
)

;; Read-only functions
(define-read-only (get-contract (contract-id uint))
    (map-get? project-contracts { contract-id: contract-id, client: tx-sender })
)

(define-read-only (get-deliverable (deliverable-id uint))
    (map-get? work-deliverables { deliverable-id: deliverable-id, contract-id: u0 })
)

(define-read-only (get-client (contract-id uint))
    (let ((contract-key { contract-id: contract-id, client: tx-sender }))
        (match (map-get? project-contracts contract-key)
            contract (ok tx-sender)
            ERR-CONTRACT-NOT-FOUND
        )
    )
)

(define-read-only (is-contract-valid (contract-id uint))
    (match (get-contract contract-id)
        contract (ok (and
            (get contract-active contract)
            (<= block-height (get project-deadline contract))
        ))
        ERR-CONTRACT-NOT-FOUND
    )
)

;; Helper functions
(define-private (merge-deliverable (deliverable-data {
        work-value: uint,
        deliverable-notes: (string-ascii 256),
        approval-status: (string-ascii 20),
        reviewed: bool,
        contract-id: uint
    }) 
    (updates {
        approval-status: (string-ascii 20),
        reviewed: bool
    }))
    {
        work-value: (get work-value deliverable-data),
        deliverable-notes: (get deliverable-notes deliverable-data),
        approval-status: (get approval-status updates),
        reviewed: (get reviewed updates),
        contract-id: (get contract-id deliverable-data)
    }
)