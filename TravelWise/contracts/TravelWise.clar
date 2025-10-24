;; TravelWise - Decentralized Travel Experience Platform
;; A comprehensive blockchain-based travel platform that tracks journeys,
;; rewards exploration, and builds traveler communities

;; Contract constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-found (err u101))
(define-constant err-already-exists (err u102))
(define-constant err-unauthorized (err u103))
(define-constant err-invalid-input (err u104))
(define-constant err-insufficient-tokens (err u105))
(define-constant err-trip-not-active (err u106))
(define-constant err-invalid-rating (err u107))

;; Token constants
(define-constant token-name "TravelWise Journey Token")
(define-constant token-symbol "TJT")
(define-constant token-decimals u6)
(define-constant token-max-supply u1400000000000) ;; 1.4 million tokens with 6 decimals

;; Reward amounts (in micro-tokens)
(define-constant reward-destination-visit u55000000) ;; 55 TJT
(define-constant reward-travel-guide u70000000) ;; 70 TJT
(define-constant reward-experience-share u45000000) ;; 45 TJT
(define-constant reward-local-discovery u90000000) ;; 90 TJT
(define-constant reward-travel-mentor u80000000) ;; 80 TJT

;; Data variables
(define-data-var total-supply uint u0)
(define-data-var next-traveler-id uint u1)
(define-data-var next-destination-id uint u1)
(define-data-var next-guide-id uint u1)

;; Token balances
(define-map token-balances principal uint)

;; Destination registry
(define-map destinations
  uint
  {
    name: (string-ascii 64),
    country: (string-ascii 32),
    destination-type: (string-ascii 16), ;; "city", "nature", "beach", "mountain"
    popularity-score: uint, ;; 1-10
    difficulty-level: uint, ;; 1-5
    best-season: (string-ascii 8), ;; "spring", "summer", "fall", "winter"
    average-cost: uint, ;; 1-5 scale
    verified: bool
  }
)

;; Traveler profiles
(define-map traveler-profiles
  principal
  {
    username: (string-ascii 32),
    travel-style: (string-ascii 16), ;; "budget", "luxury", "adventure", "cultural"
    experience-level: uint, ;; 1-10
    destinations-visited: uint,
    trips-completed: uint,
    guides-shared: uint,
    reviews-written: uint,
    local-finds-shared: uint,
    reputation-score: uint,
    join-date: uint,
    last-activity: uint
  }
)

;; Travel trips
(define-map travel-trips
  uint
  {
    traveler: principal,
    destination-id: uint,
    trip-title: (string-ascii 128),
    start-date: uint,
    end-date: uint,
    duration-days: uint,
    travel-companions: uint,
    budget-spent: uint,
    trip-rating: uint, ;; 1-10
    highlights: (string-ascii 400),
    challenges: (string-ascii 300),
    photos-hash: (optional (buff 32)),
    completed: bool
  }
)

;; Travel guides
(define-map travel-guides
  uint
  {
    author: principal,
    destination-id: uint,
    guide-title: (string-ascii 128),
    guide-content: (string-ascii 1200),
    travel-tips: (string-ascii 500),
    recommended-duration: uint,
    budget-estimate: uint,
    best-time-to-visit: (string-ascii 16),
    difficulty-rating: uint, ;; 1-5
    helpfulness-votes: uint,
    publication-date: uint,
    verified: bool
  }
)

;; Local discoveries
(define-map local-discoveries
  uint
  {
    discoverer: principal,
    destination-id: uint,
    discovery-name: (string-ascii 64),
    discovery-type: (string-ascii 32), ;; "restaurant", "attraction", "activity", "accommodation"
    description: (string-ascii 400),
    location-details: (string-ascii 200),
    cost-range: uint, ;; 1-5
    recommendation-score: uint, ;; 1-10
    discovery-date: uint,
    photo-hash: (optional (buff 32)),
    verified: bool
  }
)

;; Travel reviews
(define-map travel-reviews
  { destination-id: uint, reviewer: principal }
  {
    overall-rating: uint, ;; 1-5 stars
    accommodation-rating: uint, ;; 1-5
    transport-rating: uint, ;; 1-5
    food-rating: uint, ;; 1-5
    activities-rating: uint, ;; 1-5
    review-text: (string-ascii 800),
    travel-season: (string-ascii 8),
    visited-duration: uint,
    would-return: bool,
    review-date: uint
  }
)

;; Travel buddies
(define-map travel-buddy-requests
  uint
  {
    requester: principal,
    destination-id: uint,
    travel-dates: (string-ascii 32),
    travel-style: (string-ascii 16),
    group-size: uint,
    budget-range: uint, ;; 1-5
    interests: (string-ascii 200),
    contact-info: (string-ascii 100),
    request-date: uint,
    active: bool
  }
)

;; Travel journals
(define-map travel-journals
  { traveler: principal, journal-date: uint }
  {
    current-location: (string-ascii 64),
    daily-activities: (string-ascii 400),
    cultural-observations: (string-ascii 300),
    local-interactions: (string-ascii 300),
    memorable-moments: (string-ascii 300),
    expenses: uint,
    weather: (string-ascii 32),
    mood-rating: uint ;; 1-10
  }
)

;; Helper function to get or create traveler profile
(define-private (get-or-create-profile (traveler principal))
  (match (map-get? traveler-profiles traveler)
    profile profile
    {
      username: "",
      travel-style: "budget",
      experience-level: u1,
      destinations-visited: u0,
      trips-completed: u0,
      guides-shared: u0,
      reviews-written: u0,
      local-finds-shared: u0,
      reputation-score: u100,
      join-date: stacks-block-height,
      last-activity: stacks-block-height
    }
  )
)

;; Token functions
(define-read-only (get-name)
  (ok token-name)
)

(define-read-only (get-symbol)
  (ok token-symbol)
)

(define-read-only (get-decimals)
  (ok token-decimals)
)

(define-read-only (get-balance (user principal))
  (ok (default-to u0 (map-get? token-balances user)))
)

(define-read-only (get-total-supply)
  (ok (var-get total-supply))
)

(define-private (mint-tokens (recipient principal) (amount uint))
  (let (
    (current-balance (default-to u0 (map-get? token-balances recipient)))
    (new-balance (+ current-balance amount))
    (new-total-supply (+ (var-get total-supply) amount))
  )
    (asserts! (<= new-total-supply token-max-supply) err-invalid-input)
    (map-set token-balances recipient new-balance)
    (var-set total-supply new-total-supply)
    (ok amount)
  )
)

(define-public (transfer (amount uint) (sender principal) (recipient principal) (memo (optional (buff 34))))
  (let (
    (sender-balance (default-to u0 (map-get? token-balances sender)))
  )
    (asserts! (is-eq tx-sender sender) err-unauthorized)
    (asserts! (>= sender-balance amount) err-insufficient-tokens)
    (try! (mint-tokens recipient amount))
    (map-set token-balances sender (- sender-balance amount))
    (print {action: "transfer", sender: sender, recipient: recipient, amount: amount, memo: memo})
    (ok true)
  )
)

;; Destination management
(define-public (add-destination (name (string-ascii 64)) (country (string-ascii 32))
                               (destination-type (string-ascii 16)) (popularity-score uint)
                               (difficulty-level uint) (best-season (string-ascii 8)) (average-cost uint))
  (let (
    (destination-id (var-get next-destination-id))
  )
    (asserts! (> (len name) u0) err-invalid-input)
    (asserts! (> (len country) u0) err-invalid-input)
    (asserts! (> (len destination-type) u0) err-invalid-input)
    (asserts! (and (>= popularity-score u1) (<= popularity-score u10)) err-invalid-input)
    (asserts! (and (>= difficulty-level u1) (<= difficulty-level u5)) err-invalid-input)
    (asserts! (and (>= average-cost u1) (<= average-cost u5)) err-invalid-input)
    
    (map-set destinations destination-id {
      name: name,
      country: country,
      destination-type: destination-type,
      popularity-score: popularity-score,
      difficulty-level: difficulty-level,
      best-season: best-season,
      average-cost: average-cost,
      verified: false
    })
    
    (var-set next-destination-id (+ destination-id u1))
    (print {action: "destination-added", destination-id: destination-id, name: name, country: country})
    (ok destination-id)
  )
)

;; Trip logging
(define-public (log-travel-trip (destination-id uint) (trip-title (string-ascii 128))
                               (duration-days uint) (travel-companions uint) (budget-spent uint)
                               (trip-rating uint) (highlights (string-ascii 400)) (challenges (string-ascii 300)))
  (let (
    (trip-id (var-get next-traveler-id))
    (destination (unwrap! (map-get? destinations destination-id) err-not-found))
    (profile (get-or-create-profile tx-sender))
  )
    (asserts! (> (len trip-title) u0) err-invalid-input)
    (asserts! (> duration-days u0) err-invalid-input)
    (asserts! (and (>= trip-rating u1) (<= trip-rating u10)) err-invalid-input)
    
    (map-set travel-trips trip-id {
      traveler: tx-sender,
      destination-id: destination-id,
      trip-title: trip-title,
      start-date: stacks-block-height,
      end-date: (+ stacks-block-height duration-days),
      duration-days: duration-days,
      travel-companions: travel-companions,
      budget-spent: budget-spent,
      trip-rating: trip-rating,
      highlights: highlights,
      challenges: challenges,
      photos-hash: none,
      completed: true
    })
    
    ;; Update traveler profile
    (map-set traveler-profiles tx-sender
      (merge profile {
        destinations-visited: (+ (get destinations-visited profile) u1),
        trips-completed: (+ (get trips-completed profile) u1),
        experience-level: (+ (get experience-level profile) u1),
        reputation-score: (+ (get reputation-score profile) u10),
        last-activity: stacks-block-height
      })
    )
    
    ;; Award destination visit reward
    (try! (mint-tokens tx-sender reward-destination-visit))
    
    ;; Bonus for high rating trips
    (if (>= trip-rating u8)
      (begin
        (try! (mint-tokens tx-sender u25000000)) ;; 25 TJT bonus
        true
      )
      true
    )
    
    (var-set next-traveler-id (+ trip-id u1))
    (print {action: "travel-trip-logged", trip-id: trip-id, traveler: tx-sender, destination-id: destination-id})
    (ok trip-id)
  )
)

;; Travel guide creation
(define-public (create-travel-guide (destination-id uint) (guide-title (string-ascii 128))
                                   (guide-content (string-ascii 1200)) (travel-tips (string-ascii 500))
                                   (recommended-duration uint) (budget-estimate uint)
                                   (best-time-to-visit (string-ascii 16)) (difficulty-rating uint))
  (let (
    (guide-id (var-get next-guide-id))
    (destination (unwrap! (map-get? destinations destination-id) err-not-found))
    (profile (get-or-create-profile tx-sender))
  )
    (asserts! (> (len guide-title) u0) err-invalid-input)
    (asserts! (> (len guide-content) u0) err-invalid-input)
    (asserts! (> recommended-duration u0) err-invalid-input)
    (asserts! (and (>= difficulty-rating u1) (<= difficulty-rating u5)) err-invalid-input)
    (asserts! (>= (get reputation-score profile) u150) err-unauthorized)
    
    (map-set travel-guides guide-id {
      author: tx-sender,
      destination-id: destination-id,
      guide-title: guide-title,
      guide-content: guide-content,
      travel-tips: travel-tips,
      recommended-duration: recommended-duration,
      budget-estimate: budget-estimate,
      best-time-to-visit: best-time-to-visit,
      difficulty-rating: difficulty-rating,
      helpfulness-votes: u0,
      publication-date: stacks-block-height,
      verified: false
    })
    
    ;; Update author profile
    (map-set traveler-profiles tx-sender
      (merge profile {
        guides-shared: (+ (get guides-shared profile) u1),
        reputation-score: (+ (get reputation-score profile) u20),
        last-activity: stacks-block-height
      })
    )
    
    ;; Award guide creation reward
    (try! (mint-tokens tx-sender reward-travel-guide))
    
    (var-set next-guide-id (+ guide-id u1))
    (print {action: "travel-guide-created", guide-id: guide-id, author: tx-sender, destination-id: destination-id})
    (ok guide-id)
  )
)

;; Local discovery sharing
(define-public (share-local-discovery (destination-id uint) (discovery-name (string-ascii 64))
                                     (discovery-type (string-ascii 32)) (description (string-ascii 400))
                                     (location-details (string-ascii 200)) (cost-range uint)
                                     (recommendation-score uint))
  (let (
    (discovery-id (var-get next-guide-id)) ;; Reuse counter
    (destination (unwrap! (map-get? destinations destination-id) err-not-found))
    (profile (get-or-create-profile tx-sender))
  )
    (asserts! (> (len discovery-name) u0) err-invalid-input)
    (asserts! (> (len discovery-type) u0) err-invalid-input)
    (asserts! (> (len description) u0) err-invalid-input)
    (asserts! (and (>= cost-range u1) (<= cost-range u5)) err-invalid-input)
    (asserts! (and (>= recommendation-score u1) (<= recommendation-score u10)) err-invalid-input)
    
    (map-set local-discoveries discovery-id {
      discoverer: tx-sender,
      destination-id: destination-id,
      discovery-name: discovery-name,
      discovery-type: discovery-type,
      description: description,
      location-details: location-details,
      cost-range: cost-range,
      recommendation-score: recommendation-score,
      discovery-date: stacks-block-height,
      photo-hash: none,
      verified: false
    })
    
    ;; Update discoverer profile
    (map-set traveler-profiles tx-sender
      (merge profile {
        local-finds-shared: (+ (get local-finds-shared profile) u1),
        reputation-score: (+ (get reputation-score profile) u15),
        last-activity: stacks-block-height
      })
    )
    
    ;; Award local discovery reward
    (try! (mint-tokens tx-sender reward-local-discovery))
    
    (var-set next-guide-id (+ discovery-id u1))
    (print {action: "local-discovery-shared", discovery-id: discovery-id, discoverer: tx-sender, name: discovery-name})
    (ok discovery-id)
  )
)

;; Travel review system
(define-public (write-travel-review (destination-id uint) (overall-rating uint) (accommodation-rating uint)
                                   (transport-rating uint) (food-rating uint) (activities-rating uint)
                                   (review-text (string-ascii 800)) (travel-season (string-ascii 8))
                                   (visited-duration uint) (would-return bool))
  (let (
    (destination (unwrap! (map-get? destinations destination-id) err-not-found))
    (profile (get-or-create-profile tx-sender))
  )
    (asserts! (and (>= overall-rating u1) (<= overall-rating u5)) err-invalid-rating)
    (asserts! (and (>= accommodation-rating u1) (<= accommodation-rating u5)) err-invalid-rating)
    (asserts! (and (>= transport-rating u1) (<= transport-rating u5)) err-invalid-rating)
    (asserts! (and (>= food-rating u1) (<= food-rating u5)) err-invalid-rating)
    (asserts! (and (>= activities-rating u1) (<= activities-rating u5)) err-invalid-rating)
    (asserts! (> (len review-text) u0) err-invalid-input)
    (asserts! (> visited-duration u0) err-invalid-input)
    (asserts! (is-none (map-get? travel-reviews {destination-id: destination-id, reviewer: tx-sender})) err-already-exists)
    
    (map-set travel-reviews {destination-id: destination-id, reviewer: tx-sender} {
      overall-rating: overall-rating,
      accommodation-rating: accommodation-rating,
      transport-rating: transport-rating,
      food-rating: food-rating,
      activities-rating: activities-rating,
      review-text: review-text,
      travel-season: travel-season,
      visited-duration: visited-duration,
      would-return: would-return,
      review-date: stacks-block-height
    })
    
    ;; Update reviewer profile
    (map-set traveler-profiles tx-sender
      (merge profile {
        reviews-written: (+ (get reviews-written profile) u1),
        reputation-score: (+ (get reputation-score profile) u8),
        last-activity: stacks-block-height
      })
    )
    
    ;; Award experience sharing reward
    (try! (mint-tokens tx-sender reward-experience-share))
    
    (print {action: "travel-review-written", destination-id: destination-id, reviewer: tx-sender, rating: overall-rating})
    (ok true)
  )
)

;; Travel journal logging
(define-public (log-travel-journal (current-location (string-ascii 64)) (daily-activities (string-ascii 400))
                                  (cultural-observations (string-ascii 300)) (local-interactions (string-ascii 300))
                                  (memorable-moments (string-ascii 300)) (expenses uint)
                                  (weather (string-ascii 32)) (mood-rating uint))
  (let (
    (journal-date (/ stacks-block-height u144)) ;; Daily grouping
    (profile (get-or-create-profile tx-sender))
  )
    (asserts! (> (len current-location) u0) err-invalid-input)
    (asserts! (and (>= mood-rating u1) (<= mood-rating u10)) err-invalid-input)
    
    (map-set travel-journals {traveler: tx-sender, journal-date: journal-date} {
      current-location: current-location,
      daily-activities: daily-activities,
      cultural-observations: cultural-observations,
      local-interactions: local-interactions,
      memorable-moments: memorable-moments,
      expenses: expenses,
      weather: weather,
      mood-rating: mood-rating
    })
    
    ;; Update profile
    (map-set traveler-profiles tx-sender
      (merge profile {
        reputation-score: (+ (get reputation-score profile) u3),
        last-activity: stacks-block-height
      })
    )
    
    ;; Small reward for journaling
    (try! (mint-tokens tx-sender u12000000)) ;; 12 TJT
    
    (print {action: "travel-journal-logged", traveler: tx-sender, location: current-location})
    (ok true)
  )
)

;; Read-only functions
(define-read-only (get-traveler-profile (traveler principal))
  (map-get? traveler-profiles traveler)
)

(define-read-only (get-destination (destination-id uint))
  (map-get? destinations destination-id)
)

(define-read-only (get-travel-trip (trip-id uint))
  (map-get? travel-trips trip-id)
)

(define-read-only (get-travel-guide (guide-id uint))
  (map-get? travel-guides guide-id)
)

(define-read-only (get-local-discovery (discovery-id uint))
  (map-get? local-discoveries discovery-id)
)

(define-read-only (get-travel-review (destination-id uint) (reviewer principal))
  (map-get? travel-reviews {destination-id: destination-id, reviewer: reviewer})
)

(define-read-only (get-travel-journal (traveler principal) (journal-date uint))
  (map-get? travel-journals {traveler: traveler, journal-date: journal-date})
)

(define-read-only (get-buddy-request (request-id uint))
  (map-get? travel-buddy-requests request-id)
)

;; Admin functions
(define-public (verify-destination (destination-id uint))
  (let (
    (destination (unwrap! (map-get? destinations destination-id) err-not-found))
  )
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (map-set destinations destination-id (merge destination {verified: true}))
    (print {action: "destination-verified", destination-id: destination-id})
    (ok true)
  )
)

(define-public (update-traveler-username (new-username (string-ascii 32)))
  (let (
    (profile (get-or-create-profile tx-sender))
  )
    (asserts! (> (len new-username) u0) err-invalid-input)
    (map-set traveler-profiles tx-sender (merge profile {username: new-username}))
    (print {action: "traveler-username-updated", traveler: tx-sender, username: new-username})
    (ok true)
  )
)