;; Personal Concierge Billing and Expense Management Contract
;; Handles invoicing, payments, expense tracking, and financial reporting

;; Constants
(define-constant CONTRACT-OWNER tx-sender)
(define-constant ERR-NOT-AUTHORIZED (err u400))
(define-constant ERR-INVOICE-NOT-FOUND (err u401))
(define-constant ERR-PAYMENT-NOT-FOUND (err u402))
(define-constant ERR-INVALID-INPUT (err u403))
(define-constant ERR-INSUFFICIENT-FUNDS (err u404))
(define-constant ERR-INVOICE-ALREADY-PAID (err u405))
(define-constant ERR-PAYMENT-ALREADY-PROCESSED (err u406))
(define-constant ERR-INVALID-AMOUNT (err u407))
(define-constant ERR-REFUND-NOT-ALLOWED (err u408))
(define-constant ERR-BUDGET-EXCEEDED (err u409))

;; Data Variables
(define-data-var contract-admin principal CONTRACT-OWNER)
(define-data-var total-invoices uint u0)
(define-data-var total-payments uint u0)
(define-data-var total-revenue uint u0)

;; Invoice statuses
(define-constant INVOICE-STATUS-DRAFT "draft")
(define-constant INVOICE-STATUS-SENT "sent")
(define-constant INVOICE-STATUS-PAID "paid")
(define-constant INVOICE-STATUS-OVERDUE "overdue")
(define-constant INVOICE-STATUS-CANCELLED "cancelled")
(define-constant INVOICE-STATUS-REFUNDED "refunded")

;; Payment statuses
(define-constant PAYMENT-STATUS-PENDING "pending")
(define-constant PAYMENT-STATUS-COMPLETED "completed")
(define-constant PAYMENT-STATUS-FAILED "failed")
(define-constant PAYMENT-STATUS-REFUNDED "refunded")

;; Expense categories
(define-constant EXPENSE-CATEGORY-SERVICE "service")
(define-constant EXPENSE-CATEGORY-MATERIALS "materials")
(define-constant EXPENSE-CATEGORY-TRAVEL "travel")
(define-constant EXPENSE-CATEGORY-EQUIPMENT "equipment")
(define-constant EXPENSE-CATEGORY-OTHER "other")

;; Data Maps
(define-map invoices
  { invoice-id: (string-ascii 64) }
  {
    client-id: (string-ascii 64),
    service-id: (string-ascii 64),
    provider-id: (string-ascii 64),
    invoice-number: (string-ascii 50),
    description: (string-utf8 500),
    subtotal: uint,
    tax-amount: uint,
    discount-amount: uint,
    total-amount: uint,
    currency: (string-ascii 10),
    status: (string-ascii 20),
    issue-date: uint,
    due-date: uint,
    paid-date: (optional uint),
    created-at: uint,
    updated-at: uint
  }
)

(define-map invoice-line-items
  { invoice-id: (string-ascii 64), line-id: uint }
  {
    description: (string-utf8 200),
    quantity: uint,
    unit-price: uint,
    total-price: uint,
    category: (string-ascii 50),
    tax-rate: uint
  }
)

(define-map payments
  { payment-id: (string-ascii 64) }
  {
    invoice-id: (string-ascii 64),
    payer: principal,
    amount: uint,
    currency: (string-ascii 10),
    payment-method: (string-ascii 50),
    transaction-hash: (optional (buff 32)),
    status: (string-ascii 20),
    processed-at: uint,
    confirmation-number: (optional (string-ascii 100)),
    fees: uint,
    net-amount: uint
  }
)

(define-map expenses
  { expense-id: (string-ascii 64) }
  {
    service-id: (string-ascii 64),
    provider-id: (string-ascii 64),
    category: (string-ascii 50),
    description: (string-utf8 300),
    amount: uint,
    currency: (string-ascii 10),
    expense-date: uint,
    receipt-hash: (optional (buff 32)),
    approved: bool,
    approved-by: (optional principal),
    approved-at: (optional uint),
    reimbursable: bool,
    created-at: uint
  }
)

(define-map client-budgets
  { client-id: (string-ascii 64), period: uint }
  {
    total-budget: uint,
    spent-amount: uint,
    remaining-budget: uint,
    budget-categories: (list 10 { category: (string-ascii 50), allocated: uint, spent: uint }),
    alert-threshold: uint,
    auto-approve-limit: uint,
    period-start: uint,
    period-end: uint
  }
)

(define-map financial-reports
  { report-id: (string-ascii 64) }
  {
    report-type: (string-ascii 50),
    period-start: uint,
    period-end: uint,
    total-revenue: uint,
    total-expenses: uint,
    net-profit: uint,
    client-count: uint,
    service-count: uint,
    average-invoice-amount: uint,
    generated-at: uint,
    generated-by: principal
  }
)

(define-map refunds
  { refund-id: (string-ascii 64) }
  {
    payment-id: (string-ascii 64),
    invoice-id: (string-ascii 64),
    amount: uint,
    reason: (string-utf8 300),
    status: (string-ascii 20),
    requested-by: principal,
    approved-by: (optional principal),
    processed-at: (optional uint),
    refund-method: (string-ascii 50),
    transaction-hash: (optional (buff 32))
  }
)

(define-map payment-methods
  { client-id: (string-ascii 64), method-id: uint }
  {
    method-type: (string-ascii 50),
    provider: (string-ascii 50),
    last-four: (string-ascii 10),
    expiry-date: (optional uint),
    is-default: bool,
    is-active: bool,
    added-at: uint
  }
)

(define-map tax-rates
  { jurisdiction: (string-ascii 50) }
  {
    rate: uint,
    description: (string-utf8 100),
    effective-date: uint,
    applicable-services: (list 10 (string-ascii 50))
  }
)

;; Read-only functions

(define-read-only (get-invoice (invoice-id (string-ascii 64)))
  (map-get? invoices { invoice-id: invoice-id })
)

(define-read-only (get-invoice-line-item (invoice-id (string-ascii 64)) (line-id uint))
  (map-get? invoice-line-items { invoice-id: invoice-id, line-id: line-id })
)

(define-read-only (get-payment (payment-id (string-ascii 64)))
  (map-get? payments { payment-id: payment-id })
)

(define-read-only (get-expense (expense-id (string-ascii 64)))
  (map-get? expenses { expense-id: expense-id })
)

(define-read-only (get-client-budget (client-id (string-ascii 64)) (period uint))
  (map-get? client-budgets { client-id: client-id, period: period })
)

(define-read-only (get-refund (refund-id (string-ascii 64)))
  (map-get? refunds { refund-id: refund-id })
)

(define-read-only (get-total-invoices)
  (var-get total-invoices)
)

(define-read-only (get-total-payments)
  (var-get total-payments)
)

(define-read-only (get-total-revenue)
  (var-get total-revenue)
)

(define-read-only (is-valid-invoice-status (status (string-ascii 20)))
  (or
    (is-eq status INVOICE-STATUS-DRAFT)
    (or
      (is-eq status INVOICE-STATUS-SENT)
      (or
        (is-eq status INVOICE-STATUS-PAID)
        (or
          (is-eq status INVOICE-STATUS-OVERDUE)
          (or
            (is-eq status INVOICE-STATUS-CANCELLED)
            (is-eq status INVOICE-STATUS-REFUNDED)
          )
        )
      )
    )
  )
)

(define-read-only (calculate-tax (amount uint) (tax-rate uint))
  (/ (* amount tax-rate) u100)
)

(define-read-only (calculate-invoice-total (subtotal uint) (tax-amount uint) (discount-amount uint))
  (- (+ subtotal tax-amount) discount-amount)
)

(define-read-only (is-invoice-overdue (invoice-id (string-ascii 64)))
  (match (get-invoice invoice-id)
    invoice-data
      (and
        (> block-height (get due-date invoice-data))
        (not (is-eq (get status invoice-data) INVOICE-STATUS-PAID))
        (not (is-eq (get status invoice-data) INVOICE-STATUS-CANCELLED))
      )
    false
  )
)

(define-read-only (get-outstanding-balance (client-id (string-ascii 64)))
  ;; This would typically aggregate all unpaid invoices for a client
  ;; Simplified implementation for demonstration
  u0
)

;; Private functions

(define-private (validate-amount (amount uint))
  (> amount u0)
)

(define-private (validate-currency (currency (string-ascii 10)))
  (or
    (is-eq currency "USD")
    (or
      (is-eq currency "STX")
      (is-eq currency "BTC")
    )
  )
)

(define-private (can-modify-invoice (invoice-id (string-ascii 64)) (caller principal))
  (match (get-invoice invoice-id)
    invoice-data
      (or
        (is-eq caller (var-get contract-admin))
        ;; Additional authorization logic would go here
        true
      )
    false
  )
)

(define-private (update-client-budget-spent (client-id (string-ascii 64)) (amount uint) (category (string-ascii 50)))
  (let (
    (current-period (/ block-height u1000))
    (current-budget (map-get? client-budgets { client-id: client-id, period: current-period }))
  )
    (match current-budget
      budget-data
        (map-set client-budgets
          { client-id: client-id, period: current-period }
          (merge budget-data {
            spent-amount: (+ (get spent-amount budget-data) amount),
            remaining-budget: (- (get remaining-budget budget-data) amount)
          })
        )
      true
    )
    true
  )
)

;; Public functions

(define-public (create-invoice
  (invoice-id (string-ascii 64))
  (client-id (string-ascii 64))
  (service-id (string-ascii 64))
  (provider-id (string-ascii 64))
  (invoice-number (string-ascii 50))
  (description (string-utf8 500))
  (subtotal uint)
  (tax-rate uint)
  (discount-amount uint)
  (currency (string-ascii 10))
  (due-date uint)
)
  (let (
    (existing-invoice (get-invoice invoice-id))
    (tax-amount (calculate-tax subtotal tax-rate))
    (total-amount (calculate-invoice-total subtotal tax-amount discount-amount))
  )
    (asserts! (is-none existing-invoice) ERR-INVOICE-NOT-FOUND)
    (asserts! (validate-amount subtotal) ERR-INVALID-AMOUNT)
    (asserts! (validate-currency currency) ERR-INVALID-INPUT)
    (asserts! (> due-date block-height) ERR-INVALID-INPUT)
    (asserts! (> (len description) u0) ERR-INVALID-INPUT)

    (map-set invoices
      { invoice-id: invoice-id }
      {
        client-id: client-id,
        service-id: service-id,
        provider-id: provider-id,
        invoice-number: invoice-number,
        description: description,
        subtotal: subtotal,
        tax-amount: tax-amount,
        discount-amount: discount-amount,
        total-amount: total-amount,
        currency: currency,
        status: INVOICE-STATUS-DRAFT,
        issue-date: block-height,
        due-date: due-date,
        paid-date: none,
        created-at: block-height,
        updated-at: block-height
      }
    )

    (var-set total-invoices (+ (var-get total-invoices) u1))

    (ok invoice-id)
  )
)

(define-public (add-invoice-line-item
  (invoice-id (string-ascii 64))
  (line-id uint)
  (description (string-utf8 200))
  (quantity uint)
  (unit-price uint)
  (category (string-ascii 50))
  (tax-rate uint)
)
  (let (
    (invoice-data (unwrap! (get-invoice invoice-id) ERR-INVOICE-NOT-FOUND))
    (total-price (* quantity unit-price))
  )
    (asserts! (can-modify-invoice invoice-id tx-sender) ERR-NOT-AUTHORIZED)
    (asserts! (is-eq (get status invoice-data) INVOICE-STATUS-DRAFT) ERR-INVOICE-ALREADY-PAID)
    (asserts! (validate-amount unit-price) ERR-INVALID-AMOUNT)
    (asserts! (> quantity u0) ERR-INVALID-INPUT)

    (map-set invoice-line-items
      { invoice-id: invoice-id, line-id: line-id }
      {
        description: description,
        quantity: quantity,
        unit-price: unit-price,
        total-price: total-price,
        category: category,
        tax-rate: tax-rate
      }
    )

    (ok true)
  )
)

(define-public (send-invoice (invoice-id (string-ascii 64)))
  (let (
    (invoice-data (unwrap! (get-invoice invoice-id) ERR-INVOICE-NOT-FOUND))
  )
    (asserts! (can-modify-invoice invoice-id tx-sender) ERR-NOT-AUTHORIZED)
    (asserts! (is-eq (get status invoice-data) INVOICE-STATUS-DRAFT) ERR-INVALID-INPUT)

    (map-set invoices
      { invoice-id: invoice-id }
      (merge invoice-data {
        status: INVOICE-STATUS-SENT,
        updated-at: block-height
      })
    )

    (ok true)
  )
)

(define-public (process-payment
  (payment-id (string-ascii 64))
  (invoice-id (string-ascii 64))
  (amount uint)
  (currency (string-ascii 10))
  (payment-method (string-ascii 50))
  (transaction-hash (optional (buff 32)))
  (fees uint)
)
  (let (
    (invoice-data (unwrap! (get-invoice invoice-id) ERR-INVOICE-NOT-FOUND))
    (existing-payment (get-payment payment-id))
    (net-amount (- amount fees))
  )
    (asserts! (is-none existing-payment) ERR-PAYMENT-ALREADY-PROCESSED)
    (asserts! (validate-amount amount) ERR-INVALID-AMOUNT)
    (asserts! (validate-currency currency) ERR-INVALID-INPUT)
    (asserts! (is-eq (get status invoice-data) INVOICE-STATUS-SENT) ERR-INVALID-INPUT)
    (asserts! (>= amount (get total-amount invoice-data)) ERR-INSUFFICIENT-FUNDS)

    ;; Create payment record
    (map-set payments
      { payment-id: payment-id }
      {
        invoice-id: invoice-id,
        payer: tx-sender,
        amount: amount,
        currency: currency,
        payment-method: payment-method,
        transaction-hash: transaction-hash,
        status: PAYMENT-STATUS-COMPLETED,
        processed-at: block-height,
        confirmation-number: none,
        fees: fees,
        net-amount: net-amount
      }
    )

    ;; Update invoice status
    (map-set invoices
      { invoice-id: invoice-id }
      (merge invoice-data {
        status: INVOICE-STATUS-PAID,
        paid-date: (some block-height),
        updated-at: block-height
      })
    )

    ;; Update budget tracking
    (update-client-budget-spent (get client-id invoice-data) amount "service")

    ;; Update total revenue
    (var-set total-revenue (+ (var-get total-revenue) net-amount))
    (var-set total-payments (+ (var-get total-payments) u1))

    (ok payment-id)
  )
)

(define-public (create-expense
  (expense-id (string-ascii 64))
  (service-id (string-ascii 64))
  (provider-id (string-ascii 64))
  (category (string-ascii 50))
  (description (string-utf8 300))
  (amount uint)
  (currency (string-ascii 10))
  (expense-date uint)
  (receipt-hash (optional (buff 32)))
  (reimbursable bool)
)
  (let (
    (existing-expense (get-expense expense-id))
  )
    (asserts! (is-none existing-expense) ERR-INVALID-INPUT)
    (asserts! (validate-amount amount) ERR-INVALID-AMOUNT)
    (asserts! (validate-currency currency) ERR-INVALID-INPUT)
    (asserts! (> (len description) u0) ERR-INVALID-INPUT)

    (map-set expenses
      { expense-id: expense-id }
      {
        service-id: service-id,
        provider-id: provider-id,
        category: category,
        description: description,
        amount: amount,
        currency: currency,
        expense-date: expense-date,
        receipt-hash: receipt-hash,
        approved: false,
        approved-by: none,
        approved-at: none,
        reimbursable: reimbursable,
        created-at: block-height
      }
    )

    (ok expense-id)
  )
)

(define-public (approve-expense (expense-id (string-ascii 64)))
  (let (
    (expense-data (unwrap! (get-expense expense-id) ERR-INVALID-INPUT))
  )
    (asserts! (is-eq tx-sender (var-get contract-admin)) ERR-NOT-AUTHORIZED)
    (asserts! (not (get approved expense-data)) ERR-INVALID-INPUT)

    (map-set expenses
      { expense-id: expense-id }
      (merge expense-data {
        approved: true,
        approved-by: (some tx-sender),
        approved-at: (some block-height)
      })
    )

    (ok true)
  )
)

(define-public (set-client-budget
  (client-id (string-ascii 64))
  (period uint)
  (total-budget uint)
  (alert-threshold uint)
  (auto-approve-limit uint)
  (period-start uint)
  (period-end uint)
)
  (begin
    (asserts! (validate-amount total-budget) ERR-INVALID-AMOUNT)
    (asserts! (> period-end period-start) ERR-INVALID-INPUT)
    (asserts! (<= alert-threshold u100) ERR-INVALID-INPUT)

    (map-set client-budgets
      { client-id: client-id, period: period }
      {
        total-budget: total-budget,
        spent-amount: u0,
        remaining-budget: total-budget,
        budget-categories: (list),
        alert-threshold: alert-threshold,
        auto-approve-limit: auto-approve-limit,
        period-start: period-start,
        period-end: period-end
      }
    )

    (ok true)
  )
)

(define-public (request-refund
  (refund-id (string-ascii 64))
  (payment-id (string-ascii 64))
  (amount uint)
  (reason (string-utf8 300))
)
  (let (
    (payment-data (unwrap! (get-payment payment-id) ERR-PAYMENT-NOT-FOUND))
    (existing-refund (get-refund refund-id))
  )
    (asserts! (is-none existing-refund) ERR-INVALID-INPUT)
    (asserts! (is-eq (get payer payment-data) tx-sender) ERR-NOT-AUTHORIZED)
    (asserts! (is-eq (get status payment-data) PAYMENT-STATUS-COMPLETED) ERR-INVALID-INPUT)
    (asserts! (<= amount (get amount payment-data)) ERR-INVALID-AMOUNT)
    (asserts! (> (len reason) u0) ERR-INVALID-INPUT)

    (map-set refunds
      { refund-id: refund-id }
      {
        payment-id: payment-id,
        invoice-id: (get invoice-id payment-data),
        amount: amount,
        reason: reason,
        status: "requested",
        requested-by: tx-sender,
        approved-by: none,
        processed-at: none,
        refund-method: (get payment-method payment-data),
        transaction-hash: none
      }
    )

    (ok refund-id)
  )
)

(define-public (process-refund
  (refund-id (string-ascii 64))
  (transaction-hash (buff 32))
)
  (let (
    (refund-data (unwrap! (get-refund refund-id) ERR-INVALID-INPUT))
  )
    (asserts! (is-eq tx-sender (var-get contract-admin)) ERR-NOT-AUTHORIZED)
    (asserts! (is-eq (get status refund-data) "approved") ERR-INVALID-INPUT)

    (map-set refunds
      { refund-id: refund-id }
      (merge refund-data {
        status: "processed",
        processed-at: (some block-height),
        transaction-hash: (some transaction-hash)
      })
    )

    ;; Update payment status
    (match (get-payment (get payment-id refund-data))
      payment-data
        (map-set payments
          { payment-id: (get payment-id refund-data) }
          (merge payment-data { status: PAYMENT-STATUS-REFUNDED })
        )
      true
    )

    (ok true)
  )
)

;; Admin functions

(define-public (initialize-tax-rates)
  (begin
    (asserts! (is-eq tx-sender (var-get contract-admin)) ERR-NOT-AUTHORIZED)

    ;; US tax rate
    (map-set tax-rates
      { jurisdiction: "US" }
      {
        rate: u8,
        description: u"Standard US sales tax",
        effective-date: block-height,
        applicable-services: (list "house-cleaning" "personal-shopping" "pet-care")
      }
    )

    ;; No tax jurisdiction
    (map-set tax-rates
      { jurisdiction: "NONE" }
      {
        rate: u0,
        description: u"No tax applicable",
        effective-date: block-height,
        applicable-services: (list)
      }
    )

    (ok true)
  )
)

(define-public (generate-financial-report
  (report-id (string-ascii 64))
  (report-type (string-ascii 50))
  (period-start uint)
  (period-end uint)
)
  (begin
    (asserts! (is-eq tx-sender (var-get contract-admin)) ERR-NOT-AUTHORIZED)
    (asserts! (> period-end period-start) ERR-INVALID-INPUT)

    ;; This would typically aggregate data from the specified period
    ;; Simplified implementation for demonstration
    (map-set financial-reports
      { report-id: report-id }
      {
        report-type: report-type,
        period-start: period-start,
        period-end: period-end,
        total-revenue: (var-get total-revenue),
        total-expenses: u0,
        net-profit: (var-get total-revenue),
        client-count: u0,
        service-count: u0,
        average-invoice-amount: u0,
        generated-at: block-height,
        generated-by: tx-sender
      }
    )

    (ok report-id)
  )
)

(define-public (set-contract-admin (new-admin principal))
  (begin
    (asserts! (is-eq tx-sender (var-get contract-admin)) ERR-NOT-AUTHORIZED)
    (var-set contract-admin new-admin)
    (ok true)
  )
)
