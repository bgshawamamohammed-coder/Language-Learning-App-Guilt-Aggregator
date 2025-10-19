;; Basic Phrase Retention Decay Simulator Contract
;; Models how quickly 'Where is the library?' knowledge evaporates after missing three consecutive lessons

;; Constants
(define-constant CONTRACT_OWNER tx-sender)
(define-constant ERR_UNAUTHORIZED (err u200))
(define-constant ERR_INVALID_PARAMETERS (err u201))
(define-constant ERR_PHRASE_NOT_FOUND (err u202))
(define-constant ERR_USER_NOT_FOUND (err u203))
(define-constant ERR_INSUFFICIENT_DATA (err u204))

;; Knowledge retention constants
(define-constant MAX_RETENTION_LEVEL u100)
(define-constant MIN_RETENTION_LEVEL u1)
(define-constant DECAY_BASE_RATE u5)
(define-constant CRITICAL_MISS_THRESHOLD u3)
(define-constant KNOWLEDGE_CATEGORIES u10)

;; Phrase complexity levels
(define-constant BASIC_PHRASE_LEVEL u1)
(define-constant INTERMEDIATE_PHRASE_LEVEL u5)
(define-constant ADVANCED_PHRASE_LEVEL u10)

;; Data Variables
(define-data-var total-phrases uint u0)
(define-data-var total-users uint u0)
(define-data-var global-retention-average uint u85)
(define-data-var critical-decay-events uint u0)

;; Data Maps

;; Phrase knowledge tracking
(define-map phrase-knowledge
  { user: principal, phrase-id: uint }
  {
    phrase-text: (string-ascii 500),
    initial-mastery: uint,
    current-retention: uint,
    last-practiced: uint,
    consecutive-misses: uint,
    decay-rate: uint,
    complexity-level: uint,
    recall-attempts: uint,
    successful-recalls: uint
  }
)

;; User learning patterns
(define-map user-learning-profiles
  { user: principal }
  {
    total-phrases-learned: uint,
    average-retention: uint,
    decay-resistance: uint,
    learning-consistency: uint,
    knowledge-half-life: uint,
    critical-phrases-lost: uint
  }
)

;; Decay simulation results
(define-map decay-simulations
  { simulation-id: uint }
  {
    user: principal,
    phrase-count: uint,
    initial-avg-retention: uint,
    days-simulated: uint,
    final-avg-retention: uint,
    phrases-below-threshold: uint,
    total-knowledge-lost: uint
  }
)

;; Phrase categories and their decay characteristics
(define-map phrase-categories
  { category-id: uint }
  {
    category-name: (string-ascii 100),
    base-decay-rate: uint,
    complexity-multiplier: uint,
    critical-threshold: uint,
    recovery-difficulty: uint
  }
)

;; Knowledge retention curves
(define-map retention-curves
  { user: principal, time-period: uint }
  {
    retention-percentage: uint,
    phrases-accessible: uint,
    cognitive-load: uint,
    recall-confidence: uint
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

;; Get phrase knowledge data
(define-read-only (get-phrase-knowledge (user principal) (phrase-id uint))
  (map-get? phrase-knowledge { user: user, phrase-id: phrase-id })
)

;; Get user learning profile
(define-read-only (get-user-profile (user principal))
  (map-get? user-learning-profiles { user: user })
)

;; Get decay simulation results
(define-read-only (get-simulation-results (simulation-id uint))
  (map-get? decay-simulations { simulation-id: simulation-id })
)

;; Calculate current retention for a phrase
(define-read-only (calculate-current-retention (user principal) (phrase-id uint) (days-since-practice uint))
  (match (get-phrase-knowledge user phrase-id)
    phrase-data
    (let
      (
        (base-retention (get current-retention phrase-data))
        (decay-rate (get decay-rate phrase-data))
        (consecutive-misses (get consecutive-misses phrase-data))
        (complexity (get complexity-level phrase-data))
        (time-decay (* days-since-practice decay-rate))
        (miss-penalty (* consecutive-misses u3))
        (complexity-factor (* complexity u2))
        (total-decay (+ time-decay miss-penalty complexity-factor))
        (current-retention (if (> total-decay base-retention) MIN_RETENTION_LEVEL (- base-retention total-decay)))
      )
      (ok (max-val current-retention MIN_RETENTION_LEVEL))
    )
    (err ERR_PHRASE_NOT_FOUND)
  )
)

;; Calculate knowledge half-life
(define-read-only (calculate-knowledge-halflife (initial-retention uint) (decay-rate uint))
  (if (is-eq decay-rate u0)
    (ok u1000) ;; Practically infinite if no decay
    (let
      (
        (half-retention (/ initial-retention u2))
        (days-to-half (/ half-retention decay-rate))
      )
      (ok (max-val days-to-half u1))
    )
  )
)

;; Predict phrase accessibility after time period
(define-read-only (predict-phrase-accessibility (user principal) (phrase-id uint) (days-future uint))
  (match (calculate-current-retention user phrase-id days-future)
    retention-level
    (let
      (
        (accessibility-threshold u25)
        (accessible (>= retention-level accessibility-threshold))
      )
      (ok { accessible: accessible, retention-level: retention-level })
    )
    error error
  )
)

;; Get global statistics
(define-read-only (get-global-stats)
  {
    total-phrases: (var-get total-phrases),
    total-users: (var-get total-users),
    global-retention-average: (var-get global-retention-average),
    critical-decay-events: (var-get critical-decay-events)
  }
)

;; Calculate retention decay curve
(define-read-only (calculate-retention-curve (initial-retention uint) (decay-rate uint) (days uint))
  (let
    (
      (exponential-decay (* decay-rate days))
      (retention-after-decay (if (> exponential-decay initial-retention) 
                                MIN_RETENTION_LEVEL 
                                (- initial-retention exponential-decay)))
    )
    (ok (max-val retention-after-decay MIN_RETENTION_LEVEL))
  )
)

;; Public functions

;; Initialize phrase tracking
(define-public (learn-phrase (phrase-text (string-ascii 500)) (complexity uint))
  (let
    (
      (user tx-sender)
      (phrase-id (var-get total-phrases))
      (base-decay-rate (+ DECAY_BASE_RATE complexity))
    )
    (asserts! (<= complexity ADVANCED_PHRASE_LEVEL) ERR_INVALID_PARAMETERS)
    (asserts! (> (len phrase-text) u0) ERR_INVALID_PARAMETERS)
    (map-set phrase-knowledge
      { user: user, phrase-id: phrase-id }
      {
        phrase-text: phrase-text,
        initial-mastery: u100,
        current-retention: u100,
        last-practiced: stacks-block-height,
        consecutive-misses: u0,
        decay-rate: base-decay-rate,
        complexity-level: complexity,
        recall-attempts: u0,
        successful-recalls: u0
      }
    )
    (unwrap-panic (update-user-learning-profile user phrase-id))
    (var-set total-phrases (+ phrase-id u1))
    (ok phrase-id)
  )
)

;; Simulate knowledge decay over time
(define-public (simulate-decay (user principal) (days-to-simulate uint))
  (let
    (
      (simulation-id (var-get critical-decay-events))
      (user-profile (default-to 
                      { total-phrases-learned: u0, average-retention: u100, decay-resistance: u50, learning-consistency: u50, knowledge-half-life: u30, critical-phrases-lost: u0 }
                      (get-user-profile user)))
    )
    (asserts! (<= days-to-simulate u365) ERR_INVALID_PARAMETERS) ;; Max 1 year simulation
    (let
      (
        (initial-retention (get average-retention user-profile))
        (phrase-count (get total-phrases-learned user-profile))
        (decay-resistance (get decay-resistance user-profile))
        (effective-decay-rate (if (> decay-resistance u50) 
                                (- DECAY_BASE_RATE u2) 
                                (+ DECAY_BASE_RATE u2)))
        (total-decay (* effective-decay-rate days-to-simulate))
        (final-retention (max-val (- initial-retention total-decay) MIN_RETENTION_LEVEL))
        (phrases-below-threshold (if (< final-retention u25) (/ phrase-count u2) u0))
        (knowledge-lost (- initial-retention final-retention))
      )
      (map-set decay-simulations
        { simulation-id: simulation-id }
        {
          user: user,
          phrase-count: phrase-count,
          initial-avg-retention: initial-retention,
          days-simulated: days-to-simulate,
          final-avg-retention: final-retention,
          phrases-below-threshold: phrases-below-threshold,
          total-knowledge-lost: knowledge-lost
        }
      )
      (var-set critical-decay-events (+ simulation-id u1))
      (ok simulation-id)
    )
  )
)

;; Record missed practice session
(define-public (record-missed-practice (user principal) (phrase-id uint))
  (match (get-phrase-knowledge user phrase-id)
    phrase-data
    (let
      (
        (new-misses (+ (get consecutive-misses phrase-data) u1))
        (miss-penalty (* new-misses DECAY_BASE_RATE))
        (current-retention (get current-retention phrase-data))
        (new-retention (max-val (- current-retention miss-penalty) MIN_RETENTION_LEVEL))
        (updated-decay-rate (if (>= new-misses CRITICAL_MISS_THRESHOLD)
                              (* (get decay-rate phrase-data) u2)
                              (get decay-rate phrase-data)))
      )
      (map-set phrase-knowledge
        { user: user, phrase-id: phrase-id }
        (merge phrase-data {
          consecutive-misses: new-misses,
          current-retention: new-retention,
          decay-rate: updated-decay-rate
        })
      )
      (if (>= new-misses CRITICAL_MISS_THRESHOLD)
        (var-set critical-decay-events (+ (var-get critical-decay-events) u1))
        true
      )
      (ok true)
    )
    (err ERR_PHRASE_NOT_FOUND)
  )
)

;; Attempt phrase recall
(define-public (attempt-recall (user principal) (phrase-id uint) (successful bool))
  (match (get-phrase-knowledge user phrase-id)
    phrase-data
    (let
      (
        (new-attempts (+ (get recall-attempts phrase-data) u1))
        (new-successes (if successful (+ (get successful-recalls phrase-data) u1) (get successful-recalls phrase-data)))
      )
      (map-set phrase-knowledge
        { user: user, phrase-id: phrase-id }
        (merge phrase-data {
          recall-attempts: new-attempts,
          successful-recalls: new-successes,
          last-practiced: (if successful stacks-block-height (get last-practiced phrase-data)),
          consecutive-misses: (if successful u0 (+ (get consecutive-misses phrase-data) u1))
        })
      )
      (if successful
        (unwrap-panic (reinforce-knowledge user phrase-id))
        (unwrap-panic (record-missed-practice user phrase-id))
      )
      (ok true)
    )
    (err ERR_PHRASE_NOT_FOUND)
  )
)

;; Calculate retention loss for specific phrase
(define-public (calculate-retention-loss (consecutive-misses uint) (phrase-text (string-ascii 500)))
  (let
    (
      (base-retention u100)
      (phrase-length (len phrase-text))
      (complexity-factor (/ phrase-length u10))
      (miss-penalty (* consecutive-misses u8))
      (complexity-penalty (* complexity-factor u2))
      (total-loss (+ miss-penalty complexity-penalty))
      (final-retention (if (> total-loss base-retention) MIN_RETENTION_LEVEL (- base-retention total-loss)))
    )
    (ok (max-val final-retention MIN_RETENTION_LEVEL))
  )
)

;; Private functions

;; Update user learning profile
(define-private (update-user-learning-profile (user principal) (phrase-id uint))
  (let
    (
      (current-profile (default-to 
                        { total-phrases-learned: u0, average-retention: u100, decay-resistance: u50, learning-consistency: u50, knowledge-half-life: u30, critical-phrases-lost: u0 }
                        (get-user-profile user)))
      (new-phrase-count (+ (get total-phrases-learned current-profile) u1))
    )
    (map-set user-learning-profiles
      { user: user }
      (merge current-profile { total-phrases-learned: new-phrase-count })
    )
    (if (is-eq (get total-phrases-learned current-profile) u0)
      (var-set total-users (+ (var-get total-users) u1))
      true
    )
    (ok true)
  )
)

;; Reinforce knowledge on successful recall
(define-private (reinforce-knowledge (user principal) (phrase-id uint))
  (match (get-phrase-knowledge user phrase-id)
    phrase-data
    (let
      (
        (current-retention (get current-retention phrase-data))
        (reinforcement-boost u5)
        (new-retention (min-val (+ current-retention reinforcement-boost) MAX_RETENTION_LEVEL))
        (reduced-decay-rate (max-val (- (get decay-rate phrase-data) u1) u1))
      )
      (map-set phrase-knowledge
        { user: user, phrase-id: phrase-id }
        (merge phrase-data {
          current-retention: new-retention,
          decay-rate: reduced-decay-rate,
          consecutive-misses: u0
        })
      )
      (ok true)
    )
    (err ERR_PHRASE_NOT_FOUND)
  )
)

;; title: basic-phrase-retention-decay-simulator
;; version:
;; summary:
;; description:

;; traits
;;

;; token definitions
;;

;; constants
;;

;; data vars
;;

;; data maps
;;

;; public functions
;;

;; read only functions
;;

;; private functions
;;

