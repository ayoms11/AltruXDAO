;; AltruX DAO
;; Decentralized philanthropic coordination platform where donors
;; coordinate charitable donations through democratic voting

;; Token definitions  
(define-fungible-token altrux-token)

;; Error constants
(define-constant err-not-donor (err u401))
(define-constant err-initiative-not-found (err u402))
(define-constant err-polling-closed (err u403))
(define-constant err-insufficient-donations (err u404))
(define-constant err-vote-already-cast (err u405))
(define-constant err-still-voting (err u406))
(define-constant err-initiative-finalized (err u407))
(define-constant err-initiative-rejected (err u408))

;; Data variables
(define-data-var initiative-index uint u0)

;; Data maps
(define-map donor-registry principal bool)

(define-map charitable-initiatives
  uint
  {
    organizer: principal,
    donation-amount: uint,
    charity-recipient: principal,
    favor-votes: uint,
    against-votes: uint,
    polling-end: uint,
    disbursed: bool
  }
)

(define-map donor-ballots { initiative-id: uint, donor: principal } bool)

;; Public functions

;; Register as a verified donor in the AltruX DAO
(define-public (register-donor)
  (begin
    (map-set donor-registry tx-sender true)
    (ok true)
  )
)

;; Make a donation by minting charity tokens
(define-public (make-donation (amount uint))
  (begin
    (asserts! (is-donor tx-sender) err-not-donor)
    (ft-mint? altrux-token amount tx-sender)
  )
)

;; Launch a new charitable initiative for community voting
(define-public (launch-initiative (donation-amount uint) (charity-recipient principal))
  (let ((initiative-id (+ (var-get initiative-index) u1)))
    (asserts! (is-donor tx-sender) err-not-donor)
    (map-set charitable-initiatives initiative-id {
      organizer: tx-sender,
      donation-amount: donation-amount,
      charity-recipient: charity-recipient,
      favor-votes: u0,
      against-votes: u0,
      polling-end: (+ stacks-block-height u144), ;; ~24 hours voting period
      disbursed: false
    })
    (var-set initiative-index initiative-id)
    (ok initiative-id)
  )
)

;; Cast a vote on a charitable initiative
(define-public (cast-ballot (initiative-id uint) (in-favor bool))
  (let ((initiative (unwrap! (map-get? charitable-initiatives initiative-id) err-initiative-not-found)))
    (asserts! (is-donor tx-sender) err-not-donor)
    (asserts! (< stacks-block-height (get polling-end initiative)) err-polling-closed)
    (asserts! (is-none (map-get? donor-ballots { initiative-id: initiative-id, donor: tx-sender })) err-vote-already-cast)
    
    ;; Record the vote
    (map-set donor-ballots { initiative-id: initiative-id, donor: tx-sender } true)
    
    ;; Update vote counts
    (if in-favor
      (map-set charitable-initiatives initiative-id 
        (merge initiative { favor-votes: (+ (get favor-votes initiative) u1) }))
      (map-set charitable-initiatives initiative-id 
        (merge initiative { against-votes: (+ (get against-votes initiative) u1) }))
    )
    (ok true)
  )
)

;; Disburse funds to approved charitable initiatives
(define-public (disburse-funds (initiative-id uint))
  (let ((initiative (unwrap! (map-get? charitable-initiatives initiative-id) err-initiative-not-found)))
    (asserts! (>= stacks-block-height (get polling-end initiative)) err-still-voting)
    (asserts! (not (get disbursed initiative)) err-initiative-finalized)
    (asserts! (> (get favor-votes initiative) (get against-votes initiative)) err-initiative-rejected)
    (asserts! (>= (ft-get-balance altrux-token (as-contract tx-sender)) (get donation-amount initiative)) err-insufficient-donations)
    
    ;; Transfer funds to charity recipient
    (try! (as-contract (ft-transfer? altrux-token (get donation-amount initiative) tx-sender (get charity-recipient initiative))))
    
    ;; Mark initiative as disbursed
    (map-set charitable-initiatives initiative-id (merge initiative { disbursed: true }))
    (ok true)
  )
)

;; Read-only functions

;; Check if an address is a registered donor
(define-read-only (is-donor (philanthropist principal))
  (default-to false (map-get? donor-registry philanthropist))
)

;; Get the total balance of the AltruX DAO treasury
(define-read-only (get-altrux-balance)
  (ft-get-balance altrux-token (as-contract tx-sender))
)

;; Get the status and details of a charitable initiative
(define-read-only (get-initiative-status (initiative-id uint))
  (map-get? charitable-initiatives initiative-id)
)

;; Get the current initiative counter
(define-read-only (get-current-initiative-index)
  (var-get initiative-index)
)

;; Check if a donor has voted on a specific initiative
(define-read-only (has-voted (initiative-id uint) (donor principal))
  (is-some (map-get? donor-ballots { initiative-id: initiative-id, donor: donor }))
)