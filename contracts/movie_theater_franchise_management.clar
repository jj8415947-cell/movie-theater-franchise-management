;; title: movie_theater_franchise_management
;; version: 1.0.0
;; summary: Smart contract for Movie Theater Franchise Management

(define-constant CONTRACT-OWNER tx-sender)
(define-constant ERR-NOT-FOUND u404)
(define-constant ERR-UNAUTHORIZED u401)
(define-constant ERR-INVALID-INPUT u400)
(define-constant ERR-INSUFFICIENT-FUNDS u402)
(define-constant ERR-FRANCHISE-EXISTS u409)

(define-data-var total-franchises uint u0)
(define-data-var franchise-fee uint u50000000)

(define-map franchises
  { franchise-id: uint }
  { owner: principal, location: (string-ascii 100), established: uint, revenue: uint }
)

(define-map franchise-managers
  { franchise-id: uint, manager: principal }
  { active: bool }
)

(define-map theater-screens
  { franchise-id: uint, screen-id: uint }
  { name: (string-ascii 50), seats: uint, active: bool }
)

(define-map ticket-sales
  { franchise-id: uint, date: uint }
  { amount: uint, tickets-sold: uint }
)

(define-public (register-franchise (location (string-ascii 100)))
  (let ((franchise-id (+ (var-get total-franchises) u1)))
    (if (>= (stx-get-balance tx-sender) (var-get franchise-fee))
      (begin
        (map-set franchises
          { franchise-id: franchise-id }
          { owner: tx-sender, location: location, established: burn-block-height, revenue: u0 }
        )
        (var-set total-franchises franchise-id)
        (ok franchise-id)
      )
      (err ERR-INSUFFICIENT-FUNDS)
    )
  )
)

(define-public (add-manager (franchise-id uint) (manager principal))
  (let ((franchise (map-get? franchises { franchise-id: franchise-id })))
    (match franchise
      franchise-data
      (if (is-eq (get owner franchise-data) tx-sender)
        (begin
          (map-set franchise-managers
            { franchise-id: franchise-id, manager: manager }
            { active: true }
          )
          (ok true)
        )
        (err ERR-UNAUTHORIZED)
      )
      (err ERR-NOT-FOUND)
    )
  )
)

(define-public (add-screen (franchise-id uint) (screen-id uint) (name (string-ascii 50)) (seats uint))
  (let ((franchise (map-get? franchises { franchise-id: franchise-id })))
    (match franchise
      franchise-data
      (if (is-eq (get owner franchise-data) tx-sender)
        (begin
          (map-set theater-screens
            { franchise-id: franchise-id, screen-id: screen-id }
            { name: name, seats: seats, active: true }
          )
          (ok screen-id)
        )
        (err ERR-UNAUTHORIZED)
      )
      (err ERR-NOT-FOUND)
    )
  )
)

(define-public (record-ticket-sale (franchise-id uint) (amount uint) (tickets-sold uint))
  (let ((manager-check (map-get? franchise-managers { franchise-id: franchise-id, manager: tx-sender })))
    (if (is-some manager-check)
      (begin
        (map-set ticket-sales
          { franchise-id: franchise-id, date: burn-block-height }
          { amount: amount, tickets-sold: tickets-sold }
        )
        (ok true)
      )
      (err ERR-UNAUTHORIZED)
    )
  )
)

(define-read-only (get-franchise (franchise-id uint))
  (map-get? franchises { franchise-id: franchise-id })
)

(define-read-only (get-screen (franchise-id uint) (screen-id uint))
  (map-get? theater-screens { franchise-id: franchise-id, screen-id: screen-id })
)

(define-read-only (get-total-franchises)
  (ok (var-get total-franchises))
)
