(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-found (err u101))
(define-constant err-unauthorized (err u102))
(define-constant err-already-exists (err u103))
(define-constant err-invalid-input (err u104))
(define-constant err-course-inactive (err u105))
(define-constant err-insufficient-balance (err u106))
(define-constant err-not-enrolled (err u107))
(define-constant err-already-completed (err u108))
(define-constant err-quiz-failed (err u109))

(define-data-var next-course-id uint u1)
(define-data-var next-lesson-id uint u1)
(define-data-var next-quiz-id uint u1)
(define-data-var platform-treasury uint u0)
(define-data-var base-reward uint u1000)

(define-map courses uint {
  title: (string-ascii 100),
  description: (string-ascii 500),
  creator: principal,
  reward-amount: uint,
  difficulty-level: uint,
  is-active: bool,
  created-at: uint,
  total-enrolled: uint,
  completion-rate: uint
})

(define-map lessons uint {
  course-id: uint,
  title: (string-ascii 100),
  content-hash: (buff 32),
  reward-points: uint,
  order-index: uint,
  is-active: bool
})

(define-map quizzes uint {
  lesson-id: uint,
  question-hash: (buff 32),
  correct-answer-hash: (buff 32),
  reward-points: uint,
  passing-score: uint,
  is-active: bool
})

(define-map enrollments {course-id: uint, student: principal} {
  enrolled-at: uint,
  progress: uint,
  total-earned: uint,
  is-completed: bool,
  completion-date: (optional uint)
})

(define-map lesson-progress {lesson-id: uint, student: principal} {
  started-at: uint,
  completed-at: (optional uint),
  points-earned: uint,
  is-completed: bool
})

(define-map quiz-attempts {quiz-id: uint, student: principal} {
  attempt-count: uint,
  best-score: uint,
  last-attempt: uint,
  is-passed: bool,
  points-earned: uint
})

(define-map student-profiles principal {
  total-points: uint,
  courses-completed: uint,
  total-earned: uint,
  level: uint,
  badges: (list 10 (string-ascii 20)),
  joined-at: uint
})

(define-map instructor-profiles principal {
  courses-created: uint,
  total-students: uint,
  rating: uint,
  earnings: uint,
  is-verified: bool,
  joined-at: uint
})

(define-read-only (get-course (course-id uint))
  (map-get? courses course-id))

(define-read-only (get-lesson (lesson-id uint))
  (map-get? lessons lesson-id))

(define-read-only (get-quiz (quiz-id uint))
  (map-get? quizzes quiz-id))

(define-read-only (get-enrollment (course-id uint) (student principal))
  (map-get? enrollments {course-id: course-id, student: student}))

(define-read-only (get-lesson-progress (lesson-id uint) (student principal))
  (map-get? lesson-progress {lesson-id: lesson-id, student: student}))

(define-read-only (get-quiz-attempt (quiz-id uint) (student principal))
  (map-get? quiz-attempts {quiz-id: quiz-id, student: student}))

(define-read-only (get-student-profile (student principal))
  (map-get? student-profiles student))

(define-read-only (get-instructor-profile (instructor principal))
  (map-get? instructor-profiles instructor))

(define-read-only (get-platform-treasury)
  (var-get platform-treasury))

(define-read-only (get-base-reward)
  (var-get base-reward))

(define-read-only (calculate-course-reward (difficulty uint) (base-amount uint))
  (* base-amount (+ u1 (/ difficulty u10))))

(define-public (create-course (title (string-ascii 100)) (description (string-ascii 500)) (difficulty uint))
  (let ((course-id (var-get next-course-id))
        (current-block stacks-block-height)
        (reward-amount (calculate-course-reward difficulty (var-get base-reward))))
    
    (asserts! (> (len title) u0) err-invalid-input)
    (asserts! (and (>= difficulty u1) (<= difficulty u10)) err-invalid-input)
    
    (map-set courses course-id {
      title: title,
      description: description,
      creator: tx-sender,
      reward-amount: reward-amount,
      difficulty-level: difficulty,
      is-active: true,
      created-at: current-block,
      total-enrolled: u0,
      completion-rate: u0
    })
    
    (match (map-get? instructor-profiles tx-sender)
      existing-profile (map-set instructor-profiles tx-sender (merge existing-profile {
        courses-created: (+ (get courses-created existing-profile) u1)
      }))
      (map-set instructor-profiles tx-sender {
        courses-created: u1,
        total-students: u0,
        rating: u500,
        earnings: u0,
        is-verified: false,
        joined-at: current-block
      }))
    
    (var-set next-course-id (+ course-id u1))
    (ok course-id)))

(define-public (create-lesson (course-id uint) (title (string-ascii 100)) (content-hash (buff 32)) (points uint))
  (let ((lesson-id (var-get next-lesson-id))
        (course (unwrap! (map-get? courses course-id) err-not-found)))
    
    (asserts! (is-eq tx-sender (get creator course)) err-unauthorized)
    (asserts! (get is-active course) err-course-inactive)
    (asserts! (> (len title) u0) err-invalid-input)
    (asserts! (> points u0) err-invalid-input)
    
    (map-set lessons lesson-id {
      course-id: course-id,
      title: title,
      content-hash: content-hash,
      reward-points: points,
      order-index: u1,
      is-active: true
    })
    
    (var-set next-lesson-id (+ lesson-id u1))
    (ok lesson-id)))

(define-public (create-quiz (lesson-id uint) (question-hash (buff 32)) (answer-hash (buff 32)) (points uint))
  (let ((quiz-id (var-get next-quiz-id))
        (lesson (unwrap! (map-get? lessons lesson-id) err-not-found))
        (course (unwrap! (map-get? courses (get course-id lesson)) err-not-found)))
    
    (asserts! (is-eq tx-sender (get creator course)) err-unauthorized)
    (asserts! (get is-active lesson) err-course-inactive)
    (asserts! (> points u0) err-invalid-input)
    
    (map-set quizzes quiz-id {
      lesson-id: lesson-id,
      question-hash: question-hash,
      correct-answer-hash: answer-hash,
      reward-points: points,
      passing-score: u70,
      is-active: true
    })
    
    (var-set next-quiz-id (+ quiz-id u1))
    (ok quiz-id)))

(define-public (enroll-course (course-id uint))
  (let ((course (unwrap! (map-get? courses course-id) err-not-found))
        (current-block stacks-block-height))
    
    (asserts! (get is-active course) err-course-inactive)
    (asserts! (is-none (map-get? enrollments {course-id: course-id, student: tx-sender})) err-already-exists)
    
    (map-set enrollments {course-id: course-id, student: tx-sender} {
      enrolled-at: current-block,
      progress: u0,
      total-earned: u0,
      is-completed: false,
      completion-date: none
    })
    
    (map-set courses course-id (merge course {
      total-enrolled: (+ (get total-enrolled course) u1)
    }))
    
    (match (map-get? student-profiles tx-sender)
      existing-profile true
      (map-set student-profiles tx-sender {
        total-points: u0,
        courses-completed: u0,
        total-earned: u0,
        level: u1,
        badges: (list),
        joined-at: current-block
      }))
    
    (ok true)))

(define-public (start-lesson (lesson-id uint))
  (let ((lesson (unwrap! (map-get? lessons lesson-id) err-not-found))
        (enrollment (unwrap! (map-get? enrollments {course-id: (get course-id lesson), student: tx-sender}) err-not-enrolled))
        (current-block stacks-block-height))
    
    (asserts! (get is-active lesson) err-course-inactive)
    (asserts! (is-none (map-get? lesson-progress {lesson-id: lesson-id, student: tx-sender})) err-already-exists)
    
    (map-set lesson-progress {lesson-id: lesson-id, student: tx-sender} {
      started-at: current-block,
      completed-at: none,
      points-earned: u0,
      is-completed: false
    })
    
    (ok true)))

(define-public (complete-lesson (lesson-id uint))
  (let ((lesson (unwrap! (map-get? lessons lesson-id) err-not-found))
        (progress (unwrap! (map-get? lesson-progress {lesson-id: lesson-id, student: tx-sender}) err-not-found))
        (current-block stacks-block-height))
    
    (asserts! (not (get is-completed progress)) err-already-completed)
    
    (map-set lesson-progress {lesson-id: lesson-id, student: tx-sender} (merge progress {
      completed-at: (some current-block),
      points-earned: (get reward-points lesson),
      is-completed: true
    }))
    
    (let ((student-profile (unwrap! (map-get? student-profiles tx-sender) err-not-found)))
      (map-set student-profiles tx-sender (merge student-profile {
        total-points: (+ (get total-points student-profile) (get reward-points lesson)),
        total-earned: (+ (get total-earned student-profile) (get reward-points lesson))
      })))
    
    (ok (get reward-points lesson))))

(define-public (take-quiz (quiz-id uint) (answer-hash (buff 32)))
  (let ((quiz (unwrap! (map-get? quizzes quiz-id) err-not-found))
        (current-block stacks-block-height))
    
    (asserts! (get is-active quiz) err-course-inactive)
    
    (let ((is-correct (is-eq answer-hash (get correct-answer-hash quiz)))
          (score (if is-correct u100 u0))
          (points (if is-correct (get reward-points quiz) u0)))
      
      (match (map-get? quiz-attempts {quiz-id: quiz-id, student: tx-sender})
        existing-attempt (map-set quiz-attempts {quiz-id: quiz-id, student: tx-sender} (merge existing-attempt {
          attempt-count: (+ (get attempt-count existing-attempt) u1),
          best-score: (if (> score (get best-score existing-attempt)) score (get best-score existing-attempt)),
          last-attempt: current-block,
          is-passed: (or (get is-passed existing-attempt) is-correct),
          points-earned: (if (and is-correct (not (get is-passed existing-attempt))) points (get points-earned existing-attempt))
        }))
        (map-set quiz-attempts {quiz-id: quiz-id, student: tx-sender} {
          attempt-count: u1,
          best-score: score,
          last-attempt: current-block,
          is-passed: is-correct,
          points-earned: points
        }))
      
      (if (and is-correct (is-none (match (map-get? quiz-attempts {quiz-id: quiz-id, student: tx-sender})
                                            attempt (if (get is-passed attempt) (some attempt) none)
                                            none)))
        (let ((student-profile (unwrap! (map-get? student-profiles tx-sender) err-not-found)))
          (map-set student-profiles tx-sender (merge student-profile {
            total-points: (+ (get total-points student-profile) points),
            total-earned: (+ (get total-earned student-profile) points)
          })))
        true)
      
      (if is-correct
        (ok points)
        err-quiz-failed))))

(define-public (complete-course (course-id uint))
  (let ((course (unwrap! (map-get? courses course-id) err-not-found))
        (enrollment (unwrap! (map-get? enrollments {course-id: course-id, student: tx-sender}) err-not-enrolled))
        (current-block stacks-block-height))
    
    (asserts! (not (get is-completed enrollment)) err-already-completed)
    
    (map-set enrollments {course-id: course-id, student: tx-sender} (merge enrollment {
      is-completed: true,
      completion-date: (some current-block),
      total-earned: (+ (get total-earned enrollment) (get reward-amount course))
    }))
    
    (let ((student-profile (unwrap! (map-get? student-profiles tx-sender) err-not-found))
          (instructor-profile (unwrap! (map-get? instructor-profiles (get creator course)) err-not-found)))
      
      (map-set student-profiles tx-sender (merge student-profile {
        courses-completed: (+ (get courses-completed student-profile) u1),
        total-earned: (+ (get total-earned student-profile) (get reward-amount course))
      }))
      
      (map-set instructor-profiles (get creator course) (merge instructor-profile {
        earnings: (+ (get earnings instructor-profile) (/ (get reward-amount course) u10))
      })))
    
    (var-set platform-treasury (+ (var-get platform-treasury) (/ (get reward-amount course) u20)))
    (ok (get reward-amount course))))

(define-public (update-base-reward (new-amount uint))
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (asserts! (> new-amount u0) err-invalid-input)
    
    (var-set base-reward new-amount)
    (ok true)))

(define-public (withdraw-treasury (amount uint))
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (asserts! (<= amount (var-get platform-treasury)) err-insufficient-balance)
    
    (var-set platform-treasury (- (var-get platform-treasury) amount))
    (ok true)))
