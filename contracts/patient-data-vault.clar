;; title: patient-data-vault
;; version: 1.0.0
;; summary: Manages encrypted patient medical records with granular access controls
;; description: Handles consent management for data sharing between providers, maintains audit trails
;;              for all data access, and provides emergency override mechanisms for critical care scenarios.

;; Constants
(define-constant CONTRACT_OWNER tx-sender)
(define-constant ERR_UNAUTHORIZED (err u100))
(define-constant ERR_NOT_FOUND (err u101))
(define-constant ERR_ALREADY_EXISTS (err u102))
(define-constant ERR_INVALID_ACCESS (err u103))
(define-constant ERR_EXPIRED_ACCESS (err u104))
(define-constant ERR_INVALID_PARAMS (err u105))

;; Access level constants
(define-constant ACCESS_LEVEL_NONE u0)
(define-constant ACCESS_LEVEL_READ u1)
(define-constant ACCESS_LEVEL_WRITE u2)
(define-constant ACCESS_LEVEL_FULL u3)
(define-constant ACCESS_LEVEL_EMERGENCY u4)

;; Data Variables
(define-data-var total-patients uint u0)
(define-data-var total-records uint u0)
(define-data-var total-access-events uint u0)
(define-data-var emergency-authority principal CONTRACT_OWNER)

;; Data Maps

;; Patient profiles
(define-map patients
  principal
  {
    registered-at: uint,
    record-hash: (buff 32),
    active: bool,
    emergency-contact: (optional principal)
  }
)

;; Medical records
(define-map medical-records
  uint
  {
    patient: principal,
    record-hash: (buff 32),
    record-type: (string-ascii 50),
    created-at: uint,
    updated-at: uint,
    encrypted: bool
  }
)

;; Access permissions
(define-map access-permissions
  { patient: principal, provider: principal }
  {
    access-level: uint,
    granted-at: uint,
    expires-at: uint,
    active: bool,
    granted-by: principal
  }
)

;; Audit logs
(define-map audit-logs
  uint
  {
    patient: principal,
    accessor: principal,
    record-id: uint,
    action: (string-ascii 50),
    timestamp: uint,
    access-level: uint,
    emergency: bool
  }
)

;; Emergency access requests
(define-map emergency-access
  { patient: principal, responder: principal }
  {
    requested-at: uint,
    approved: bool,
    approved-by: principal,
    expires-at: uint,
    reason: (string-ascii 200)
  }
)

;; Provider registry
(define-map providers
  principal
  {
    registered-at: uint,
    verified: bool,
    specialty: (string-ascii 100),
    active: bool
  }
)

;; Public Functions

;; Register a new patient
(define-public (register-patient (record-hash (buff 32)) (emergency-contact (optional principal)))
  (let
    (
      (patient tx-sender)
    )
    (asserts! (is-none (map-get? patients patient)) ERR_ALREADY_EXISTS)
    (map-set patients patient {
      registered-at: burn-block-height,
      record-hash: record-hash,
      active: true,
      emergency-contact: emergency-contact
    })
    (var-set total-patients (+ (var-get total-patients) u1))
    (ok true)
  )
)

;; Register a healthcare provider
(define-public (register-provider (specialty (string-ascii 100)))
  (let
    (
      (provider tx-sender)
    )
    (asserts! (is-none (map-get? providers provider)) ERR_ALREADY_EXISTS)
    (map-set providers provider {
      registered-at: burn-block-height,
      verified: false,
      specialty: specialty,
      active: true
    })
    (ok true)
  )
)

;; Add a medical record
(define-public (add-medical-record (record-hash (buff 32)) (record-type (string-ascii 50)))
  (let
    (
      (patient tx-sender)
      (record-id (+ (var-get total-records) u1))
    )
    (asserts! (is-some (map-get? patients patient)) ERR_NOT_FOUND)
    (map-set medical-records record-id {
      patient: patient,
      record-hash: record-hash,
      record-type: record-type,
      created-at: burn-block-height,
      updated-at: burn-block-height,
      encrypted: true
    })
    (var-set total-records record-id)
    (unwrap-panic (log-access-event patient tx-sender record-id "CREATE" ACCESS_LEVEL_FULL false))
    (ok record-id)
  )
)

;; Grant access to a provider
(define-public (grant-access (provider principal) (access-level uint) (duration uint))
  (let
    (
      (patient tx-sender)
      (expires-at (+ burn-block-height duration))
    )
    (asserts! (is-some (map-get? patients patient)) ERR_NOT_FOUND)
    (asserts! (is-some (map-get? providers provider)) ERR_NOT_FOUND)
    (asserts! (<= access-level ACCESS_LEVEL_FULL) ERR_INVALID_PARAMS)
    (map-set access-permissions { patient: patient, provider: provider } {
      access-level: access-level,
      granted-at: burn-block-height,
      expires-at: expires-at,
      active: true,
      granted-by: patient
    })
    (ok true)
  )
)

;; Revoke access from a provider
(define-public (revoke-access (provider principal))
  (let
    (
      (patient tx-sender)
      (permission (map-get? access-permissions { patient: patient, provider: provider }))
    )
    (asserts! (is-some permission) ERR_NOT_FOUND)
    (map-set access-permissions { patient: patient, provider: provider }
      (merge (unwrap-panic permission) { active: false })
    )
    (ok true)
  )
)

;; Access a medical record (for providers)
(define-public (access-record (patient principal) (record-id uint))
  (let
    (
      (provider tx-sender)
      (record (map-get? medical-records record-id))
      (permission (map-get? access-permissions { patient: patient, provider: provider }))
    )
    (asserts! (is-some record) ERR_NOT_FOUND)
    (asserts! (is-eq (get patient (unwrap-panic record)) patient) ERR_INVALID_ACCESS)
    (asserts! (is-some permission) ERR_UNAUTHORIZED)
    (let
      (
        (perm-data (unwrap-panic permission))
      )
      (asserts! (get active perm-data) ERR_INVALID_ACCESS)
      (asserts! (< burn-block-height (get expires-at perm-data)) ERR_EXPIRED_ACCESS)
      (asserts! (>= (get access-level perm-data) ACCESS_LEVEL_READ) ERR_UNAUTHORIZED)
      (unwrap-panic (log-access-event patient provider record-id "ACCESS" (get access-level perm-data) false))
      (ok (get record-hash (unwrap-panic record)))
    )
  )
)

;; Update medical record
(define-public (update-record (record-id uint) (new-record-hash (buff 32)))
  (let
    (
      (record (map-get? medical-records record-id))
    )
    (asserts! (is-some record) ERR_NOT_FOUND)
    (let
      (
        (record-data (unwrap-panic record))
        (patient (get patient record-data))
      )
      (asserts! (or 
        (is-eq tx-sender patient)
        (try! (check-write-access patient tx-sender))
      ) ERR_UNAUTHORIZED)
      (map-set medical-records record-id
        (merge record-data {
          record-hash: new-record-hash,
          updated-at: burn-block-height
        })
      )
      (unwrap-panic (log-access-event patient tx-sender record-id "UPDATE" ACCESS_LEVEL_WRITE false))
      (ok true)
    )
  )
)

;; Request emergency access
(define-public (request-emergency-access (patient principal) (reason (string-ascii 200)))
  (let
    (
      (responder tx-sender)
    )
    (asserts! (is-some (map-get? patients patient)) ERR_NOT_FOUND)
    (map-set emergency-access { patient: patient, responder: responder } {
      requested-at: burn-block-height,
      approved: false,
      approved-by: CONTRACT_OWNER,
      expires-at: (+ burn-block-height u144),
      reason: reason
    })
    (ok true)
  )
)

;; Approve emergency access (by emergency authority)
(define-public (approve-emergency-access (patient principal) (responder principal))
  (let
    (
      (request (map-get? emergency-access { patient: patient, responder: responder }))
    )
    (asserts! (is-eq tx-sender (var-get emergency-authority)) ERR_UNAUTHORIZED)
    (asserts! (is-some request) ERR_NOT_FOUND)
    (map-set emergency-access { patient: patient, responder: responder }
      (merge (unwrap-panic request) {
        approved: true,
        approved-by: tx-sender
      })
    )
    (ok true)
  )
)

;; Access record with emergency override
(define-public (emergency-access-record (patient principal) (record-id uint))
  (let
    (
      (responder tx-sender)
      (emergency-perm (map-get? emergency-access { patient: patient, responder: responder }))
      (record (map-get? medical-records record-id))
    )
    (asserts! (is-some emergency-perm) ERR_UNAUTHORIZED)
    (asserts! (is-some record) ERR_NOT_FOUND)
    (let
      (
        (perm-data (unwrap-panic emergency-perm))
        (record-data (unwrap-panic record))
      )
      (asserts! (get approved perm-data) ERR_UNAUTHORIZED)
      (asserts! (< burn-block-height (get expires-at perm-data)) ERR_EXPIRED_ACCESS)
      (asserts! (is-eq (get patient record-data) patient) ERR_INVALID_ACCESS)
      (unwrap-panic (log-access-event patient responder record-id "EMERGENCY_ACCESS" ACCESS_LEVEL_EMERGENCY true))
      (ok (get record-hash record-data))
    )
  )
)

;; Read-only Functions

;; Get patient profile
(define-read-only (get-patient (patient principal))
  (ok (map-get? patients patient))
)

;; Get medical record
(define-read-only (get-record (record-id uint))
  (ok (map-get? medical-records record-id))
)

;; Get access permission
(define-read-only (get-access-permission (patient principal) (provider principal))
  (ok (map-get? access-permissions { patient: patient, provider: provider }))
)

;; Get audit log entry
(define-read-only (get-audit-log (log-id uint))
  (ok (map-get? audit-logs log-id))
)

;; Get provider info
(define-read-only (get-provider (provider principal))
  (ok (map-get? providers provider))
)

;; Get emergency access request
(define-read-only (get-emergency-request (patient principal) (responder principal))
  (ok (map-get? emergency-access { patient: patient, responder: responder }))
)

;; Get total statistics
(define-read-only (get-statistics)
  (ok {
    total-patients: (var-get total-patients),
    total-records: (var-get total-records),
    total-access-events: (var-get total-access-events)
  })
)

;; Private Functions

;; Check if provider has write access
(define-private (check-write-access (patient principal) (provider principal))
  (let
    (
      (permission (map-get? access-permissions { patient: patient, provider: provider }))
    )
    (match permission
      perm-data
        (if (and 
              (get active perm-data)
              (< burn-block-height (get expires-at perm-data))
              (>= (get access-level perm-data) ACCESS_LEVEL_WRITE)
            )
            (ok true)
            ERR_UNAUTHORIZED
        )
      ERR_NOT_FOUND
    )
  )
)

;; Log access event
(define-private (log-access-event (patient principal) (accessor principal) (record-id uint) (action (string-ascii 50)) (access-level uint) (emergency bool))
  (let
    (
      (log-id (+ (var-get total-access-events) u1))
    )
    (map-set audit-logs log-id {
      patient: patient,
      accessor: accessor,
      record-id: record-id,
      action: action,
      timestamp: burn-block-height,
      access-level: access-level,
      emergency: emergency
    })
    (var-set total-access-events log-id)
    (ok log-id)
  )
)

