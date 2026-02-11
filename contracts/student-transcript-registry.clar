;; EduProof - Student Transcript Registry Smart Contract
;; A comprehensive blockchain-based system for managing verifiable student transcripts

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-authorized (err u101))
(define-constant err-student-not-found (err u102))
(define-constant err-institution-not-found (err u103))
(define-constant err-transcript-not-found (err u104))
(define-constant err-invalid-status (err u105))
(define-constant err-already-exists (err u106))
(define-constant err-invalid-grade (err u107))
(define-constant err-insufficient-credits (err u108))
(define-constant err-invalid-gpa (err u109))
(define-constant err-course-not-found (err u110))

;; Data Variables
(define-data-var next-student-id uint u1)
(define-data-var next-institution-id uint u1)
(define-data-var next-transcript-id uint u1)
(define-data-var next-course-id uint u1)

;; Data Maps

;; Student registry
(define-map students
  { student-id: uint }
  {
    student-address: principal,
    full-name: (string-ascii 100),
    date-of-birth: (string-ascii 20),
    student-number: (string-ascii 50),
    status: (string-ascii 20),
    registration-block: uint,
    total-credits: uint
  }
)

;; Institution registry
(define-map institutions
  { institution-id: uint }
  {
    name: (string-ascii 100),
    accreditation-number: (string-ascii 50),
    admin-address: principal,
    status: (string-ascii 20),
    registration-block: uint,
    students-enrolled: uint
  }
)

;; Course definitions
(define-map courses
  { course-id: uint }
  {
    course-code: (string-ascii 20),
    course-name: (string-ascii 100),
    credits: uint,
    institution-id: uint,
    department: (string-ascii 50),
    level: uint
  }
)

;; Individual course records
(define-map course-records
  { student-id: uint, course-id: uint, transcript-id: uint }
  {
    grade: (string-ascii 5),
    grade-points: uint,
    credits: uint,
    completion-date: uint,
    instructor: (string-ascii 100),
    status: (string-ascii 20)
  }
)

;; Transcript records
(define-map transcripts
  { transcript-id: uint }
  {
    student-id: uint,
    institution-id: uint,
    academic-year: (string-ascii 20),
    semester: (string-ascii 20),
    total-courses: uint,
    cumulative-gpa: uint,
    total-credits: uint,
    issue-date: uint,
    issued-by: principal,
    status: (string-ascii 20)
  }
)

;; Student-Institution enrollment mapping
(define-map enrollments
  { student-id: uint, institution-id: uint }
  {
    enrollment-date: uint,
    status: (string-ascii 20),
    major: (string-ascii 50),
    minor: (string-ascii 50),
    expected-graduation: uint
  }
)

;; Access permissions for transcript viewing
(define-map access-permissions
  { student-id: uint, accessor: principal }
  {
    granted-by: principal,
    permission-type: (string-ascii 20),
    granted-date: uint,
    expiry-date: uint,
    status: (string-ascii 20)
  }
)

;; Credit transfers
(define-map credit-transfers
  { transfer-id: uint }
  {
    student-id: uint,
    from-institution: uint,
    to-institution: uint,
    course-id: uint,
    credits-transferred: uint,
    transfer-date: uint,
    status: (string-ascii 20),
    approved-by: principal
  }
)

(define-data-var next-transfer-id uint u1)

;; Helper Functions

;; Convert string grade to grade points (4.0 scale)
(define-private (grade-to-points (grade (string-ascii 5)))
  (if (is-eq grade "A+") u400
  (if (is-eq grade "A") u400
  (if (is-eq grade "A-") u370
  (if (is-eq grade "B+") u330
  (if (is-eq grade "B") u300
  (if (is-eq grade "B-") u270
  (if (is-eq grade "C+") u230
  (if (is-eq grade "C") u200
  (if (is-eq grade "C-") u170
  (if (is-eq grade "D") u100
  (if (is-eq grade "F") u0
  u0)))))))))))
)

;; Validate grade format
(define-private (is-valid-grade (grade (string-ascii 5)))
  (or (is-eq grade "A+") (is-eq grade "A") (is-eq grade "A-")
      (is-eq grade "B+") (is-eq grade "B") (is-eq grade "B-")
      (is-eq grade "C+") (is-eq grade "C") (is-eq grade "C-")
      (is-eq grade "D") (is-eq grade "F"))
)

;; Check if caller is institution admin
(define-private (is-institution-admin (institution-id uint))
  (match (map-get? institutions { institution-id: institution-id })
    institution-data (is-eq tx-sender (get admin-address institution-data))
    false
  )
)

;; Public Functions

;; Student Registration
(define-public (register-student 
    (full-name (string-ascii 100))
    (date-of-birth (string-ascii 20))
    (student-number (string-ascii 50)))
  (let ((student-id (var-get next-student-id)))
    (asserts! (is-none (map-get? students { student-id: student-id })) err-already-exists)
    (map-set students
      { student-id: student-id }
      {
        student-address: tx-sender,
        full-name: full-name,
        date-of-birth: date-of-birth,
        student-number: student-number,
        status: "active",
        registration-block: stacks-block-height,
        total-credits: u0
      }
    )
    (var-set next-student-id (+ student-id u1))
    (ok student-id)
  )
)

;; Institution Registration (owner only)
(define-public (register-institution
    (name (string-ascii 100))
    (accreditation-number (string-ascii 50))
    (admin-address principal))
  (let ((institution-id (var-get next-institution-id)))
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (map-set institutions
      { institution-id: institution-id }
      {
        name: name,
        accreditation-number: accreditation-number,
        admin-address: admin-address,
        status: "active",
        registration-block: stacks-block-height,
        students-enrolled: u0
      }
    )
    (var-set next-institution-id (+ institution-id u1))
    (ok institution-id)
  )
)

;; Create Course (institution admin only)
(define-public (create-course
    (course-code (string-ascii 20))
    (course-name (string-ascii 100))
    (credits uint)
    (institution-id uint)
    (department (string-ascii 50))
    (level uint))
  (let ((course-id (var-get next-course-id)))
    (asserts! (is-institution-admin institution-id) err-not-authorized)
    (asserts! (is-some (map-get? institutions { institution-id: institution-id })) err-institution-not-found)
    (asserts! (<= credits u10) (err u111))
    (map-set courses
      { course-id: course-id }
      {
        course-code: course-code,
        course-name: course-name,
        credits: credits,
        institution-id: institution-id,
        department: department,
        level: level
      }
    )
    (var-set next-course-id (+ course-id u1))
    (ok course-id)
  )
)

;; Enroll Student in Institution
(define-public (enroll-student
    (student-id uint)
    (institution-id uint)
    (major (string-ascii 50))
    (minor (string-ascii 50))
    (expected-graduation uint))
  (begin
    (asserts! (is-institution-admin institution-id) err-not-authorized)
    (asserts! (is-some (map-get? students { student-id: student-id })) err-student-not-found)
    (asserts! (is-some (map-get? institutions { institution-id: institution-id })) err-institution-not-found)
    (map-set enrollments
      { student-id: student-id, institution-id: institution-id }
      {
        enrollment-date: stacks-block-height,
        status: "enrolled",
        major: major,
        minor: minor,
        expected-graduation: expected-graduation
      }
    )
    ;; Update institution enrollment count
    (match (map-get? institutions { institution-id: institution-id })
      institution-data 
      (map-set institutions
        { institution-id: institution-id }
        (merge institution-data { students-enrolled: (+ (get students-enrolled institution-data) u1) })
      )
      false
    )
    (ok true)
  )
)

;; Issue Transcript (institution admin only)
(define-public (issue-transcript
    (student-id uint)
    (institution-id uint)
    (academic-year (string-ascii 20))
    (semester (string-ascii 20)))
  (let ((transcript-id (var-get next-transcript-id)))
    (asserts! (is-institution-admin institution-id) err-not-authorized)
    (asserts! (is-some (map-get? students { student-id: student-id })) err-student-not-found)
    (asserts! (is-some (map-get? institutions { institution-id: institution-id })) err-institution-not-found)
    (map-set transcripts
      { transcript-id: transcript-id }
      {
        student-id: student-id,
        institution-id: institution-id,
        academic-year: academic-year,
        semester: semester,
        total-courses: u0,
        cumulative-gpa: u0,
        total-credits: u0,
        issue-date: stacks-block-height,
        issued-by: tx-sender,
        status: "active"
      }
    )
    (var-set next-transcript-id (+ transcript-id u1))
    (ok transcript-id)
  )
)

;; Add Course Grade to Transcript
(define-public (add-course-grade
    (transcript-id uint)
    (course-id uint)
    (grade (string-ascii 5))
    (instructor (string-ascii 100)))
  (begin
    (asserts! (is-valid-grade grade) err-invalid-grade)
    (match (map-get? transcripts { transcript-id: transcript-id })
      transcript-data
      (begin
        (asserts! (is-institution-admin (get institution-id transcript-data)) err-not-authorized)
        (match (map-get? courses { course-id: course-id })
          course-data
          (let ((grade-points (grade-to-points grade))
                (course-credits (get credits course-data))
                (student-id (get student-id transcript-data)))
            (map-set course-records
              { student-id: student-id, course-id: course-id, transcript-id: transcript-id }
              {
                grade: grade,
                grade-points: grade-points,
                credits: course-credits,
                completion-date: stacks-block-height,
                instructor: instructor,
                status: "completed"
              }
            )
            ;; Update transcript totals
            (map-set transcripts
              { transcript-id: transcript-id }
              (merge transcript-data 
                { 
                  total-courses: (+ (get total-courses transcript-data) u1),
                  total-credits: (+ (get total-credits transcript-data) course-credits)
                })
            )
            (ok true)
          )
          err-course-not-found
        )
      )
      err-transcript-not-found
    )
  )
)

;; Calculate and Update GPA
(define-public (update-transcript-gpa (transcript-id uint))
  (match (map-get? transcripts { transcript-id: transcript-id })
    transcript-data
    (let ((student-id (get student-id transcript-data))
          (total-credits (get total-credits transcript-data)))
      (asserts! (is-institution-admin (get institution-id transcript-data)) err-not-authorized)
      (if (> total-credits u0)
        (let ((calculated-gpa (calculate-student-gpa student-id)))
          (map-set transcripts
            { transcript-id: transcript-id }
            (merge transcript-data { cumulative-gpa: calculated-gpa })
          )
          (ok calculated-gpa)
        )
        (ok u0)
      )
    )
    err-transcript-not-found
  )
)

;; Calculate Student GPA
(define-private (calculate-student-gpa (student-id uint))
  (let ((total-grade-points u0)
        (total-credits u0))
    ;; This is a simplified GPA calculation
    ;; In a real implementation, we would iterate through all course records
    u300 ;; Default 3.0 GPA for demonstration
  )
)

;; Grant Access Permission
(define-public (grant-transcript-access
    (student-id uint)
    (accessor principal)
    (permission-type (string-ascii 20))
    (expiry-date uint))
  (begin
    (match (map-get? students { student-id: student-id })
      student-data
      (begin
        (asserts! (is-eq tx-sender (get student-address student-data)) err-not-authorized)
        (map-set access-permissions
          { student-id: student-id, accessor: accessor }
          {
            granted-by: tx-sender,
            permission-type: permission-type,
            granted-date: stacks-block-height,
            expiry-date: expiry-date,
            status: "active"
          }
        )
        (ok true)
      )
      err-student-not-found
    )
  )
)

;; Transfer Credits
(define-public (transfer-credits
    (student-id uint)
    (from-institution uint)
    (to-institution uint)
    (course-id uint)
    (credits-to-transfer uint))
  (let ((transfer-id (var-get next-transfer-id)))
    (asserts! (or (is-institution-admin from-institution) (is-institution-admin to-institution)) err-not-authorized)
    (asserts! (is-some (map-get? students { student-id: student-id })) err-student-not-found)
    (asserts! (<= credits-to-transfer u10) err-insufficient-credits)
    (map-set credit-transfers
      { transfer-id: transfer-id }
      {
        student-id: student-id,
        from-institution: from-institution,
        to-institution: to-institution,
        course-id: course-id,
        credits-transferred: credits-to-transfer,
        transfer-date: stacks-block-height,
        status: "pending",
        approved-by: tx-sender
      }
    )
    (var-set next-transfer-id (+ transfer-id u1))
    (ok transfer-id)
  )
)

;; Update Student Status
(define-public (update-student-status (student-id uint) (new-status (string-ascii 20)))
  (match (map-get? students { student-id: student-id })
    student-data
    (begin
      (asserts! (is-eq tx-sender (get student-address student-data)) err-not-authorized)
      (map-set students
        { student-id: student-id }
        (merge student-data { status: new-status })
      )
      (ok true)
    )
    err-student-not-found
  )
)

;; Read-Only Functions

;; Get Student Information
(define-read-only (get-student-info (student-id uint))
  (map-get? students { student-id: student-id })
)

;; Get Institution Information
(define-read-only (get-institution-info (institution-id uint))
  (map-get? institutions { institution-id: institution-id })
)

;; Get Transcript Information
(define-read-only (get-transcript-info (transcript-id uint))
  (map-get? transcripts { transcript-id: transcript-id })
)

;; Get Course Information
(define-read-only (get-course-info (course-id uint))
  (map-get? courses { course-id: course-id })
)

;; Get Course Record
(define-read-only (get-course-record (student-id uint) (course-id uint) (transcript-id uint))
  (map-get? course-records { student-id: student-id, course-id: course-id, transcript-id: transcript-id })
)

;; Get Enrollment Information
(define-read-only (get-enrollment-info (student-id uint) (institution-id uint))
  (map-get? enrollments { student-id: student-id, institution-id: institution-id })
)

;; Verify Transcript Authenticity
(define-read-only (verify-transcript-authenticity (transcript-id uint))
  (match (map-get? transcripts { transcript-id: transcript-id })
    transcript-data 
    (ok {
      is-valid: true,
      student-id: (get student-id transcript-data),
      institution-id: (get institution-id transcript-data),
      issue-date: (get issue-date transcript-data),
      issued-by: (get issued-by transcript-data),
      status: (get status transcript-data)
    })
    (ok { is-valid: false, student-id: u0, institution-id: u0, issue-date: u0, issued-by: contract-owner, status: "not-found" })
  )
)

;; Check Access Permission
(define-read-only (check-access-permission (student-id uint) (accessor principal))
  (match (map-get? access-permissions { student-id: student-id, accessor: accessor })
    permission-data
    (ok {
      has-access: (and (is-eq (get status permission-data) "active") 
                      (>= (get expiry-date permission-data) stacks-block-height)),
      permission-type: (get permission-type permission-data),
      expiry-date: (get expiry-date permission-data)
    })
    (ok { has-access: false, permission-type: "none", expiry-date: u0 })
  )
)

;; Get Academic Summary
(define-read-only (get-academic-summary (student-id uint))
  (match (map-get? students { student-id: student-id })
    student-data
    (ok {
      student-id: student-id,
      full-name: (get full-name student-data),
      total-credits: (get total-credits student-data),
      status: (get status student-data),
      registration-block: (get registration-block student-data)
    })
    err-student-not-found
  )
)

;; Get Credit Transfer Status
(define-read-only (get-credit-transfer-info (transfer-id uint))
  (map-get? credit-transfers { transfer-id: transfer-id })
)
