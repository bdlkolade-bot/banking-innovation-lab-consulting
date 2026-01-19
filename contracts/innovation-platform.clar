(define-map ideation-sessions
  { session-id: uint }
  {
    facilitator: principal,
    bank-principal: principal,
    created-at: uint,
    participant-count: uint,
    status: (string-ascii 20),
    title: (string-ascii 100)
  }
)

(define-map prototype-projects
  { project-id: uint }
  {
    session-id: uint,
    project-name: (string-ascii 100),
    owner-principal: principal,
    status: (string-ascii 20),
    progress-percentage: uint,
    estimated-completion: uint
  }
)

(define-map pilot-programs
  { pilot-id: uint }
  {
    project-id: uint,
    pilot-start: uint,
    pilot-duration-weeks: uint,
    success-metrics: (string-ascii 200),
    status: (string-ascii 20),
    participants: uint
  }
)

(define-map scaling-strategies
  { strategy-id: uint }
  {
    pilot-id: uint,
    strategy-type: (string-ascii 50),
    target-rollout: uint,
    risk-factors: (string-ascii 200),
    timeline-weeks: uint,
    approved: bool
  }
)

(define-map bank-innovation-records
  { bank-principal: principal }
  {
    total-sessions: uint,
    total-prototypes: uint,
    successful-pilots: uint,
    scaled-initiatives: uint
  }
)

(define-constant SESSION-STATUS-ACTIVE "active")
(define-constant SESSION-STATUS-COMPLETED "completed")
(define-constant PROJECT-STATUS-IDEATION "ideation")
(define-constant PROJECT-STATUS-DEVELOPMENT "development")
(define-constant PROJECT-STATUS-READY "ready")
(define-constant PILOT-STATUS-PLANNING "planning")
(define-constant PILOT-STATUS-RUNNING "running")
(define-constant PILOT-STATUS-COMPLETE "complete")
(define-constant SCALE-STATUS-APPROVED "approved")
(define-constant SCALE-STATUS-PENDING "pending")

(define-public (create-ideation-session
  (session-id uint)
  (facilitator principal)
  (bank-principal principal)
  (participant-count uint)
  (title (string-ascii 100))
)
  (begin
    (map-set ideation-sessions
      { session-id: session-id }
      {
        facilitator: facilitator,
        bank-principal: bank-principal,
        created-at: u0,
        participant-count: participant-count,
        status: SESSION-STATUS-ACTIVE,
        title: title
      }
    )
    (ok true)
  )
)

(define-public (create-prototype-project
  (project-id uint)
  (session-id uint)
  (project-name (string-ascii 100))
  (owner-principal principal)
  (estimated-completion uint)
)
  (begin
    (map-set prototype-projects
      { project-id: project-id }
      {
        session-id: session-id,
        project-name: project-name,
        owner-principal: owner-principal,
        status: PROJECT-STATUS-IDEATION,
        progress-percentage: u0,
        estimated-completion: estimated-completion
      }
    )
    (ok true)
  )
)

(define-public (update-prototype-progress
  (project-id uint)
  (new-status (string-ascii 20))
  (progress-percentage uint)
)
  (let ((current-project (map-get? prototype-projects { project-id: project-id })))
    (match current-project
      project (begin
        (map-set prototype-projects
          { project-id: project-id }
          (merge project {
            status: new-status,
            progress-percentage: progress-percentage
          })
        )
        (ok true)
      )
      (err u404)
    )
  )
)

(define-public (launch-pilot-program
  (pilot-id uint)
  (project-id uint)
  (pilot-duration-weeks uint)
  (success-metrics (string-ascii 200))
  (participants uint)
)
  (begin
    (map-set pilot-programs
      { pilot-id: pilot-id }
      {
        project-id: project-id,
        pilot-start: u0,
        pilot-duration-weeks: pilot-duration-weeks,
        success-metrics: success-metrics,
        status: PILOT-STATUS-PLANNING,
        participants: participants
      }
    )
    (ok true)
  )
)

(define-public (complete-pilot-program (pilot-id uint))
  (let ((current-pilot (map-get? pilot-programs { pilot-id: pilot-id })))
    (match current-pilot
      pilot (begin
        (map-set pilot-programs
          { pilot-id: pilot-id }
          (merge pilot {
            status: PILOT-STATUS-COMPLETE
          })
        )
        (ok true)
      )
      (err u404)
    )
  )
)

(define-public (propose-scaling-strategy
  (strategy-id uint)
  (pilot-id uint)
  (strategy-type (string-ascii 50))
  (target-rollout uint)
  (risk-factors (string-ascii 200))
  (timeline-weeks uint)
)
  (begin
    (map-set scaling-strategies
      { strategy-id: strategy-id }
      {
        pilot-id: pilot-id,
        strategy-type: strategy-type,
        target-rollout: target-rollout,
        risk-factors: risk-factors,
        timeline-weeks: timeline-weeks,
        approved: false
      }
    )
    (ok true)
  )
)

(define-public (approve-scaling-strategy (strategy-id uint))
  (let ((current-strategy (map-get? scaling-strategies { strategy-id: strategy-id })))
    (match current-strategy
      strategy (begin
        (map-set scaling-strategies
          { strategy-id: strategy-id }
          (merge strategy {
            approved: true
          })
        )
        (ok true)
      )
      (err u404)
    )
  )
)

(define-public (record-bank-innovation
  (bank-principal principal)
  (total-sessions uint)
  (total-prototypes uint)
  (successful-pilots uint)
  (scaled-initiatives uint)
)
  (begin
    (map-set bank-innovation-records
      { bank-principal: bank-principal }
      {
        total-sessions: total-sessions,
        total-prototypes: total-prototypes,
        successful-pilots: successful-pilots,
        scaled-initiatives: scaled-initiatives
      }
    )
    (ok true)
  )
)

(define-read-only (get-ideation-session (session-id uint))
  (map-get? ideation-sessions { session-id: session-id })
)

(define-read-only (get-prototype-project (project-id uint))
  (map-get? prototype-projects { project-id: project-id })
)

(define-read-only (get-pilot-program (pilot-id uint))
  (map-get? pilot-programs { pilot-id: pilot-id })
)

(define-read-only (get-scaling-strategy (strategy-id uint))
  (map-get? scaling-strategies { strategy-id: strategy-id })
)

(define-read-only (get-bank-innovation-record (bank-principal principal))
  (map-get? bank-innovation-records { bank-principal: bank-principal })
)

