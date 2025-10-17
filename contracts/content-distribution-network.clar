;; title: content-distribution-network
;; version: 1.0.0
;; summary: Content Distribution Network for decentralized streaming
;; description: Manages peer-to-peer video distribution using BitTorrent-like protocols

;; Error codes
(define-constant ERR_UNAUTHORIZED (err u1000))
(define-constant ERR_ALREADY_EXISTS (err u1001))
(define-constant ERR_DOESNT_EXIST (err u1002))
(define-constant ERR_INVALID_PARAMETERS (err u1003))

;; Data variables
(define-data-var contract-owner principal tx-sender)

;; Data structures
(define-map contents
  { content-id: (string-ascii 36) }
  {
    creator: principal,
    title: (string-utf8 100),
    description: (string-utf8 500),
    content-hash: (buff 32),
    size-bytes: uint,
    creation-block: uint,
    is-active: bool
  }
)

;; Public functions

;; Add new content to the network
(define-public (add-content 
  (content-id (string-ascii 36)) 
  (title (string-utf8 100)) 
  (description (string-utf8 500))
  (content-hash (buff 32))
  (size-bytes uint))
  (begin
    (asserts! (is-eq tx-sender (var-get contract-owner)) ERR_UNAUTHORIZED)
    (asserts! (is-none (map-get? contents { content-id: content-id })) ERR_ALREADY_EXISTS)
    (map-set contents
      { content-id: content-id }
      {
        creator: tx-sender,
        title: title,
        description: description,
        content-hash: content-hash,
        size-bytes: size-bytes,
        creation-block: u0,
        is-active: true
      }
    )
    (ok content-id)
  )
)

;; Read-only functions

;; Get content details
(define-read-only (get-content-details (content-id (string-ascii 36)))
  (map-get? contents { content-id: content-id })
)

;; Contract owner functions
(define-public (set-contract-owner (new-owner principal))
  (begin
    (asserts! (is-eq tx-sender (var-get contract-owner)) ERR_UNAUTHORIZED)
    (ok (var-set contract-owner new-owner))
  )
)
