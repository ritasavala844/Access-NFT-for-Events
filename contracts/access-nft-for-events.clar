(define-non-fungible-token access-nft uint)

(define-data-var sale-active bool false)
(define-data-var mint-price uint u0)
(define-data-var treasury (optional principal) none)
(define-data-var next-id uint u1)
(define-data-var admin (optional principal) none)

(define-constant ERR_UNAUTHORIZED u100)
(define-constant ERR_SALE_INACTIVE u101)
(define-constant ERR_PRICE_ZERO u102)
(define-constant ERR_ADMIN_UNSET u103)
(define-constant ERR_ADMIN_LOCKED u104)
(define-constant ERR_TREASURY_UNSET u105)

(define-public (set-admin (who principal))
  (if (is-none (var-get admin))
    (begin (var-set admin (some who)) (ok who))
    (err ERR_ADMIN_LOCKED)))

(define-public (set-sale-active (active bool))
  (match (var-get admin)
    a
    (if (is-eq tx-sender a)
      (begin (var-set sale-active active) (ok active))
      (err ERR_UNAUTHORIZED))
    (err ERR_ADMIN_UNSET)))

(define-public (set-mint-price (price uint))
  (match (var-get admin)
    a
    (if (is-eq tx-sender a)
      (begin (var-set mint-price price) (ok price))
      (err ERR_UNAUTHORIZED))
    (err ERR_ADMIN_UNSET)))

(define-public (set-treasury (to principal))
  (match (var-get admin)
    a
    (if (is-eq tx-sender a)
      (begin (var-set treasury (some to)) (ok to))
      (err ERR_UNAUTHORIZED))
    (err ERR_ADMIN_UNSET)))

(define-public (mint)
  (let (
    (active (var-get sale-active))
    (price (var-get mint-price))
    (id (var-get next-id))
  )
    (if (not active)
      (err ERR_SALE_INACTIVE)
      (if (is-eq price u0)
        (err ERR_PRICE_ZERO)
        (match (var-get treasury)
          to
          (match (stx-transfer? price tx-sender to)
            transfer-ok
            (match (nft-mint? access-nft id tx-sender)
              mint-ok
              (begin (var-set next-id (+ id u1)) (ok id))
              mint-err
              (err mint-err))
            transfer-err
            (err transfer-err))
          (err ERR_TREASURY_UNSET))))))

(define-read-only (get-sale-active) (var-get sale-active))
(define-read-only (get-mint-price) (var-get mint-price))
(define-read-only (get-treasury) (var-get treasury))
(define-read-only (get-next-id) (var-get next-id))
(define-read-only (get-admin) (var-get admin))

(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-token-owner (err u101))
(define-constant err-event-not-found (err u102))
(define-constant err-event-not-active (err u103))
(define-constant err-no-access (err u104))
(define-constant err-event-expired (err u105))
(define-constant err-already-registered (err u106))
(define-constant err-event-full (err u107))
(define-constant err-invalid-block-range (err u108))
(define-constant err-invalid-max-attendees (err u109))
(define-constant err-event-not-started (err u110))
(define-constant err-cannot-reduce-capacity (err u111))
(define-constant err-refund-not-allowed (err u112))
(define-constant err-refund-deadline-passed (err u113))
(define-constant err-already-refunded (err u114))
(define-constant err-event-already-started (err u115))
(define-constant err-already-on-waitlist (err u116))
(define-constant err-not-on-waitlist (err u117))
(define-constant err-waitlist-full (err u118))
(define-constant err-event-not-full (err u119))

(define-data-var last-token-id uint u0)
(define-data-var last-event-id uint u0)

(define-map token-uri uint (string-ascii 256))
(define-map event-data uint {
    name: (string-ascii 50),
    description: (string-ascii 256),
    creator: principal,
    start-block: uint,
    end-block: uint,
    max-attendees: uint,
    current-attendees: uint,
    price: uint,
    active: bool,
    refund-enabled: bool,
    refund-deadline: uint
})
(define-map event-attendees {event-id: uint, attendee: principal} bool)
(define-map token-event uint uint)
(define-map refunded-tokens uint bool)
(define-map waitlist-entries {event-id: uint, user: principal} {position: uint, joined-at: uint})
(define-map event-waitlist-count uint uint)

(define-read-only (get-owner (token-id uint))
    (ok (nft-get-owner? access-nft token-id))
)

(define-read-only (get-last-token-id)
    (ok (var-get last-token-id))
)

(define-read-only (get-last-event-id)
    (ok (var-get last-event-id))
)

(define-read-only (get-token-uri (token-id uint))
    (ok (map-get? token-uri token-id))
)

(define-read-only (get-event-info (event-id uint))
    (ok (map-get? event-data event-id))
)

(define-read-only (get-token-event (token-id uint))
    (ok (map-get? token-event token-id))
)

(define-read-only (is-event-attendee (event-id uint) (attendee principal))
    (default-to false (map-get? event-attendees {event-id: event-id, attendee: attendee}))
)

(define-read-only (can-access-event (event-id uint) (user principal))
    (ok (is-event-attendee event-id user))
)

(define-private (collect-owner-tokens (token-id uint) (acc (list 100 uint)))
    (if (and (> token-id u0) (<= token-id (var-get last-token-id)))
        (match (nft-get-owner? access-nft token-id)
            owner-principal (if (is-eq owner-principal tx-sender)
                (unwrap-panic (as-max-len? (append acc token-id) u100))
                acc)
            acc
        )
        acc
    )
)

(define-private (get-owned-tokens (owner principal))
    (fold collect-owner-tokens (list u1 u2 u3 u4 u5 u6 u7 u8 u9 u10 u11 u12 u13 u14 u15 u16 u17 u18 u19 u20 u21 u22 u23 u24 u25 u26 u27 u28 u29 u30 u31 u32 u33 u34 u35 u36 u37 u38 u39 u40 u41 u42 u43 u44 u45 u46 u47 u48 u49 u50 u51 u52 u53 u54 u55 u56 u57 u58 u59 u60 u61 u62 u63 u64 u65 u66 u67 u68 u69 u70 u71 u72 u73 u74 u75 u76 u77 u78 u79 u80 u81 u82 u83 u84 u85 u86 u87 u88 u89 u90 u91 u92 u93 u94 u95 u96 u97 u98 u99 u100) (list))
)

(define-public (create-event 
    (name (string-ascii 50))
    (description (string-ascii 256))
    (start-block uint)
    (end-block uint)
    (max-attendees uint)
    (price uint)
    (refund-enabled bool)
    (refund-deadline uint)
)
    (let (
        (event-id (+ (var-get last-event-id) u1))
    )
    (asserts! (> end-block start-block) err-invalid-block-range)
    (asserts! (> max-attendees u0) err-invalid-max-attendees)
    (asserts! (or (not refund-enabled) (< refund-deadline start-block)) err-invalid-block-range)
    (var-set last-event-id event-id)
    (map-set event-data event-id {
        name: name,
        description: description,
        creator: tx-sender,
        start-block: start-block,
        end-block: end-block,
        max-attendees: max-attendees,
        current-attendees: u0,
        price: price,
        active: true,
        refund-enabled: refund-enabled,
        refund-deadline: refund-deadline
    })
    (ok event-id)
    )
)

(define-public (mint-access-nft (event-id uint) (uri (string-ascii 256)))
    (let (
        (token-id (+ (var-get last-token-id) u1))
        (event-info (unwrap! (map-get? event-data event-id) err-event-not-found))
    )
    (asserts! (get active event-info) err-event-not-active)
    (asserts! (< (get current-attendees event-info) (get max-attendees event-info)) err-event-full)
    (asserts! (not (is-event-attendee event-id tx-sender)) err-already-registered)
    (try! (stx-transfer? (get price event-info) tx-sender (get creator event-info)))
    (try! (nft-mint? access-nft token-id tx-sender))
    (var-set last-token-id token-id)
    (map-set token-uri token-id uri)
    (map-set token-event token-id event-id)
    (map-set event-attendees {event-id: event-id, attendee: tx-sender} true)
    (map-set event-data event-id (merge event-info {
        current-attendees: (+ (get current-attendees event-info) u1)
    }))
    (ok token-id)
    )
)

(define-public (transfer (token-id uint) (sender principal) (recipient principal))
    (begin
        (asserts! (is-eq tx-sender sender) err-not-token-owner)
        (nft-transfer? access-nft token-id sender recipient)
    )
)

(define-public (check-in-event (event-id uint))
    (let (
        (event-info (unwrap! (map-get? event-data event-id) err-event-not-found))
    )
    (asserts! (get active event-info) err-event-not-active)
    (asserts! (>= stacks-block-height (get start-block event-info)) err-event-not-started)
    (asserts! (<= stacks-block-height (get end-block event-info)) err-event-expired)
    (asserts! (is-event-attendee event-id tx-sender) err-no-access)
    (ok true)
    )
)

(define-public (deactivate-event (event-id uint))
    (let (
        (event-info (unwrap! (map-get? event-data event-id) err-event-not-found))
    )
    (asserts! (is-eq tx-sender (get creator event-info)) err-owner-only)
    (map-set event-data event-id (merge event-info {active: false}))
    (ok true)
    )
)

(define-public (update-event-details 
    (event-id uint)
    (name (string-ascii 50))
    (description (string-ascii 256))
    (start-block uint)
    (end-block uint)
    (max-attendees uint)
    (price uint)
    (refund-enabled bool)
    (refund-deadline uint)
)
    (let (
        (event-info (unwrap! (map-get? event-data event-id) err-event-not-found))
    )
    (asserts! (is-eq tx-sender (get creator event-info)) err-owner-only)
    (asserts! (> end-block start-block) err-invalid-block-range)
    (asserts! (>= max-attendees (get current-attendees event-info)) err-cannot-reduce-capacity)
    (asserts! (or (not refund-enabled) (< refund-deadline start-block)) err-invalid-block-range)
    (map-set event-data event-id (merge event-info {
        name: name,
        description: description,
        start-block: start-block,
        end-block: end-block,
        max-attendees: max-attendees,
        price: price,
        refund-enabled: refund-enabled,
        refund-deadline: refund-deadline
    }))
    (ok true)
    )
)

(define-public (burn (token-id uint))
    (let (
        (owner (unwrap! (nft-get-owner? access-nft token-id) err-not-token-owner))
    )
    (asserts! (is-eq tx-sender owner) err-not-token-owner)
    (nft-burn? access-nft token-id owner)
    )
)

(define-public (set-token-uri (token-id uint) (uri (string-ascii 256)))
    (let (
        (owner (unwrap! (nft-get-owner? access-nft token-id) err-not-token-owner))
    )
    (asserts! (is-eq tx-sender owner) err-not-token-owner)
    (map-set token-uri token-id uri)
    (ok true)
    )
)

(define-read-only (get-events-by-creator (creator principal))
    (fold check-creator-events (list u1 u2 u3 u4 u5 u6 u7 u8 u9 u10 u11 u12 u13 u14 u15 u16 u17 u18 u19 u20) (list))
)

(define-private (check-creator-events (event-id uint) (acc (list 20 uint)))
    (if (and (> event-id u0) (<= event-id (var-get last-event-id)))
        (match (map-get? event-data event-id)
            event-info (if (is-eq (get creator event-info) tx-sender)
                (unwrap-panic (as-max-len? (append acc event-id) u20))
                acc)
            acc
        )
        acc
    )
)

(define-read-only (get-active-events)
    (fold check-active-events (list u1 u2 u3 u4 u5 u6 u7 u8 u9 u10 u11 u12 u13 u14 u15 u16 u17 u18 u19 u20) (list))
)

(define-private (check-active-events (event-id uint) (acc (list 20 uint)))
    (if (and (> event-id u0) (<= event-id (var-get last-event-id)))
        (match (map-get? event-data event-id)
            event-info (if (get active event-info)
                (unwrap-panic (as-max-len? (append acc event-id) u20))
                acc)
            acc
        )
        acc
    )
)

(define-public (get-user-tokens (user principal))
    (ok (get-owned-tokens user))
)

(define-read-only (get-event-attendee-count (event-id uint))
    (match (map-get? event-data event-id)
        event-info (ok (get current-attendees event-info))
        err-event-not-found
    )
)

(define-read-only (is-event-creator (event-id uint) (user principal))
    (match (map-get? event-data event-id)
        event-info (ok (is-eq (get creator event-info) user))
        err-event-not-found
    )
)

(define-read-only (get-event-capacity (event-id uint))
    (match (map-get? event-data event-id)
        event-info (ok (get max-attendees event-info))
        err-event-not-found
    )
)

(define-read-only (is-event-active (event-id uint))
    (match (map-get? event-data event-id)
        event-info (ok (get active event-info))
        err-event-not-found
    )
)

(define-read-only (get-event-price (event-id uint))
    (match (map-get? event-data event-id)
        event-info (ok (get price event-info))
        err-event-not-found
    )
)

(define-read-only (is-refund-eligible (token-id uint))
    (let (
        (event-id (unwrap! (map-get? token-event token-id) (err false)))
        (event-info (unwrap! (map-get? event-data event-id) (err false)))
        (is-refunded (default-to false (map-get? refunded-tokens token-id)))
    )
    (ok (and 
        (not is-refunded)
        (get refund-enabled event-info)
        (<= stacks-block-height (get refund-deadline event-info))
        (> (get start-block event-info) stacks-block-height)
    ))
    )
)

(define-read-only (get-refund-info (event-id uint))
    (match (map-get? event-data event-id)
        event-info (ok {
            refund-enabled: (get refund-enabled event-info),
            refund-deadline: (get refund-deadline event-info)
        })
        err-event-not-found
    )
)

(define-public (request-refund (token-id uint))
    (let (
        (token-owner (unwrap! (nft-get-owner? access-nft token-id) err-not-token-owner))
        (event-id (unwrap! (map-get? token-event token-id) err-event-not-found))
        (event-info (unwrap! (map-get? event-data event-id) err-event-not-found))
        (is-refunded (default-to false (map-get? refunded-tokens token-id)))
    )
    (asserts! (is-eq tx-sender token-owner) err-not-token-owner)
    (asserts! (not is-refunded) err-already-refunded)
    (asserts! (get refund-enabled event-info) err-refund-not-allowed)
    (asserts! (<= stacks-block-height (get refund-deadline event-info)) err-refund-deadline-passed)
    (asserts! (> (get start-block event-info) stacks-block-height) err-event-already-started)
    (try! (stx-transfer? (get price event-info) (get creator event-info) tx-sender))
    (try! (nft-burn? access-nft token-id tx-sender))
    (map-set refunded-tokens token-id true)
    (map-delete event-attendees {event-id: event-id, attendee: tx-sender})
    (map-set event-data event-id (merge event-info {
        current-attendees: (- (get current-attendees event-info) u1)
    }))
    (ok true)
    )
)

(define-public (cancel-event-with-refunds (event-id uint))
    (let (
        (event-info (unwrap! (map-get? event-data event-id) err-event-not-found))
    )
    (asserts! (is-eq tx-sender (get creator event-info)) err-owner-only)
    (asserts! (> (get start-block event-info) stacks-block-height) err-event-already-started)
    (map-set event-data event-id (merge event-info {active: false}))
    (ok true)
    )
)

(define-public (claim-cancelled-event-refund (token-id uint))
    (let (
        (token-owner (unwrap! (nft-get-owner? access-nft token-id) err-not-token-owner))
        (event-id (unwrap! (map-get? token-event token-id) err-event-not-found))
        (event-info (unwrap! (map-get? event-data event-id) err-event-not-found))
        (is-refunded (default-to false (map-get? refunded-tokens token-id)))
    )
    (asserts! (is-eq tx-sender token-owner) err-not-token-owner)
    (asserts! (not is-refunded) err-already-refunded)
    (asserts! (not (get active event-info)) err-event-not-active)
    (try! (stx-transfer? (get price event-info) (get creator event-info) tx-sender))
    (try! (nft-burn? access-nft token-id tx-sender))
    (map-set refunded-tokens token-id true)
    (ok true)
    )
)

(define-read-only (is-token-refunded (token-id uint))
    (ok (default-to false (map-get? refunded-tokens token-id)))
)

(define-public (join-waitlist (event-id uint))
    (let (
        (event-info (unwrap! (map-get? event-data event-id) err-event-not-found))
        (current-waitlist-count (default-to u0 (map-get? event-waitlist-count event-id)))
        (existing-entry (map-get? waitlist-entries {event-id: event-id, user: tx-sender}))
    )
    (asserts! (get active event-info) err-event-not-active)
    (asserts! (>= (get current-attendees event-info) (get max-attendees event-info)) err-event-not-full)
    (asserts! (is-none existing-entry) err-already-on-waitlist)
    (asserts! (not (is-event-attendee event-id tx-sender)) err-already-registered)
    (asserts! (< current-waitlist-count u100) err-waitlist-full)
    (map-set waitlist-entries {event-id: event-id, user: tx-sender} {
        position: (+ current-waitlist-count u1),
        joined-at: stacks-block-height
    })
    (map-set event-waitlist-count event-id (+ current-waitlist-count u1))
    (ok (+ current-waitlist-count u1))
    )
)

(define-public (leave-waitlist (event-id uint))
    (let (
        (waitlist-entry (unwrap! (map-get? waitlist-entries {event-id: event-id, user: tx-sender}) err-not-on-waitlist))
    )
    (map-delete waitlist-entries {event-id: event-id, user: tx-sender})
    (ok true)
    )
)

(define-public (mint-from-waitlist (event-id uint) (uri (string-ascii 256)))
    (let (
        (token-id (+ (var-get last-token-id) u1))
        (event-info (unwrap! (map-get? event-data event-id) err-event-not-found))
        (waitlist-entry (unwrap! (map-get? waitlist-entries {event-id: event-id, user: tx-sender}) err-not-on-waitlist))
    )
    (asserts! (get active event-info) err-event-not-active)
    (asserts! (< (get current-attendees event-info) (get max-attendees event-info)) err-event-full)
    (asserts! (not (is-event-attendee event-id tx-sender)) err-already-registered)
    (try! (stx-transfer? (get price event-info) tx-sender (get creator event-info)))
    (try! (nft-mint? access-nft token-id tx-sender))
    (var-set last-token-id token-id)
    (map-set token-uri token-id uri)
    (map-set token-event token-id event-id)
    (map-set event-attendees {event-id: event-id, attendee: tx-sender} true)
    (map-delete waitlist-entries {event-id: event-id, user: tx-sender})
    (map-set event-data event-id (merge event-info {
        current-attendees: (+ (get current-attendees event-info) u1)
    }))
    (ok token-id)
    )
)

(define-read-only (get-waitlist-position (event-id uint) (user principal))
    (match (map-get? waitlist-entries {event-id: event-id, user: user})
        entry (ok (some (get position entry)))
        (ok none)
    )
)

(define-read-only (get-waitlist-info (event-id uint) (user principal))
    (ok (map-get? waitlist-entries {event-id: event-id, user: user}))
)

(define-read-only (get-waitlist-count (event-id uint))
    (ok (default-to u0 (map-get? event-waitlist-count event-id)))
)

(define-read-only (is-on-waitlist (event-id uint) (user principal))
    (is-some (map-get? waitlist-entries {event-id: event-id, user: user}))
)

(define-read-only (can-mint-from-waitlist (event-id uint) (user principal))
    (let (
        (event-info (unwrap! (map-get? event-data event-id) (err false)))
        (on-waitlist (is-some (map-get? waitlist-entries {event-id: event-id, user: user})))
    )
    (ok (and 
        on-waitlist
        (get active event-info)
        (< (get current-attendees event-info) (get max-attendees event-info))
        (not (is-event-attendee event-id user))
    ))
    )
)

(define-read-only (get-event-availability (event-id uint))
    (match (map-get? event-data event-id)
        event-info (ok {
            spots-available: (- (get max-attendees event-info) (get current-attendees event-info)),
            is-full: (>= (get current-attendees event-info) (get max-attendees event-info)),
            waitlist-count: (default-to u0 (map-get? event-waitlist-count event-id))
        })
        err-event-not-found
    )
)

(define-constant err-voucher-not-found (err u120))
(define-constant err-voucher-used (err u121))
(define-map event-vouchers {event-id: uint, code-hash: (buff 32)} bool)

(define-public (register-voucher (event-id uint) (code-hash (buff 32)))
    (let (
        (event-info (unwrap! (map-get? event-data event-id) err-event-not-found))
    )
    (asserts! (is-eq tx-sender (get creator event-info)) err-owner-only)
    (map-set event-vouchers {event-id: event-id, code-hash: code-hash} false)
    (ok true)
    )
)

(define-public (mint-with-voucher (event-id uint) (code (buff 32)) (uri (string-ascii 256)))
    (let (
        (event-info (unwrap! (map-get? event-data event-id) err-event-not-found))
        (hash (sha256 code))
        (token-id (+ (var-get last-token-id) u1))
        (voucher-used (unwrap! (map-get? event-vouchers {event-id: event-id, code-hash: hash}) err-voucher-not-found))
    )
    (asserts! (get active event-info) err-event-not-active)
    (asserts! (< (get current-attendees event-info) (get max-attendees event-info)) err-event-full)
    (asserts! (not (is-event-attendee event-id tx-sender)) err-already-registered)
    (asserts! (not voucher-used) err-voucher-used)
    (try! (nft-mint? access-nft token-id tx-sender))
    (var-set last-token-id token-id)
    (map-set token-uri token-id uri)
    (map-set token-event token-id event-id)
    (map-set event-attendees {event-id: event-id, attendee: tx-sender} true)
    (map-set event-vouchers {event-id: event-id, code-hash: hash} true)
    (map-set event-data event-id (merge event-info {
        current-attendees: (+ (get current-attendees event-info) u1)
    }))
    (ok token-id)
    )
)
