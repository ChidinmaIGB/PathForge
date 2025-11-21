;; PathForge - A Bitcoin-native learning and certification platform on Stacks
;; This contract manages student records, course completion tracking, and credential issuance

(define-constant ACADEMY-DIRECTOR tx-sender)
(define-constant ERR-ACCESS-DENIED (err u401))
(define-constant ERR-INSUFFICIENT-MASTERY (err u402))
(define-constant ERR-INVALID-COURSE (err u403))
(define-constant ERR-CREDENTIAL-EXISTS (err u404))
(define-constant ERR-COURSE-CLOSED (err u405))

;; Data structures
(define-map students
  { student: principal }
  {
    mastery-rank: uint,
    knowledge-tokens: uint,
    credential-count: uint,
    courses-completed: uint,
    last-enrolled: uint
  }
)

(define-map courses
  { course-id: uint }
  {
    title: (string-ascii 50),
    certification-value: uint,
    difficulty-tier: uint,
    is-available: bool
  }
)

(define-map student-course-progress
  { student: principal, course-id: uint }
  {
    mastery-percentage: uint,
    certification-earned: bool,
    timestamp-completed: uint
  }
)

(define-data-var course-catalog-count uint u0)
(define-data-var total-certifications-issued uint u0)

;; Initialize a new student
(define-public (enroll-student)
  (let ((student-record (map-get? students { student: tx-sender })))
    (if (is-some student-record)
      (err u406) ;; Student already enrolled
      (ok (map-set students
        { student: tx-sender }
        {
          mastery-rank: u1,
          knowledge-tokens: u0,
          credential-count: u0,
          courses-completed: u0,
          last-enrolled: u0
        }
      ))
    )
  )
)

;; Create a new course (director only)
(define-public (create-course (title (string-ascii 50)) (certification-value uint) (difficulty-tier uint))
  (if (is-eq tx-sender ACADEMY-DIRECTOR)
    (let ((new-course-id (var-get course-catalog-count)))
      (map-set courses
        { course-id: new-course-id }
        {
          title: title,
          certification-value: certification-value,
          difficulty-tier: difficulty-tier,
          is-available: true
        }
      )
      (var-set course-catalog-count (+ new-course-id u1))
      (ok new-course-id)
    )
    ERR-ACCESS-DENIED
  )
)

;; Start working toward course
(define-public (begin-course (course-id uint))
  (let ((course-details (map-get? courses { course-id: course-id })))
    (if (is-none course-details)
      ERR-INVALID-COURSE
      (if (not (get is-available (unwrap! course-details ERR-INVALID-COURSE)))
        ERR-COURSE-CLOSED
        (ok (map-set student-course-progress
          { student: tx-sender, course-id: course-id }
          {
            mastery-percentage: u0,
            certification-earned: false,
            timestamp-completed: u0
          }
        ))
      )
    )
  )
)

;; Complete course and earn certification
(define-public (graduate-course (course-id uint) (performance-score uint))
  (let (
    (course-details (map-get? courses { course-id: course-id }))
    (student-profile (map-get? students { student: tx-sender }))
    (progress-record (map-get? student-course-progress { student: tx-sender, course-id: course-id }))
  )
    (if (is-none course-details)
      ERR-INVALID-COURSE
      (if (is-none student-profile)
        (err u407) ;; Student not enrolled
        (if (is-none progress-record)
          (err u408) ;; Course not started
          (if (get certification-earned (unwrap! progress-record ERR-COURSE-CLOSED))
            ERR-CREDENTIAL-EXISTS
            (let (
              (cert-value (get certification-value (unwrap! course-details ERR-INVALID-COURSE)))
              (current-student (unwrap! student-profile (err u407)))
              (new-knowledge (+ (get knowledge-tokens current-student) u35))
              (new-credentials (+ (get credential-count current-student) cert-value))
              (new-mastery (/ new-knowledge u100))
            )
              (map-set student-course-progress
                { student: tx-sender, course-id: course-id }
                {
                  mastery-percentage: u100,
                  certification-earned: true,
                  timestamp-completed: u1
                }
              )
              (map-set students
                { student: tx-sender }
                {
                  mastery-rank: (if (> new-mastery (get mastery-rank current-student)) new-mastery (get mastery-rank current-student)),
                  knowledge-tokens: new-knowledge,
                  credential-count: new-credentials,
                  courses-completed: (+ (get courses-completed current-student) u1),
                  last-enrolled: u0
                }
              )
              (var-set total-certifications-issued (+ (var-get total-certifications-issued) cert-value))
              (ok { cert-value: cert-value, new-mastery: new-mastery })
            )
          )
        )
      )
    )
  )
)

;; Claim accumulated credentials
(define-public (export-credentials)
  (let ((student-profile (map-get? students { student: tx-sender })))
    (if (is-none student-profile)
      (err u407)
      (let ((exportable-creds (get credential-count (unwrap! student-profile (err u407)))))
        (if (> exportable-creds u0)
          (ok {
            exported-credentials: exportable-creds,
            remaining-count: u0
          })
          (err u402)
        )
      )
    )
  )
)

;; Read-only functions
(define-read-only (get-student-profile (student principal))
  (map-get? students { student: student })
)

(define-read-only (get-course-info (course-id uint))
  (map-get? courses { course-id: course-id })
)

(define-read-only (get-student-progress (student principal) (course-id uint))
  (map-get? student-course-progress { student: student, course-id: course-id })
)

(define-read-only (get-total-certifications-issued)
  (var-get total-certifications-issued)
)