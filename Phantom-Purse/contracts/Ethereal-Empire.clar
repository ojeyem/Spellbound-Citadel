;; MysticHaven - Enchanted Realm Treasury Protocol
;; A fantasy-themed DeFi protocol featuring:
;; - Mystical essence tokens and enchanter emblems
;; - Council of Elders governance system
;; - Crystal chamber accumulation and mana generation
;; - Multi-archmage authority
;; - Magical resource distribution

;; ===================================
;; CONSTANTS AND ERROR CODES
;; ===================================

;; Error codes
(define-constant ERR-FORBIDDEN-SPELL (err u100))
(define-constant ERR-ESSENCE-BOUND (err u101))
(define-constant ERR-ESSENCE-UNBOUND (err u102))
(define-constant ERR-INVALID-ENCHANTMENT (err u103))
(define-constant ERR-ESSENCE-DEPLETED (err u104))
(define-constant ERR-INVALID-SIGIL (err u105))
(define-constant ERR-REALM-SEALED (err u106))
(define-constant ERR-INVALID-DECREE (err u107))
(define-constant ERR-DECREE-EXPIRED (err u108))
(define-constant ERR-DECREE-SEALED (err u109))
(define-constant ERR-MIN-DELIBERATION (err u110))

;; Realm constants
(define-constant GRAND-ARCHMAGE tx-sender)
(define-constant ESSENCE-PRECISION u8)
(define-constant MIN-DELIBERATION-TIME u1440) ;; ~1 day in blocks
(define-constant MANA-GENERATION-RATE u100) ;; Basis points (1%)
(define-constant MIN-CRYSTAL-INVESTMENT u1000000) ;; 1 Essence token (with 6 decimals)

;; ===================================
;; DATA VARIABLES
;; ===================================

;; Realm state
(define-data-var realm-sealed bool false)
(define-data-var total-crystals-channeled uint u0)
(define-data-var decree-counter uint u0)
(define-data-var elder-majority uint u5000) ;; 50% in basis points

;; ===================================
;; TOKEN DEFINITIONS
;; ===================================

;; Define fungible token for mystical essence
(define-fungible-token mystical-essence)

;; Define NFT for enchanter emblems
(define-non-fungible-token enchanter-emblem uint)

;; ===================================
;; DATA MAPS
;; ===================================

;; Crystal chamber investments
(define-map crystal-chambers
  principal
  {
    amount: uint,
    channeled-at: uint,
    last-mana-harvest: uint
  }
)

;; Council decrees (governance)
(define-map decrees
  uint
  {
    petitioner: principal,
    title: (string-ascii 50),
    description: (string-ascii 500),
    blessings: uint,
    rejections: uint,
    proclamation-block: uint,
    expiration-block: uint,
    enacted: bool,
    spell-contract: principal,
    spell-incantation: (string-ascii 50)
  }
)

;; Decree attestations
(define-map attestations
  { decree-id: uint, enchanter: principal }
  { blessing: bool, influence: uint }
)

;; Authorized archmages for realm operations
(define-map authorized-archmages
  principal
  bool
)

;; Enchanter emblem collections
(define-map enchanter-emblems
  principal
  (list 100 uint)
)

;; Emblem enchantment records
(define-map emblem-records
  uint
  {
    enchanter: principal,
    crystals-channeled: uint,
    enchantment-time: uint
  }
)

;; ===================================
;; PRIVATE HELPER FUNCTIONS
;; ===================================

(define-private (is-grand-archmage (caster principal))
  (is-eq caster GRAND-ARCHMAGE)
)

(define-private (is-authorized-archmage (caster principal))
  (default-to false (map-get? authorized-archmages caster))
)

(define-private (calculate-mana (crystal-amount uint) (cycles-passed uint))
  ;; Mana generation: (amount * cycles * rate) / 10000
  (/ (* (* crystal-amount cycles-passed) MANA-GENERATION-RATE) u10000)
)

(define-private (is-valid-sigil (sigil principal))
  (is-standard sigil)
)

(define-private (get-current-block-height)
  burn-block-height
)

;; ===================================
;; READ-ONLY FUNCTIONS
;; ===================================

(define-read-only (get-realm-details)
  {
    name: "MysticHaven Protocol",
    version: "1.0.0",
    sealed: (var-get realm-sealed),
    total-crystals-channeled: (var-get total-crystals-channeled),
    elder-majority: (var-get elder-majority)
  }
)

(define-read-only (get-enchanter-chamber (enchanter principal))
  (map-get? crystal-chambers enchanter)
)

(define-read-only (get-essence-balance (enchanter principal))
  (ft-get-balance mystical-essence enchanter)
)

(define-read-only (get-total-essence)
  (ft-get-supply mystical-essence)
)

(define-read-only (get-decree (decree-id uint))
  (map-get? decrees decree-id)
)

(define-read-only (get-attestation (decree-id uint) (enchanter principal))
  (map-get? attestations { decree-id: decree-id, enchanter: enchanter })
)

(define-read-only (calculate-enchanter-mana (enchanter principal))
  (let (
    (chamber-info (map-get? crystal-chambers enchanter))
    (current-block (get-current-block-height))
  )
    (match chamber-info
      chamber-data
      (let (
        (cycles-passed (- current-block (get last-mana-harvest chamber-data)))
        (crystal-amount (get amount chamber-data))
      )
        (calculate-mana crystal-amount cycles-passed)
      )
      u0
    )
  )
)

(define-read-only (get-enchanter-emblems (enchanter principal))
  (default-to (list) (map-get? enchanter-emblems enchanter))
)

(define-read-only (get-emblem-record (emblem-id uint))
  (map-get? emblem-records emblem-id)
)

;; ===================================
;; ADMIN FUNCTIONS
;; ===================================

(define-public (seal-realm (sealed bool))
  (begin
    (asserts! (is-grand-archmage tx-sender) ERR-FORBIDDEN-SPELL)
    (var-set realm-sealed sealed)
    (print { action: "realm-seal-changed", sealed: sealed })
    (ok true)
  )
)

(define-public (bestow-archmage-power (archmage principal))
  (begin
    (asserts! (is-grand-archmage tx-sender) ERR-FORBIDDEN-SPELL)
    (asserts! (is-valid-sigil archmage) ERR-INVALID-SIGIL)
    (map-set authorized-archmages archmage true)
    (print { action: "archmage-empowered", archmage: archmage })
    (ok true)
  )
)

(define-public (revoke-archmage-power (archmage principal))
  (begin
    (asserts! (is-grand-archmage tx-sender) ERR-FORBIDDEN-SPELL)
    (map-delete authorized-archmages archmage)
    (print { action: "archmage-stripped", archmage: archmage })
    (ok true)
  )
)

(define-public (adjust-elder-majority (new-majority uint))
  (begin
    (asserts! (or (is-grand-archmage tx-sender) (is-authorized-archmage tx-sender)) ERR-FORBIDDEN-SPELL)
    (asserts! (and (>= new-majority u1000) (<= new-majority u10000)) ERR-INVALID-ENCHANTMENT)
    (var-set elder-majority new-majority)
    (print { action: "elder-majority-adjusted", majority: new-majority })
    (ok true)
  )
)

;; ===================================
;; TOKEN FUNCTIONS
;; ===================================

(define-public (conjure-essence (recipient principal) (amount uint))
  (begin
    (asserts! (or (is-grand-archmage tx-sender) (is-authorized-archmage tx-sender)) ERR-FORBIDDEN-SPELL)
    (asserts! (> amount u0) ERR-INVALID-ENCHANTMENT)
    (asserts! (is-valid-sigil recipient) ERR-INVALID-SIGIL)
    (ft-mint? mystical-essence amount recipient)
  )
)

(define-public (transfer-essence (amount uint) (recipient principal))
  (begin
    (asserts! (not (var-get realm-sealed)) ERR-REALM-SEALED)
    (asserts! (> amount u0) ERR-INVALID-ENCHANTMENT)
    (asserts! (is-valid-sigil recipient) ERR-INVALID-SIGIL)
    (ft-transfer? mystical-essence amount tx-sender recipient)
  )
)

(define-public (dissipate-essence (amount uint))
  (begin
    (asserts! (> amount u0) ERR-INVALID-ENCHANTMENT)
    (ft-burn? mystical-essence amount tx-sender)
  )
)

;; ===================================
;; CRYSTAL CHAMBER FUNCTIONS
;; ===================================

(define-public (channel-crystals (amount uint))
  (let (
    (current-block (get-current-block-height))
    (existing-chamber (map-get? crystal-chambers tx-sender))
    (emblem-id (+ (var-get decree-counter) u1))
  )
    (asserts! (not (var-get realm-sealed)) ERR-REALM-SEALED)
    (asserts! (>= amount MIN-CRYSTAL-INVESTMENT) ERR-INVALID-ENCHANTMENT)
    
    ;; Transfer essence to contract
    (try! (ft-transfer? mystical-essence amount tx-sender (as-contract tx-sender)))
    
    ;; Update chamber information
    (match existing-chamber
      current-chamber
      (map-set crystal-chambers tx-sender {
        amount: (+ (get amount current-chamber) amount),
        channeled-at: (get channeled-at current-chamber),
        last-mana-harvest: current-block
      })
      (map-set crystal-chambers tx-sender {
        amount: amount,
        channeled-at: current-block,
        last-mana-harvest: current-block
      })
    )
    
    ;; Update total crystals channeled
    (var-set total-crystals-channeled (+ (var-get total-crystals-channeled) amount))
    
    ;; Mint enchanter emblem
    (try! (nft-mint? enchanter-emblem emblem-id tx-sender))
    (map-set emblem-records emblem-id {
      enchanter: tx-sender,
      crystals-channeled: amount,
      enchantment-time: current-block
    })
    
    ;; Update enchanter emblems
    (let (
      (current-emblems (get-enchanter-emblems tx-sender))
    )
      (map-set enchanter-emblems tx-sender (unwrap! (as-max-len? (append current-emblems emblem-id) u100) ERR-INVALID-ENCHANTMENT))
    )
    
    (var-set decree-counter emblem-id)
    (print { action: "crystals-channeled", enchanter: tx-sender, amount: amount, emblem-id: emblem-id })
    (ok emblem-id)
  )
)

(define-public (release-crystals (amount uint))
  (let (
    (chamber-info (unwrap! (map-get? crystal-chambers tx-sender) ERR-ESSENCE-UNBOUND))
    (channeled-amount (get amount chamber-info))
  )
    (asserts! (not (var-get realm-sealed)) ERR-REALM-SEALED)
    (asserts! (> amount u0) ERR-INVALID-ENCHANTMENT)
    (asserts! (<= amount channeled-amount) ERR-ESSENCE-DEPLETED)
    
    ;; Update chamber or remove if fully releasing
    (if (is-eq amount channeled-amount)
      (map-delete crystal-chambers tx-sender)
      (map-set crystal-chambers tx-sender {
        amount: (- channeled-amount amount),
        channeled-at: (get channeled-at chamber-info),
        last-mana-harvest: (get last-mana-harvest chamber-info)
      })
    )
    
    ;; Update total crystals channeled
    (var-set total-crystals-channeled (- (var-get total-crystals-channeled) amount))
    
    ;; Transfer essence back to enchanter
    (try! (as-contract (ft-transfer? mystical-essence amount tx-sender tx-sender)))
    
    (print { action: "crystals-released", enchanter: tx-sender, amount: amount })
    (ok true)
  )
)

(define-public (harvest-mana)
  (let (
    (chamber-info (unwrap! (map-get? crystal-chambers tx-sender) ERR-ESSENCE-UNBOUND))
    (current-block (get-current-block-height))
    (mana-amount (calculate-enchanter-mana tx-sender))
  )
    (asserts! (not (var-get realm-sealed)) ERR-REALM-SEALED)
    (asserts! (> mana-amount u0) ERR-INVALID-ENCHANTMENT)
    
    ;; Update last mana harvest
    (map-set crystal-chambers tx-sender (merge chamber-info { last-mana-harvest: current-block }))
    
    ;; Conjure mana essence
    (try! (as-contract (ft-mint? mystical-essence mana-amount tx-sender)))
    
    (print { action: "mana-harvested", enchanter: tx-sender, amount: mana-amount })
    (ok mana-amount)
  )
)

;; ===================================
;; GOVERNANCE FUNCTIONS
;; ===================================

(define-public (proclaim-decree 
  (title (string-ascii 50)) 
  (description (string-ascii 500)) 
  (deliberation-time uint)
  (spell-contract principal)
  (spell-incantation (string-ascii 50))
)
  (let (
    (decree-id (+ (var-get decree-counter) u1))
    (current-block (get-current-block-height))
    (chamber-info (unwrap! (map-get? crystal-chambers tx-sender) ERR-ESSENCE-UNBOUND))
  )
    (asserts! (not (var-get realm-sealed)) ERR-REALM-SEALED)
    (asserts! (>= deliberation-time MIN-DELIBERATION-TIME) ERR-MIN-DELIBERATION)
    (asserts! (>= (get amount chamber-info) MIN-CRYSTAL-INVESTMENT) ERR-ESSENCE-DEPLETED)
    
    (map-set decrees decree-id {
      petitioner: tx-sender,
      title: title,
      description: description,
      blessings: u0,
      rejections: u0,
      proclamation-block: current-block,
      expiration-block: (+ current-block deliberation-time),
      enacted: false,
      spell-contract: spell-contract,
      spell-incantation: spell-incantation
    })
    
    (var-set decree-counter decree-id)
    (print { action: "decree-proclaimed", petitioner: tx-sender, decree-id: decree-id })
    (ok decree-id)
  )
)

(define-public (attest-decree (decree-id uint) (blessing bool))
  (let (
    (decree (unwrap! (map-get? decrees decree-id) ERR-ESSENCE-UNBOUND))
    (chamber-info (unwrap! (map-get? crystal-chambers tx-sender) ERR-ESSENCE-UNBOUND))
    (current-block (get-current-block-height))
    (influence (get amount chamber-info))
    (existing-attestation (map-get? attestations { decree-id: decree-id, enchanter: tx-sender }))
  )
    (asserts! (not (var-get realm-sealed)) ERR-REALM-SEALED)
    (asserts! (<= current-block (get expiration-block decree)) ERR-DECREE-EXPIRED)
    (asserts! (is-none existing-attestation) ERR-DECREE-SEALED)
    (asserts! (> influence u0) ERR-ESSENCE-DEPLETED)
    
    ;; Record attestation
    (map-set attestations { decree-id: decree-id, enchanter: tx-sender } { blessing: blessing, influence: influence })
    
    ;; Update decree attestation counts
    (if blessing
      (map-set decrees decree-id (merge decree { blessings: (+ (get blessings decree) influence) }))
      (map-set decrees decree-id (merge decree { rejections: (+ (get rejections decree) influence) }))
    )
    
    (print { action: "attestation-recorded", enchanter: tx-sender, decree-id: decree-id, blessing: blessing, influence: influence })
    (ok true)
  )
)

;; ===================================
;; NFT FUNCTIONS
;; ===================================

(define-public (transfer-emblem (emblem-id uint) (recipient principal))
  (begin
    (asserts! (is-valid-sigil recipient) ERR-INVALID-SIGIL)
    (try! (nft-transfer? enchanter-emblem emblem-id tx-sender recipient))
    (print { action: "emblem-transferred", from: tx-sender, to: recipient, emblem-id: emblem-id })
    (ok true)
  )
)

;; ===================================
;; INITIALIZATION
;; ===================================

;; Initialize realm with initial essence for the grand archmage
(begin
  (try! (ft-mint? mystical-essence u1000000000 GRAND-ARCHMAGE)) ;; 1,000,000 essence with 6 decimals
  (map-set authorized-archmages GRAND-ARCHMAGE true)
  (print { action: "realm-initialized", archmage: GRAND-ARCHMAGE })
)