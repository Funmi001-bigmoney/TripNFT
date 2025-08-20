;; TripNFT - Location-based NFT minting for travel proof-of-visit
;; Contract allows travelers to mint NFTs as digital souvenirs for locations they visit

(define-non-fungible-token trip-nft uint)

;; Storage
(define-map locations uint {
  name: (string-ascii 50),
  latitude: int,
  longitude: int,
  country: (string-ascii 30),
  minted-at: uint
})

(define-map user-visits principal (list 100 uint))
(define-data-var next-token-id uint u1)
(define-data-var contract-owner principal tx-sender)

;; Constants
(define-constant ERR-NOT-AUTHORIZED (err u401))
(define-constant ERR-LOCATION-EXISTS (err u402))
(define-constant ERR-INVALID-COORDINATES (err u403))
(define-constant ERR-TOKEN-NOT-FOUND (err u404))
(define-constant ERR-ALREADY-VISITED (err u405))
;; Added new error constants for input validation
(define-constant ERR-INVALID-LOCATION-NAME (err u406))
(define-constant ERR-INVALID-COUNTRY (err u407))
(define-constant ERR-INVALID-TOKEN-ID (err u408))

;; Private functions
(define-private (is-valid-coordinates (lat int) (lng int))
  (and 
    (>= lat -90000000) 
    (<= lat 90000000)
    (>= lng -180000000) 
    (<= lng 180000000)))

;; Added input validation functions
(define-private (is-valid-location-name (name (string-ascii 50)))
  (and (> (len name) u0) (<= (len name) u50)))

(define-private (is-valid-country (country (string-ascii 30)))
  (and (> (len country) u0) (<= (len country) u30)))

(define-private (is-valid-token-id (token-id uint))
  (and (> token-id u0) (< token-id (var-get next-token-id))))

;; Public functions
(define-public (mint-trip-nft (location-name (string-ascii 50)) (latitude int) (longitude int) (country (string-ascii 30)))
  (let ((token-id (var-get next-token-id))
        (user-visits-list (default-to (list) (map-get? user-visits tx-sender))))
    ;; Added input validation checks
    (asserts! (is-valid-location-name location-name) ERR-INVALID-LOCATION-NAME)
    (asserts! (is-valid-country country) ERR-INVALID-COUNTRY)
    (asserts! (is-valid-coordinates latitude longitude) ERR-INVALID-COORDINATES)
    (asserts! (is-none (map-get? locations token-id)) ERR-LOCATION-EXISTS)

    (try! (nft-mint? trip-nft token-id tx-sender))

    (map-set locations token-id {
      name: location-name,
      latitude: latitude,
      longitude: longitude,
      country: country,
      minted-at: block-height
    })

    (map-set user-visits tx-sender (unwrap! (as-max-len? (append user-visits-list token-id) u100) ERR-ALREADY-VISITED))
    (var-set next-token-id (+ token-id u1))
    (ok token-id)))

(define-public (transfer-nft (token-id uint) (sender principal) (recipient principal))
  (begin
    ;; Added input validation for token-id and recipient
    (asserts! (is-valid-token-id token-id) ERR-INVALID-TOKEN-ID)
    (asserts! (not (is-eq recipient 'SP000000000000000000002Q6VF78)) ERR-NOT-AUTHORIZED)
    (asserts! (is-eq tx-sender sender) ERR-NOT-AUTHORIZED)
    (nft-transfer? trip-nft token-id sender recipient)))