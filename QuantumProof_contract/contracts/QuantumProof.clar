;; title: QuantumProof
;; version: 1.0.0
;; summary: Next-generation security protocol tracking quantum-proof algorithm adoption
;; description: Tracks quantum-proof algorithm adoption, post-classical encryption migration,
;;              and cryptographic infrastructure future-proofing metrics on the Stacks blockchain.

;; ==================== CONSTANTS ====================

;; Error codes
(define-constant ERR-NOT-AUTHORIZED (err u100))
(define-constant ERR-ALREADY-REGISTERED (err u101))
(define-constant ERR-NOT-FOUND (err u102))
(define-constant ERR-INVALID-STATUS (err u103))
(define-constant ERR-INVALID-ALGORITHM (err u104))
(define-constant ERR-INVALID-SCORE (err u105))
(define-constant ERR-MIGRATION-IN-PROGRESS (err u106))
(define-constant ERR-NO-MIGRATION-ACTIVE (err u107))

;; Algorithm types (quantum-resistant algorithms)
(define-constant ALGORITHM-CRYSTALS-KYBER u1)
(define-constant ALGORITHM-CRYSTALS-DILITHIUM u2)
(define-constant ALGORITHM-FALCON u3)
(define-constant ALGORITHM-SPHINCS-PLUS u4)
(define-constant ALGORITHM-BIKE u5)
(define-constant ALGORITHM-CLASSIC-MCELIECE u6)

;; Migration status constants
(define-constant STATUS-NOT-STARTED u0)
(define-constant STATUS-PLANNING u1)
(define-constant STATUS-IN-PROGRESS u2)
(define-constant STATUS-TESTING u3)
(define-constant STATUS-COMPLETED u4)

;; Maximum readiness score
(define-constant MAX-READINESS-SCORE u100)

;; ==================== DATA VARIABLES ====================

;; Contract administrator
(define-data-var contract-admin principal tx-sender)

;; Global statistics
(define-data-var total-organizations uint u0)
(define-data-var total-migrations-completed uint u0)
(define-data-var total-algorithms-registered uint u0)

;; ==================== DATA MAPS ====================

;; Organization registry - tracks organizations adopting quantum-proof protocols
(define-map organizations
    principal
    {
        name: (string-ascii 64),
        registered-at: uint,
        readiness-score: uint,
        algorithms-adopted: uint,
        migration-status: uint,
        last-updated: uint
    }
)

;; Algorithm adoption tracking per organization
(define-map algorithm-adoption
    { org: principal, algorithm-id: uint }
    {
        adopted: bool,
        adopted-at: uint,
        implementation-details: (string-ascii 256)
    }
)

;; Migration records - detailed tracking of encryption migrations
(define-map migration-records
    { org: principal, migration-id: uint }
    {
        from-algorithm: (string-ascii 64),
        to-algorithm-id: uint,
        started-at: uint,
        completed-at: uint,
        status: uint,
        notes: (string-ascii 256)
    }
)

;; Organization migration counter
(define-map org-migration-count principal uint)

;; Infrastructure assessment scores
(define-map infrastructure-scores
    principal
    {
        hardware-readiness: uint,
        software-readiness: uint,
        personnel-readiness: uint,
        overall-score: uint,
        assessed-at: uint
    }
)

;; Algorithm metadata registry
(define-map algorithm-registry
    uint
    {
        name: (string-ascii 32),
        category: (string-ascii 32),
        security-level: uint,
        nist-approved: bool
    }
)

;; ==================== PRIVATE FUNCTIONS ====================

;; Check if caller is admin
(define-private (is-admin)
    (is-eq tx-sender (var-get contract-admin))
)

;; Validate algorithm ID
(define-private (is-valid-algorithm (algorithm-id uint))
    (and (>= algorithm-id u1) (<= algorithm-id u6))
)

;; Validate migration status
(define-private (is-valid-status (status uint))
    (<= status STATUS-COMPLETED)
)

;; Calculate overall readiness score from components
(define-private (calculate-overall-score (hardware uint) (software uint) (personnel uint))
    (/ (+ (+ hardware software) personnel) u3)
)

;; ==================== PUBLIC FUNCTIONS ====================

;; Initialize algorithm registry (admin only)
(define-public (initialize-algorithms)
    (begin
        (asserts! (is-admin) ERR-NOT-AUTHORIZED)
        (map-set algorithm-registry ALGORITHM-CRYSTALS-KYBER
            { name: "CRYSTALS-Kyber", category: "Key Encapsulation", security-level: u5, nist-approved: true })
        (map-set algorithm-registry ALGORITHM-CRYSTALS-DILITHIUM
            { name: "CRYSTALS-Dilithium", category: "Digital Signature", security-level: u5, nist-approved: true })
        (map-set algorithm-registry ALGORITHM-FALCON
            { name: "FALCON", category: "Digital Signature", security-level: u5, nist-approved: true })
        (map-set algorithm-registry ALGORITHM-SPHINCS-PLUS
            { name: "SPHINCS+", category: "Digital Signature", security-level: u5, nist-approved: true })
        (map-set algorithm-registry ALGORITHM-BIKE
            { name: "BIKE", category: "Key Encapsulation", security-level: u4, nist-approved: false })
        (map-set algorithm-registry ALGORITHM-CLASSIC-MCELIECE
            { name: "Classic McEliece", category: "Key Encapsulation", security-level: u5, nist-approved: false })
        (var-set total-algorithms-registered u6)
        (ok true)
    )
)

;; Register a new organization
(define-public (register-organization (name (string-ascii 64)))
    (let
        (
            (caller tx-sender)
            (current-block stacks-block-height)
        )
        (asserts! (is-none (map-get? organizations caller)) ERR-ALREADY-REGISTERED)
        (map-set organizations caller
            {
                name: name,
                registered-at: current-block,
                readiness-score: u0,
                algorithms-adopted: u0,
                migration-status: STATUS-NOT-STARTED,
                last-updated: current-block
            }
        )
        (map-set org-migration-count caller u0)
        (var-set total-organizations (+ (var-get total-organizations) u1))
        (ok true)
    )
)

;; Adopt a quantum-proof algorithm
(define-public (adopt-algorithm (algorithm-id uint) (implementation-details (string-ascii 256)))
    (let
        (
            (caller tx-sender)
            (current-block stacks-block-height)
            (org-data (unwrap! (map-get? organizations caller) ERR-NOT-FOUND))
        )
        (asserts! (is-valid-algorithm algorithm-id) ERR-INVALID-ALGORITHM)
        (asserts! (is-none (map-get? algorithm-adoption { org: caller, algorithm-id: algorithm-id })) ERR-ALREADY-REGISTERED)

        (map-set algorithm-adoption { org: caller, algorithm-id: algorithm-id }
            {
                adopted: true,
                adopted-at: current-block,
                implementation-details: implementation-details
            }
        )

        ;; Update organization's algorithm count
        (map-set organizations caller
            (merge org-data {
                algorithms-adopted: (+ (get algorithms-adopted org-data) u1),
                last-updated: current-block
            })
        )
        (ok true)
    )
)

;; Start a migration process
(define-public (start-migration
    (from-algorithm (string-ascii 64))
    (to-algorithm-id uint)
    (notes (string-ascii 256)))
    (let
        (
            (caller tx-sender)
            (current-block stacks-block-height)
            (org-data (unwrap! (map-get? organizations caller) ERR-NOT-FOUND))
            (current-migration-count (default-to u0 (map-get? org-migration-count caller)))
            (new-migration-id (+ current-migration-count u1))
        )
        (asserts! (is-valid-algorithm to-algorithm-id) ERR-INVALID-ALGORITHM)
        (asserts! (not (is-eq (get migration-status org-data) STATUS-IN-PROGRESS)) ERR-MIGRATION-IN-PROGRESS)

        (map-set migration-records { org: caller, migration-id: new-migration-id }
            {
                from-algorithm: from-algorithm,
                to-algorithm-id: to-algorithm-id,
                started-at: current-block,
                completed-at: u0,
                status: STATUS-IN-PROGRESS,
                notes: notes
            }
        )

        (map-set org-migration-count caller new-migration-id)

        (map-set organizations caller
            (merge org-data {
                migration-status: STATUS-IN-PROGRESS,
                last-updated: current-block
            })
        )
        (ok new-migration-id)
    )
)

;; Update migration status
(define-public (update-migration-status (migration-id uint) (new-status uint) (notes (string-ascii 256)))
    (let
        (
            (caller tx-sender)
            (current-block stacks-block-height)
            (migration-data (unwrap! (map-get? migration-records { org: caller, migration-id: migration-id }) ERR-NOT-FOUND))
            (org-data (unwrap! (map-get? organizations caller) ERR-NOT-FOUND))
        )
        (asserts! (is-valid-status new-status) ERR-INVALID-STATUS)

        (map-set migration-records { org: caller, migration-id: migration-id }
            (merge migration-data {
                status: new-status,
                completed-at: (if (is-eq new-status STATUS-COMPLETED) current-block (get completed-at migration-data)),
                notes: notes
            })
        )

        ;; Update organization status and global counter if completed
        (map-set organizations caller
            (merge org-data {
                migration-status: new-status,
                last-updated: current-block
            })
        )

        (if (is-eq new-status STATUS-COMPLETED)
            (var-set total-migrations-completed (+ (var-get total-migrations-completed) u1))
            true
        )
        (ok true)
    )
)

;; Submit infrastructure assessment
(define-public (submit-infrastructure-assessment
    (hardware-readiness uint)
    (software-readiness uint)
    (personnel-readiness uint))
    (let
        (
            (caller tx-sender)
            (current-block stacks-block-height)
            (org-data (unwrap! (map-get? organizations caller) ERR-NOT-FOUND))
            (overall (calculate-overall-score hardware-readiness software-readiness personnel-readiness))
        )
        (asserts! (<= hardware-readiness MAX-READINESS-SCORE) ERR-INVALID-SCORE)
        (asserts! (<= software-readiness MAX-READINESS-SCORE) ERR-INVALID-SCORE)
        (asserts! (<= personnel-readiness MAX-READINESS-SCORE) ERR-INVALID-SCORE)

        (map-set infrastructure-scores caller
            {
                hardware-readiness: hardware-readiness,
                software-readiness: software-readiness,
                personnel-readiness: personnel-readiness,
                overall-score: overall,
                assessed-at: current-block
            }
        )

        ;; Update organization readiness score
        (map-set organizations caller
            (merge org-data {
                readiness-score: overall,
                last-updated: current-block
            })
        )
        (ok overall)
    )
)

;; Transfer admin rights (admin only)
(define-public (transfer-admin (new-admin principal))
    (begin
        (asserts! (is-admin) ERR-NOT-AUTHORIZED)
        (var-set contract-admin new-admin)
        (ok true)
    )
)

;; ==================== READ-ONLY FUNCTIONS ====================

;; Get organization details
(define-read-only (get-organization (org principal))
    (map-get? organizations org)
)

;; Get algorithm adoption status for an organization
(define-read-only (get-algorithm-adoption (org principal) (algorithm-id uint))
    (map-get? algorithm-adoption { org: org, algorithm-id: algorithm-id })
)

;; Get migration record
(define-read-only (get-migration-record (org principal) (migration-id uint))
    (map-get? migration-records { org: org, migration-id: migration-id })
)

;; Get infrastructure scores for an organization
(define-read-only (get-infrastructure-scores (org principal))
    (map-get? infrastructure-scores org)
)

;; Get algorithm details
(define-read-only (get-algorithm-info (algorithm-id uint))
    (map-get? algorithm-registry algorithm-id)
)

;; Get global statistics
(define-read-only (get-global-stats)
    {
        total-organizations: (var-get total-organizations),
        total-migrations-completed: (var-get total-migrations-completed),
        total-algorithms-registered: (var-get total-algorithms-registered)
    }
)

;; Get organization's migration count
(define-read-only (get-org-migration-count (org principal))
    (default-to u0 (map-get? org-migration-count org))
)

;; Check if organization has adopted specific algorithm
(define-read-only (has-adopted-algorithm (org principal) (algorithm-id uint))
    (match (map-get? algorithm-adoption { org: org, algorithm-id: algorithm-id })
        adoption (get adopted adoption)
        false
    )
)

;; Get current admin
(define-read-only (get-admin)
    (var-get contract-admin)
)

;; Get organization readiness score
(define-read-only (get-readiness-score (org principal))
    (match (map-get? organizations org)
        org-data (some (get readiness-score org-data))
        none
    )
)
