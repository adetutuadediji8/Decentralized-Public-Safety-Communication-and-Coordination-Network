;; Multi-Agency Incident Coordination Contract
;; Facilitates communication between police, fire, and medical services

;; Constants
(define-constant CONTRACT-OWNER tx-sender)
(define-constant ERR-NOT-AUTHORIZED (err u200))
(define-constant ERR-INCIDENT-NOT-FOUND (err u201))
(define-constant ERR-AGENCY-NOT-PARTICIPATING (err u202))
(define-constant ERR-INVALID-STATUS (err u203))
(define-constant ERR-DUPLICATE-INCIDENT (err u204))

;; Data Variables
(define-data-var next-incident-id uint u1)

;; Data Maps
(define-map joint-incidents
  { incident-id: uint }
  {
    participating-agencies: (list 10 uint),
    lead-agency: uint,
    severity: uint,
    location: (string-ascii 100),
    description: (string-ascii 500),
    status: uint,
    created-at: uint,
    updated-at: uint,
    coordinator: principal
  }
)

(define-map agency-assignments
  { incident-id: uint, agency-id: uint }
  {
    role: (string-ascii 50),
    resources-committed: uint,
    status: uint,
    assigned-at: uint
  }
)

(define-map incident-communications
  { incident-id: uint, message-id: uint }
  {
    sender-agency: uint,
    message: (string-ascii 500),
    priority: uint,
    timestamp: uint,
    acknowledged-by: (list 10 uint)
  }
)

(define-map incident-updates
  { incident-id: uint, update-id: uint }
  {
    updating-agency: uint,
    update-type: uint,
    description: (string-ascii 300),
    timestamp: uint
  }
)

;; Create joint incident
(define-public (create-joint-incident (participating-agencies (list 10 uint)) (lead-agency uint) (severity uint) (location (string-ascii 100)) (description (string-ascii 500)))
  (let ((incident-id (var-get next-incident-id)))
    (asserts! (is-eq tx-sender CONTRACT-OWNER) ERR-NOT-AUTHORIZED)
    (asserts! (is-none (map-get? joint-incidents { incident-id: incident-id })) ERR-DUPLICATE-INCIDENT)

    (map-set joint-incidents
      { incident-id: incident-id }
      {
        participating-agencies: participating-agencies,
        lead-agency: lead-agency,
        severity: severity,
        location: location,
        description: description,
        status: u1,
        created-at: block-height,
        updated-at: block-height,
        coordinator: tx-sender
      }
    )

    (var-set next-incident-id (+ incident-id u1))
    (ok incident-id)
  )
)

;; Assign agency role in incident
(define-public (assign-agency-role (incident-id uint) (agency-id uint) (role (string-ascii 50)) (resources-committed uint))
  (let ((incident (unwrap! (map-get? joint-incidents { incident-id: incident-id }) ERR-INCIDENT-NOT-FOUND)))
    (asserts! (is-eq tx-sender CONTRACT-OWNER) ERR-NOT-AUTHORIZED)
    (asserts! (is-some (index-of (get participating-agencies incident) agency-id)) ERR-AGENCY-NOT-PARTICIPATING)

    (map-set agency-assignments
      { incident-id: incident-id, agency-id: agency-id }
      {
        role: role,
        resources-committed: resources-committed,
        status: u1,
        assigned-at: block-height
      }
    )
    (ok true)
  )
)

;; Send communication between agencies
(define-public (send-agency-communication (incident-id uint) (sender-agency uint) (message (string-ascii 500)) (priority uint))
  (let
    (
      (incident (unwrap! (map-get? joint-incidents { incident-id: incident-id }) ERR-INCIDENT-NOT-FOUND))
      (message-id (+ (* incident-id u1000) block-height))
    )
    (asserts! (is-eq tx-sender CONTRACT-OWNER) ERR-NOT-AUTHORIZED)
    (asserts! (is-some (index-of (get participating-agencies incident) sender-agency)) ERR-AGENCY-NOT-PARTICIPATING)

    (map-set incident-communications
      { incident-id: incident-id, message-id: message-id }
      {
        sender-agency: sender-agency,
        message: message,
        priority: priority,
        timestamp: block-height,
        acknowledged-by: (list)
      }
    )
    (ok message-id)
  )
)

;; Acknowledge communication
(define-public (acknowledge-communication (incident-id uint) (message-id uint) (agency-id uint))
  (let ((comm (unwrap! (map-get? incident-communications { incident-id: incident-id, message-id: message-id }) ERR-INCIDENT-NOT-FOUND)))
    (asserts! (is-eq tx-sender CONTRACT-OWNER) ERR-NOT-AUTHORIZED)

    (map-set incident-communications
      { incident-id: incident-id, message-id: message-id }
      (merge comm { acknowledged-by: (unwrap-panic (as-max-len? (append (get acknowledged-by comm) agency-id) u10)) })
    )
    (ok true)
  )
)

;; Update incident status
(define-public (update-incident-status (incident-id uint) (new-status uint) (update-description (string-ascii 300)))
  (let
    (
      (incident (unwrap! (map-get? joint-incidents { incident-id: incident-id }) ERR-INCIDENT-NOT-FOUND))
      (update-id (+ (* incident-id u100) block-height))
    )
    (asserts! (is-eq tx-sender CONTRACT-OWNER) ERR-NOT-AUTHORIZED)
    (asserts! (and (>= new-status u1) (<= new-status u5)) ERR-INVALID-STATUS)

    (map-set joint-incidents
      { incident-id: incident-id }
      (merge incident { status: new-status, updated-at: block-height })
    )

    (map-set incident-updates
      { incident-id: incident-id, update-id: update-id }
      {
        updating-agency: (get lead-agency incident),
        update-type: u1,
        description: update-description,
        timestamp: block-height
      }
    )
    (ok true)
  )
)

;; Transfer incident leadership
(define-public (transfer-incident-leadership (incident-id uint) (new-lead-agency uint))
  (let ((incident (unwrap! (map-get? joint-incidents { incident-id: incident-id }) ERR-INCIDENT-NOT-FOUND)))
    (asserts! (is-eq tx-sender CONTRACT-OWNER) ERR-NOT-AUTHORIZED)
    (asserts! (is-some (index-of (get participating-agencies incident) new-lead-agency)) ERR-AGENCY-NOT-PARTICIPATING)

    (map-set joint-incidents
      { incident-id: incident-id }
      (merge incident { lead-agency: new-lead-agency, updated-at: block-height })
    )
    (ok true)
  )
)

;; Add agency to incident
(define-public (add-agency-to-incident (incident-id uint) (agency-id uint))
  (let ((incident (unwrap! (map-get? joint-incidents { incident-id: incident-id }) ERR-INCIDENT-NOT-FOUND)))
    (asserts! (is-eq tx-sender CONTRACT-OWNER) ERR-NOT-AUTHORIZED)
    (asserts! (is-none (index-of (get participating-agencies incident) agency-id)) ERR-AGENCY-NOT-PARTICIPATING)

    (map-set joint-incidents
      { incident-id: incident-id }
      (merge incident {
        participating-agencies: (unwrap-panic (as-max-len? (append (get participating-agencies incident) agency-id) u10)),
        updated-at: block-height
      })
    )
    (ok true)
  )
)

;; Read-only functions
(define-read-only (get-joint-incident (incident-id uint))
  (map-get? joint-incidents { incident-id: incident-id })
)

(define-read-only (get-agency-assignment (incident-id uint) (agency-id uint))
  (map-get? agency-assignments { incident-id: incident-id, agency-id: agency-id })
)

(define-read-only (get-incident-communication (incident-id uint) (message-id uint))
  (map-get? incident-communications { incident-id: incident-id, message-id: message-id })
)

(define-read-only (get-incident-update (incident-id uint) (update-id uint))
  (map-get? incident-updates { incident-id: incident-id, update-id: update-id })
)

(define-read-only (get-incident-status (incident-id uint))
  (match (map-get? joint-incidents { incident-id: incident-id })
    incident (some (get status incident))
    none
  )
)
