;; School Bus Video Surveillance Manager
;; Manages onboard cameras, incident footage review, and disciplinary coordination

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-found (err u101))
(define-constant err-already-exists (err u102))
(define-constant err-unauthorized (err u103))
(define-constant err-invalid-status (err u104))
(define-constant err-not-assigned (err u105))
(define-constant err-already-reviewed (err u106))
(define-constant err-invalid-severity (err u107))

;; Data Variables
(define-data-var bus-count uint u0)
(define-data-var incident-count uint u0)
(define-data-var investigation-count uint u0)
(define-data-var action-count uint u0)

;; Data Maps

;; Bus Registry
(define-map buses
    { bus-id: (string-ascii 50) }
    {
        bus-number: (string-ascii 50),
        camera-system: (string-utf8 200),
        installation-date: uint,
        active: bool,
        maintenance-due: uint,
        registered-by: principal
    }
)

;; Incident Records
(define-map incidents
    { incident-id: (string-ascii 50) }
    {
        bus-id: (string-ascii 50),
        incident-type: (string-ascii 100),
        severity: uint,
        occurred-at: uint,
        reported-at: uint,
        reported-by: principal,
        footage-ref: (string-utf8 500),
        status: (string-ascii 20),
        reviewer: (optional principal)
    }
)

;; Investigation Records
(define-map investigations
    { investigation-id: uint }
    {
        incident-id: (string-ascii 50),
        investigator: principal,
        findings: (string-utf8 1000),
        completed-at: uint,
        recommended-action: (string-utf8 500)
    }
)

;; Disciplinary Actions
(define-map disciplinary-actions
    { action-id: uint }
    {
        incident-id: (string-ascii 50),
        subject-id: (string-ascii 50),
        action-type: (string-ascii 100),
        action-details: (string-utf8 500),
        recorded-at: uint,
        recorded-by: principal,
        appealed: bool
    }
)

;; Bus incident counters
(define-map bus-incident-counters
    { bus-id: (string-ascii 50) }
    { incident-count: uint }
)

;; Reviewer assignments
(define-map reviewer-workload
    { reviewer: principal }
    { active-reviews: uint, completed-reviews: uint }
)

;; Read-only functions

(define-read-only (get-bus (bus-id (string-ascii 50)))
    (map-get? buses { bus-id: bus-id })
)

(define-read-only (get-incident (incident-id (string-ascii 50)))
    (map-get? incidents { incident-id: incident-id })
)

(define-read-only (get-investigation (investigation-id uint))
    (map-get? investigations { investigation-id: investigation-id })
)

(define-read-only (get-disciplinary-action (action-id uint))
    (map-get? disciplinary-actions { action-id: action-id })
)

(define-read-only (get-bus-incident-count (bus-id (string-ascii 50)))
    (default-to { incident-count: u0 }
        (map-get? bus-incident-counters { bus-id: bus-id }))
)

(define-read-only (get-reviewer-workload (reviewer principal))
    (default-to { active-reviews: u0, completed-reviews: u0 }
        (map-get? reviewer-workload { reviewer: reviewer }))
)

(define-read-only (get-bus-count)
    (var-get bus-count)
)

(define-read-only (get-incident-count)
    (var-get incident-count)
)

(define-read-only (get-investigation-count)
    (var-get investigation-count)
)

(define-read-only (get-action-count)
    (var-get action-count)
)

(define-read-only (is-bus-active (bus-id (string-ascii 50)))
    (match (get-bus bus-id)
        bus (get active bus)
        false
    )
)

(define-read-only (get-incident-status (incident-id (string-ascii 50)))
    (match (get-incident incident-id)
        incident (ok {
            status: (get status incident),
            has-reviewer: (is-some (get reviewer incident)),
            severity: (get severity incident)
        })
        err-not-found
    )
)

;; Public functions

;; Register a school bus with camera system
(define-public (register-bus
    (bus-id (string-ascii 50))
    (bus-number (string-ascii 50))
    (camera-system (string-utf8 200))
    (installation-date uint))
    (let
        (
            (existing-bus (get-bus bus-id))
        )
        (asserts! (is-eq tx-sender contract-owner) err-owner-only)
        (asserts! (is-none existing-bus) err-already-exists)
        
        (map-set buses
            { bus-id: bus-id }
            {
                bus-number: bus-number,
                camera-system: camera-system,
                installation-date: installation-date,
                active: true,
                maintenance-due: (+ block-height u8640),
                registered-by: tx-sender
            }
        )
        
        (var-set bus-count (+ (var-get bus-count) u1))
        (ok true)
    )
)

;; Report an incident captured on camera
(define-public (report-incident
    (incident-id (string-ascii 50))
    (bus-id (string-ascii 50))
    (incident-type (string-ascii 100))
    (severity uint)
    (occurred-at uint)
    (footage-ref (string-utf8 500)))
    (let
        (
            (bus (unwrap! (get-bus bus-id) err-not-found))
            (existing-incident (get-incident incident-id))
            (bus-incidents (get-bus-incident-count bus-id))
        )
        (asserts! (is-none existing-incident) err-already-exists)
        (asserts! (get active bus) err-invalid-status)
        (asserts! (and (>= severity u1) (<= severity u5)) err-invalid-severity)
        
        (map-set incidents
            { incident-id: incident-id }
            {
                bus-id: bus-id,
                incident-type: incident-type,
                severity: severity,
                occurred-at: occurred-at,
                reported-at: block-height,
                reported-by: tx-sender,
                footage-ref: footage-ref,
                status: "pending",
                reviewer: none
            }
        )
        
        (map-set bus-incident-counters
            { bus-id: bus-id }
            { incident-count: (+ (get incident-count bus-incidents) u1) }
        )
        
        (var-set incident-count (+ (var-get incident-count) u1))
        (ok true)
    )
)

;; Assign incident for review
(define-public (assign-review
    (incident-id (string-ascii 50))
    (reviewer principal))
    (let
        (
            (incident (unwrap! (get-incident incident-id) err-not-found))
            (workload (get-reviewer-workload reviewer))
        )
        (asserts! (is-eq tx-sender contract-owner) err-owner-only)
        (asserts! (is-eq (get status incident) "pending") err-invalid-status)
        (asserts! (is-none (get reviewer incident)) err-already-reviewed)
        
        (map-set incidents
            { incident-id: incident-id }
            (merge incident {
                status: "under-review",
                reviewer: (some reviewer)
            })
        )
        
        (map-set reviewer-workload
            { reviewer: reviewer }
            {
                active-reviews: (+ (get active-reviews workload) u1),
                completed-reviews: (get completed-reviews workload)
            }
        )
        
        (ok true)
    )
)

;; Record investigation findings
(define-public (record-investigation
    (incident-id (string-ascii 50))
    (findings (string-utf8 1000))
    (recommended-action (string-utf8 500)))
    (let
        (
            (incident (unwrap! (get-incident incident-id) err-not-found))
            (new-investigation-id (var-get investigation-count))
            (workload (get-reviewer-workload tx-sender))
        )
        (asserts! (is-eq (some tx-sender) (get reviewer incident)) err-unauthorized)
        (asserts! (is-eq (get status incident) "under-review") err-invalid-status)
        
        (map-set investigations
            { investigation-id: new-investigation-id }
            {
                incident-id: incident-id,
                investigator: tx-sender,
                findings: findings,
                completed-at: block-height,
                recommended-action: recommended-action
            }
        )
        
        (map-set incidents
            { incident-id: incident-id }
            (merge incident { status: "investigated" })
        )
        
        (map-set reviewer-workload
            { reviewer: tx-sender }
            {
                active-reviews: (if (> (get active-reviews workload) u0)
                    (- (get active-reviews workload) u1)
                    u0),
                completed-reviews: (+ (get completed-reviews workload) u1)
            }
        )
        
        (var-set investigation-count (+ (var-get investigation-count) u1))
        (ok true)
    )
)

;; Log disciplinary action
(define-public (log-disciplinary-action
    (incident-id (string-ascii 50))
    (subject-id (string-ascii 50))
    (action-type (string-ascii 100))
    (action-details (string-utf8 500)))
    (let
        (
            (incident (unwrap! (get-incident incident-id) err-not-found))
            (new-action-id (var-get action-count))
        )
        (asserts! (is-eq tx-sender contract-owner) err-owner-only)
        (asserts! (is-eq (get status incident) "investigated") err-invalid-status)
        
        (map-set disciplinary-actions
            { action-id: new-action-id }
            {
                incident-id: incident-id,
                subject-id: subject-id,
                action-type: action-type,
                action-details: action-details,
                recorded-at: block-height,
                recorded-by: tx-sender,
                appealed: false
            }
        )
        
        (map-set incidents
            { incident-id: incident-id }
            (merge incident { status: "action-taken" })
        )
        
        (var-set action-count (+ (var-get action-count) u1))
        (ok true)
    )
)

;; Update incident status
(define-public (update-incident-status
    (incident-id (string-ascii 50))
    (new-status (string-ascii 20)))
    (let
        (
            (incident (unwrap! (get-incident incident-id) err-not-found))
        )
        (asserts! (is-eq tx-sender contract-owner) err-owner-only)
        
        (map-set incidents
            { incident-id: incident-id }
            (merge incident { status: new-status })
        )
        
        (ok true)
    )
)

;; Mark action as appealed
(define-public (mark-action-appealed (action-id uint))
    (let
        (
            (action (unwrap! (get-disciplinary-action action-id) err-not-found))
        )
        (asserts! (is-eq tx-sender contract-owner) err-owner-only)
        
        (map-set disciplinary-actions
            { action-id: action-id }
            (merge action { appealed: true })
        )
        
        (ok true)
    )
)

;; Update bus status
(define-public (update-bus-status
    (bus-id (string-ascii 50))
    (active bool))
    (let
        (
            (bus (unwrap! (get-bus bus-id) err-not-found))
        )
        (asserts! (is-eq tx-sender contract-owner) err-owner-only)
        
        (map-set buses
            { bus-id: bus-id }
            (merge bus { active: active })
        )
        
        (ok true)
    )
)

;; Update bus maintenance schedule
(define-public (update-maintenance-due
    (bus-id (string-ascii 50))
    (new-maintenance-due uint))
    (let
        (
            (bus (unwrap! (get-bus bus-id) err-not-found))
        )
        (asserts! (is-eq tx-sender contract-owner) err-owner-only)
        
        (map-set buses
            { bus-id: bus-id }
            (merge bus { maintenance-due: new-maintenance-due })
        )
        
        (ok true)
    )
)

