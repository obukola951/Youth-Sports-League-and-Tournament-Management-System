;; Youth Sports League Management - Core League Contract
;; Handles league creation, governance, and coordination with other contracts

;; Constants
(define-constant CONTRACT-OWNER tx-sender)
(define-constant ERR-NOT-AUTHORIZED (err u100))
(define-constant ERR-INVALID-INPUT (err u101))
(define-constant ERR-NOT-FOUND (err u102))
(define-constant ERR-ALREADY-EXISTS (err u103))
(define-constant ERR-LEAGUE-FULL (err u104))

;; Data Variables
(define-data-var league-counter uint u0)
(define-data-var season-active bool false)

;; Data Maps
(define-map leagues
  { league-id: uint }
  {
    name: (string-ascii 50),
    admin: principal,
    max-teams: uint,
    current-teams: uint,
    registration-open: bool,
    season-start: uint,
    season-end: uint,
    created-at: uint
  }
)

(define-map league-admins
  { league-id: uint, admin: principal }
  { authorized: bool }
)

(define-map league-settings
  { league-id: uint }
  {
    min-players-per-team: uint,
    max-players-per-team: uint,
    min-age: uint,
    max-age: uint,
    registration-fee: uint,
    game-duration: uint
  }
)

;; Read-only functions
(define-read-only (get-league (league-id uint))
  (map-get? leagues { league-id: league-id })
)

(define-read-only (get-league-settings (league-id uint))
  (map-get? league-settings { league-id: league-id })
)

(define-read-only (is-league-admin (league-id uint) (admin principal))
  (default-to false
    (get authorized (map-get? league-admins { league-id: league-id, admin: admin }))
  )
)

(define-read-only (get-total-leagues)
  (var-get league-counter)
)

(define-read-only (is-season-active)
  (var-get season-active)
)

(define-read-only (is-registration-open (league-id uint))
  (match (get-league league-id)
    league-data (get registration-open league-data)
    false
  )
)

;; Private functions
(define-private (is-valid-league-name (name (string-ascii 50)))
  (and
    (> (len name) u0)
    (<= (len name) u50)
  )
)

(define-private (is-valid-team-count (max-teams uint))
  (and
    (>= max-teams u4)
    (<= max-teams u32)
  )
)

(define-private (is-valid-age-range (min-age uint) (max-age uint))
  (and
    (>= min-age u5)
    (<= max-age u18)
    (< min-age max-age)
  )
)

(define-private (is-valid-player-count (min-players uint) (max-players uint))
  (and
    (>= min-players u8)
    (<= max-players u25)
    (< min-players max-players)
  )
)

;; Public functions
(define-public (create-league
  (name (string-ascii 50))
  (max-teams uint)
  (season-start uint)
  (season-end uint)
)
  (let
    (
      (new-league-id (+ (var-get league-counter) u1))
      (current-time (unwrap! (get-block-info? time u0) ERR-INVALID-INPUT))
    )
    (asserts! (is-valid-league-name name) ERR-INVALID-INPUT)
    (asserts! (is-valid-team-count max-teams) ERR-INVALID-INPUT)
    (asserts! (> season-start current-time) ERR-INVALID-INPUT)
    (asserts! (> season-end season-start) ERR-INVALID-INPUT)

    (map-set leagues
      { league-id: new-league-id }
      {
        name: name,
        admin: tx-sender,
        max-teams: max-teams,
        current-teams: u0,
        registration-open: true,
        season-start: season-start,
        season-end: season-end,
        created-at: current-time
      }
    )

    (map-set league-admins
      { league-id: new-league-id, admin: tx-sender }
      { authorized: true }
    )

    ;; Set default league settings
    (map-set league-settings
      { league-id: new-league-id }
      {
        min-players-per-team: u11,
        max-players-per-team: u18,
        min-age: u8,
        max-age: u16,
        registration-fee: u50,
        game-duration: u90
      }
    )

    (var-set league-counter new-league-id)
    (ok new-league-id)
  )
)

(define-public (add-league-admin (league-id uint) (new-admin principal))
  (let
    (
      (league-data (unwrap! (get-league league-id) ERR-NOT-FOUND))
    )
    (asserts! (is-league-admin league-id tx-sender) ERR-NOT-AUTHORIZED)

    (map-set league-admins
      { league-id: league-id, admin: new-admin }
      { authorized: true }
    )
    (ok true)
  )
)

(define-public (remove-league-admin (league-id uint) (admin principal))
  (let
    (
      (league-data (unwrap! (get-league league-id) ERR-NOT-FOUND))
    )
    (asserts! (is-league-admin league-id tx-sender) ERR-NOT-AUTHORIZED)
    (asserts! (not (is-eq admin (get admin league-data))) ERR-NOT-AUTHORIZED)

    (map-delete league-admins { league-id: league-id, admin: admin })
    (ok true)
  )
)

(define-public (update-league-settings
  (league-id uint)
  (min-players uint)
  (max-players uint)
  (min-age uint)
  (max-age uint)
  (registration-fee uint)
  (game-duration uint)
)
  (let
    (
      (league-data (unwrap! (get-league league-id) ERR-NOT-FOUND))
    )
    (asserts! (is-league-admin league-id tx-sender) ERR-NOT-AUTHORIZED)
    (asserts! (is-valid-player-count min-players max-players) ERR-INVALID-INPUT)
    (asserts! (is-valid-age-range min-age max-age) ERR-INVALID-INPUT)
    (asserts! (> registration-fee u0) ERR-INVALID-INPUT)
    (asserts! (and (>= game-duration u60) (<= game-duration u120)) ERR-INVALID-INPUT)

    (map-set league-settings
      { league-id: league-id }
      {
        min-players-per-team: min-players,
        max-players-per-team: max-players,
        min-age: min-age,
        max-age: max-age,
        registration-fee: registration-fee,
        game-duration: game-duration
      }
    )
    (ok true)
  )
)

(define-public (toggle-registration (league-id uint))
  (let
    (
      (league-data (unwrap! (get-league league-id) ERR-NOT-FOUND))
      (current-status (get registration-open league-data))
    )
    (asserts! (is-league-admin league-id tx-sender) ERR-NOT-AUTHORIZED)

    (map-set leagues
      { league-id: league-id }
      (merge league-data { registration-open: (not current-status) })
    )
    (ok (not current-status))
  )
)

(define-public (increment-team-count (league-id uint))
  (let
    (
      (league-data (unwrap! (get-league league-id) ERR-NOT-FOUND))
      (current-count (get current-teams league-data))
      (max-count (get max-teams league-data))
    )
    (asserts! (< current-count max-count) ERR-LEAGUE-FULL)

    (map-set leagues
      { league-id: league-id }
      (merge league-data { current-teams: (+ current-count u1) })
    )
    (ok (+ current-count u1))
  )
)

(define-public (decrement-team-count (league-id uint))
  (let
    (
      (league-data (unwrap! (get-league league-id) ERR-NOT-FOUND))
      (current-count (get current-teams league-data))
    )
    (asserts! (> current-count u0) ERR-INVALID-INPUT)

    (map-set leagues
      { league-id: league-id }
      (merge league-data { current-teams: (- current-count u1) })
    )
    (ok (- current-count u1))
  )
)

(define-public (start-season)
  (begin
    (asserts! (is-eq tx-sender CONTRACT-OWNER) ERR-NOT-AUTHORIZED)
    (var-set season-active true)
    (ok true)
  )
)

(define-public (end-season)
  (begin
    (asserts! (is-eq tx-sender CONTRACT-OWNER) ERR-NOT-AUTHORIZED)
    (var-set season-active false)
    (ok true)
  )
)

;; Emergency functions
(define-public (emergency-pause-league (league-id uint))
  (let
    (
      (league-data (unwrap! (get-league league-id) ERR-NOT-FOUND))
    )
    (asserts! (or (is-eq tx-sender CONTRACT-OWNER) (is-league-admin league-id tx-sender)) ERR-NOT-AUTHORIZED)

    (map-set leagues
      { league-id: league-id }
      (merge league-data { registration-open: false })
    )
    (ok true)
  )
)
