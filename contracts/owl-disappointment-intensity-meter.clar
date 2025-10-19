;; Owl Disappointment Intensity Meter Contract
;; Quantifies the increasing sadness in push notification messages as your streak approaches certain doom

;; Constants
(define-constant CONTRACT_OWNER tx-sender)
(define-constant ERR_UNAUTHORIZED (err u100))
(define-constant ERR_INVALID_PARAMETERS (err u101))
(define-constant ERR_USER_NOT_FOUND (err u102))
(define-constant ERR_NOTIFICATION_NOT_FOUND (err u103))
(define-constant ERR_INSUFFICIENT_DATA (err u104))

;; Maximum values for calculations
(define-constant MAX_STREAK_DAYS u1000)
(define-constant MAX_DISAPPOINTMENT_LEVEL u100)
(define-constant MAX_NOTIFICATION_FREQUENCY u50)
(define-constant BASE_GUILT_MULTIPLIER u10)

;; Data Variables
(define-data-var total-users uint u0)
(define-data-var total-notifications uint u0)
(define-data-var global-disappointment-average uint u0)

;; Data Maps

;; User streak information
(define-map user-streaks 
  { user: principal }
  {
    current-streak: uint,
    max-streak: uint,
    days-missed: uint,
    last-interaction: uint,
    guilt-score: uint,
    disappointment-level: uint
  }
)

;; Notification tracking
(define-map notifications
  { notification-id: uint }
  {
    user: principal,
    message-intensity: uint,
    timestamp: uint,
    streak-at-time: uint,
    owl-sadness-level: uint,
    engagement-response: bool
  }
)

;; Disappointment progression patterns
(define-map disappointment-metrics
  { user: principal, day: uint }
  {
    intensity-score: uint,
    message-desperation: uint,
    owl-emotional-state: uint,
    guilt-accumulation: uint
  }
)

;; User psychological profile
(define-map user-profiles
  { user: principal }
  {
    total-guilt-points: uint,
    peak-disappointment: uint,
    abandonment-probability: uint,
    notification-sensitivity: uint,
    streak-anxiety-level: uint
  }
)

;; Helper functions

;; Custom min function
(define-private (min-val (a uint) (b uint))
  (if (< a b) a b)
)

;; Custom max function
(define-private (max-val (a uint) (b uint))
  (if (> a b) a b)
)

;; Read-only functions

;; Get user streak information
(define-read-only (get-user-streak (user principal))
  (map-get? user-streaks { user: user })
)

;; Get notification details
(define-read-only (get-notification (notification-id uint))
  (map-get? notifications { notification-id: notification-id })
)

;; Get user psychological profile
(define-read-only (get-user-profile (user principal))
  (map-get? user-profiles { user: user })
)

;; Calculate current disappointment intensity
(define-read-only (calculate-disappointment-intensity (user principal) (days-missed uint))
  (let
    (
      (user-streak (unwrap! (get-user-streak user) (err u0)))
      (base-intensity (get current-streak user-streak))
      (missed-multiplier (+ u1 (* days-missed u2)))
      (guilt-factor (/ (get guilt-score user-streak) u10))
    )
    (ok (min-val (* base-intensity missed-multiplier guilt-factor) MAX_DISAPPOINTMENT_LEVEL))
  )
)

;; Calculate owl sadness progression
(define-read-only (calculate-owl-sadness (streak-length uint) (days-missed uint))
  (let
    (
      (base-sadness u10)
      (streak-weight (/ (* streak-length u3) u10))
      (abandonment-factor (* days-missed days-missed))
      (exponential-sadness (+ base-sadness (* streak-weight abandonment-factor)))
    )
    (ok (min-val exponential-sadness MAX_DISAPPOINTMENT_LEVEL))
  )
)

;; Predict streak doom probability
(define-read-only (predict-streak-doom (user principal))
  (match (get-user-streak user)
    user-data
    (let
      (
        (missed-days (get days-missed user-data))
        (current-streak (get current-streak user-data))
        (disappointment (get disappointment-level user-data))
        (doom-probability (+ (* missed-days u15) (/ disappointment u2)))
      )
      (ok (min-val doom-probability u100))
    )
    (err ERR_USER_NOT_FOUND)
  )
)

;; Get global statistics
(define-read-only (get-global-stats)
  {
    total-users: (var-get total-users),
    total-notifications: (var-get total-notifications),
    global-disappointment-average: (var-get global-disappointment-average)
  }
)

;; Public functions

;; Initialize user tracking
(define-public (initialize-user (initial-streak uint))
  (let
    (
      (user tx-sender)
    )
    (asserts! (<= initial-streak MAX_STREAK_DAYS) ERR_INVALID_PARAMETERS)
    (map-set user-streaks
      { user: user }
      {
        current-streak: initial-streak,
        max-streak: initial-streak,
        days-missed: u0,
        last-interaction: stacks-block-height,
        guilt-score: u0,
        disappointment-level: u5
      }
    )
    (map-set user-profiles
      { user: user }
      {
        total-guilt-points: u0,
        peak-disappointment: u5,
        abandonment-probability: u10,
        notification-sensitivity: u50,
        streak-anxiety-level: u25
      }
    )
    (var-set total-users (+ (var-get total-users) u1))
    (ok true)
  )
)

;; Record missed interaction
(define-public (record-missed-day (user principal))
  (let
    (
      (current-data (unwrap! (get-user-streak user) ERR_USER_NOT_FOUND))
      (new-missed (+ (get days-missed current-data) u1))
      (guilt-increase (* new-missed BASE_GUILT_MULTIPLIER))
      (new-guilt (+ (get guilt-score current-data) guilt-increase))
      (disappointment-increase (min-val (+ (get disappointment-level current-data) u5) MAX_DISAPPOINTMENT_LEVEL))
    )
    (map-set user-streaks
      { user: user }
      {
        current-streak: (get current-streak current-data),
        max-streak: (get max-streak current-data),
        days-missed: new-missed,
        last-interaction: (get last-interaction current-data),
        guilt-score: new-guilt,
        disappointment-level: disappointment-increase
      }
    )
    (unwrap-panic (update-user-profile user new-guilt disappointment-increase))
    (ok true)
  )
)

;; Send notification and measure response
(define-public (send-notification (user principal) (message-intensity uint))
  (let
    (
      (notification-id (var-get total-notifications))
      (user-data (unwrap! (get-user-streak user) ERR_USER_NOT_FOUND))
      (owl-sadness (unwrap-panic (calculate-owl-sadness 
                             (get current-streak user-data)
                             (get days-missed user-data))))
    )
    (asserts! (<= message-intensity MAX_NOTIFICATION_FREQUENCY) ERR_INVALID_PARAMETERS)
    (map-set notifications
      { notification-id: notification-id }
      {
        user: user,
        message-intensity: message-intensity,
        timestamp: stacks-block-height,
        streak-at-time: (get current-streak user-data),
        owl-sadness-level: owl-sadness,
        engagement-response: false
      }
    )
    (var-set total-notifications (+ notification-id u1))
    (ok notification-id)
  )
)

;; Record user engagement with notification
(define-public (record-engagement (notification-id uint) (engaged bool))
  (let
    (
      (notification-data (unwrap! (get-notification notification-id) ERR_NOTIFICATION_NOT_FOUND))
      (user (get user notification-data))
    )
    (asserts! (is-eq tx-sender user) ERR_UNAUTHORIZED)
    (map-set notifications
      { notification-id: notification-id }
      (merge notification-data { engagement-response: engaged })
    )
    (if engaged
      (unwrap-panic (reset-user-streak user))
      (unwrap-panic (increase-disappointment user notification-id))
    )
    (ok true)
  )
)

;; Measure notification sadness progression
(define-public (measure-notification-sadness (days-missed uint) (original-streak uint))
  (let
    (
      (base-sadness u15)
      (exponential-growth (* days-missed days-missed))
      (streak-factor (/ original-streak u10))
      (desperation-level (+ base-sadness (* exponential-growth (+ u1 streak-factor))))
      (owl-tears (min-val desperation-level MAX_DISAPPOINTMENT_LEVEL))
    )
    (ok owl-tears)
  )
)

;; Private functions

;; Update user psychological profile
(define-private (update-user-profile (user principal) (guilt-points uint) (disappointment uint))
  (match (get-user-profile user)
    profile
    (let
      (
        (new-total-guilt (+ (get total-guilt-points profile) guilt-points))
        (new-peak-disappointment (max-val (get peak-disappointment profile) disappointment))
        (abandonment-prob (min-val (+ (get abandonment-probability profile) u5) u100))
      )
      (map-set user-profiles
        { user: user }
        {
          total-guilt-points: new-total-guilt,
          peak-disappointment: new-peak-disappointment,
          abandonment-probability: abandonment-prob,
          notification-sensitivity: (get notification-sensitivity profile),
          streak-anxiety-level: (min-val (+ (get streak-anxiety-level profile) u2) u100)
        }
      )
      (ok true)
    )
    (err ERR_USER_NOT_FOUND)
  )
)

;; Reset user streak on engagement
(define-private (reset-user-streak (user principal))
  (match (get-user-streak user)
    streak-data
    (begin
      (map-set user-streaks
        { user: user }
        {
          current-streak: (+ (get current-streak streak-data) u1),
          max-streak: (max-val (get max-streak streak-data) (+ (get current-streak streak-data) u1)),
          days-missed: u0,
          last-interaction: stacks-block-height,
          guilt-score: (/ (get guilt-score streak-data) u2),
          disappointment-level: (max-val (- (get disappointment-level streak-data) u10) u1)
        }
      )
      (ok true)
    )
    (err ERR_USER_NOT_FOUND)
  )
)

;; Increase disappointment on ignored notification
(define-private (increase-disappointment (user principal) (notification-id uint))
  (match (get-user-streak user)
    streak-data
    (let
      (
        (disappointment-boost u8)
        (guilt-penalty (* (get days-missed streak-data) u5))
        (new-disappointment (min-val (+ (get disappointment-level streak-data) disappointment-boost) MAX_DISAPPOINTMENT_LEVEL))
        (new-guilt (+ (get guilt-score streak-data) guilt-penalty))
      )
      (map-set user-streaks
        { user: user }
        (merge streak-data 
        {
          guilt-score: new-guilt,
          disappointment-level: new-disappointment
        })
      )
      (unwrap-panic (update-user-profile user guilt-penalty new-disappointment))
      (ok true)
    )
    (err ERR_USER_NOT_FOUND)
  )
)


