;; title: creator-monetization-gateway
;; version: 1.0.0
;; summary: Monetization system for decentralized content creators
;; description: Enables flexible monetization models including subscriptions, pay-per-view, and donations

;; Error codes
(define-constant ERR_UNAUTHORIZED (err u2000))
(define-constant ERR_ALREADY_EXISTS (err u2001))
(define-constant ERR_DOESNT_EXIST (err u2002))
(define-constant ERR_INVALID_PARAMETERS (err u2004))

;; Monetization models
(define-constant MONETIZATION_FREE u0)
(define-constant MONETIZATION_ONE_TIME_PAYMENT u1)
(define-constant MONETIZATION_SUBSCRIPTION u2)
(define-constant MONETIZATION_PAY_PER_VIEW u3)
(define-constant MONETIZATION_DONATION_BASED u4)

;; Variables
(define-data-var contract-owner principal tx-sender)
(define-data-var platform-fee-percentage uint u5) ;; 5% platform fee

;; Data structures
(define-map creators
  { creator-id: principal }
  {
    username: (string-ascii 30),
    display-name: (string-utf8 50),
    bio: (string-utf8 500),
    created-at: uint,
    total-earnings: uint,
    payment-address: principal,
    is-verified: bool
  }
)

;; Content monetization settings
(define-map content-monetization
  { content-id: (string-ascii 36) }
  {
    creator: principal,
    monetization-model: uint,
    price: uint,
    subscription-period: uint,
    is-active: bool
  }
)

;; Public functions

;; Register as a creator
(define-public (register-creator 
  (username (string-ascii 30)) 
  (display-name (string-utf8 50))
  (bio (string-utf8 500))
  (payment-address principal))
  (begin
    ;; Check if creator profile already exists
    (asserts! (is-none (map-get? creators { creator-id: tx-sender })) ERR_ALREADY_EXISTS)
    
    ;; Create creator profile
    (map-set creators
      { creator-id: tx-sender }
      {
        username: username,
        display-name: display-name,
        bio: bio,
        created-at: u0,
        total-earnings: u0,
        payment-address: payment-address,
        is-verified: false
      }
    )
    
    (ok tx-sender)
  )
)

;; Set monetization model for content
(define-public (set-content-monetization
  (content-id (string-ascii 36))
  (monetization-model uint)
  (price uint)
  (subscription-period uint))
  (begin
    ;; Validate parameters
    (asserts! (or (is-eq monetization-model MONETIZATION_FREE)
                  (is-eq monetization-model MONETIZATION_ONE_TIME_PAYMENT)
                  (is-eq monetization-model MONETIZATION_SUBSCRIPTION)
                  (is-eq monetization-model MONETIZATION_PAY_PER_VIEW)
                  (is-eq monetization-model MONETIZATION_DONATION_BASED))
             ERR_INVALID_PARAMETERS)
    
    ;; Set monetization details
    (map-set content-monetization
      { content-id: content-id }
      {
        creator: tx-sender,
        monetization-model: monetization-model,
        price: price,
        subscription-period: subscription-period,
        is-active: true
      }
    )
    
    (ok true)
  )
)

;; Read-only functions

;; Get creator profile
(define-read-only (get-creator-profile (creator principal))
  (map-get? creators { creator-id: creator })
)

;; Get content monetization settings
(define-read-only (get-content-monetization-details (content-id (string-ascii 36)))
  (map-get? content-monetization { content-id: content-id })
)

;; Contract owner functions
(define-public (set-contract-owner (new-owner principal))
  (begin
    (asserts! (is-eq tx-sender (var-get contract-owner)) ERR_UNAUTHORIZED)
    (ok (var-set contract-owner new-owner))
  )
)

(define-public (set-platform-fee (new-fee-percentage uint))
  (begin
    (asserts! (is-eq tx-sender (var-get contract-owner)) ERR_UNAUTHORIZED)
    (asserts! (<= new-fee-percentage u25) ERR_INVALID_PARAMETERS)  ;; Max fee 25%
    (ok (var-set platform-fee-percentage new-fee-percentage))
  )
)
