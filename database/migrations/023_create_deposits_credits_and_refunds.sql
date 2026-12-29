-- Details: docs/database-money.md

-- One deposit. What it holds is calculated from `allocations` and interest.
CREATE TABLE deposits (
  id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  tenancy_id BIGINT UNSIGNED NOT NULL,
  held_account_id BIGINT UNSIGNED NULL,
  utility_hold_amount DECIMAL(12,2) NULL,
  utility_hold_reason VARCHAR(500) NULL,
  created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  CONSTRAINT pk_deposits PRIMARY KEY (id),
  CONSTRAINT uq_deposits_tenancy_id UNIQUE (tenancy_id),
  CONSTRAINT chk_deposits_hold CHECK (utility_hold_amount >= 0),
  CONSTRAINT chk_deposits_hold_reason CHECK (utility_hold_reason IS NULL OR utility_hold_amount IS NOT NULL),
  CONSTRAINT fk_deposits_tenancies FOREIGN KEY (tenancy_id) REFERENCES tenancies (id) ON DELETE RESTRICT ON UPDATE RESTRICT,
  CONSTRAINT fk_deposits_payment_accounts FOREIGN KEY (held_account_id) REFERENCES payment_accounts (id) ON DELETE RESTRICT ON UPDATE RESTRICT
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

-- One amount of interest from a bank statement.
CREATE TABLE deposit_interest (
  id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  payment_account_id BIGINT UNSIGNED NOT NULL,
  amount DECIMAL(12,2) NOT NULL,
  starts_on DATE NOT NULL,
  ends_on DATE NOT NULL,
  created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  CONSTRAINT pk_deposit_interest PRIMARY KEY (id),
  CONSTRAINT chk_deposit_interest_amount CHECK (amount > 0),
  CONSTRAINT chk_deposit_interest_dates CHECK (ends_on >= starts_on),
  CONSTRAINT fk_deposit_interest_payment_accounts FOREIGN KEY (payment_account_id) REFERENCES payment_accounts (id) ON DELETE RESTRICT ON UPDATE RESTRICT
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

-- The share of one deposit in one interest amount.
CREATE TABLE deposit_interest_shares (
  deposit_interest_id BIGINT UNSIGNED NOT NULL,
  deposit_id BIGINT UNSIGNED NOT NULL,
  amount DECIMAL(12,2) NOT NULL,
  created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  CONSTRAINT pk_deposit_interest_shares PRIMARY KEY (deposit_interest_id, deposit_id),
  CONSTRAINT chk_deposit_interest_shares_amount CHECK (amount >= 0),
  CONSTRAINT fk_deposit_interest_shares_deposit_interest FOREIGN KEY (deposit_interest_id) REFERENCES deposit_interest (id) ON DELETE RESTRICT ON UPDATE RESTRICT,
  CONSTRAINT fk_deposit_interest_shares_deposits FOREIGN KEY (deposit_id) REFERENCES deposits (id) ON DELETE RESTRICT ON UPDATE RESTRICT
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

-- One amount in the tenant's favor that is not simply extra money they paid.
CREATE TABLE credits (
  id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  stay_id BIGINT UNSIGNED NULL,
  reservation_id BIGINT UNSIGNED NULL,
  kind ENUM('unusable_room','unused_days','cheaper_room','unused_nights','tenant_paid_repair','special','opening_record') NOT NULL,
  amount DECIMAL(12,2) NOT NULL,
  explanation VARCHAR(500) NOT NULL,
  expense_id BIGINT UNSIGNED NULL,
  approval_request_id BIGINT UNSIGNED NULL,
  created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  CONSTRAINT pk_credits PRIMARY KEY (id),
  CONSTRAINT uq_credits_expense_id UNIQUE (expense_id),
  CONSTRAINT uq_credits_approval_request_id UNIQUE (approval_request_id),
  CONSTRAINT chk_credits_stay_or_reservation CHECK ((stay_id IS NULL) <> (reservation_id IS NULL)),
  CONSTRAINT chk_credits_amount CHECK (amount > 0),
  CONSTRAINT chk_credits_expense CHECK ((kind = 'tenant_paid_repair') = (expense_id IS NOT NULL)),
  CONSTRAINT chk_credits_approval CHECK (kind IN ('unused_nights', 'tenant_paid_repair', 'opening_record') OR approval_request_id IS NOT NULL),
  CONSTRAINT fk_credits_stays FOREIGN KEY (stay_id) REFERENCES stays (id) ON DELETE RESTRICT ON UPDATE RESTRICT,
  CONSTRAINT fk_credits_reservations FOREIGN KEY (reservation_id) REFERENCES reservations (id) ON DELETE RESTRICT ON UPDATE RESTRICT,
  CONSTRAINT fk_credits_expenses FOREIGN KEY (expense_id) REFERENCES expenses (id) ON DELETE RESTRICT ON UPDATE RESTRICT,
  CONSTRAINT fk_credits_approval_requests FOREIGN KEY (approval_request_id) REFERENCES approval_requests (id) ON DELETE RESTRICT ON UPDATE RESTRICT
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

-- One return of money. Its amount is the total of its allocations.
CREATE TABLE refunds (
  id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  received_by_person_id BIGINT UNSIGNED NOT NULL,
  given_by_user_id BIGINT UNSIGNED NOT NULL,
  payment_account_id BIGINT UNSIGNED NULL,
  reference_number VARCHAR(40) NULL,
  signed_file_id BIGINT UNSIGNED NULL,
  request_key CHAR(36) NOT NULL,
  created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  CONSTRAINT pk_refunds PRIMARY KEY (id),
  CONSTRAINT uq_refunds_signed_file_id UNIQUE (signed_file_id),
  CONSTRAINT uq_refunds_request_key UNIQUE (request_key),
  CONSTRAINT chk_refunds_account CHECK ((payment_account_id IS NULL) = (reference_number IS NULL)),
  CONSTRAINT fk_refunds_people FOREIGN KEY (received_by_person_id) REFERENCES people (id) ON DELETE RESTRICT ON UPDATE RESTRICT,
  CONSTRAINT fk_refunds_users FOREIGN KEY (given_by_user_id) REFERENCES users (id) ON DELETE RESTRICT ON UPDATE RESTRICT,
  CONSTRAINT fk_refunds_payment_accounts FOREIGN KEY (payment_account_id) REFERENCES payment_accounts (id) ON DELETE RESTRICT ON UPDATE RESTRICT,
  CONSTRAINT fk_refunds_files FOREIGN KEY (signed_file_id) REFERENCES files (id) ON DELETE RESTRICT ON UPDATE RESTRICT
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

-- One amount moved from a payment, credit or deposit to a bill, deposit, reservation or refund. A negative amount moves it back.
CREATE TABLE allocations (
  id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  payment_id BIGINT UNSIGNED NULL,
  credit_id BIGINT UNSIGNED NULL,
  from_deposit_id BIGINT UNSIGNED NULL,
  bill_id BIGINT UNSIGNED NULL,
  to_deposit_id BIGINT UNSIGNED NULL,
  reservation_id BIGINT UNSIGNED NULL,
  refund_id BIGINT UNSIGNED NULL,
  amount DECIMAL(12,2) NOT NULL,
  created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  CONSTRAINT pk_allocations PRIMARY KEY (id),
  CONSTRAINT chk_allocations_one_source CHECK ((payment_id IS NOT NULL) + (credit_id IS NOT NULL) + (from_deposit_id IS NOT NULL) = 1),
  CONSTRAINT chk_allocations_one_target CHECK ((bill_id IS NOT NULL) + (to_deposit_id IS NOT NULL) + (reservation_id IS NOT NULL) + (refund_id IS NOT NULL) = 1),
  CONSTRAINT chk_allocations_deposit_use CHECK (from_deposit_id IS NULL OR bill_id IS NOT NULL OR refund_id IS NOT NULL),
  CONSTRAINT chk_allocations_amount CHECK (amount <> 0),
  CONSTRAINT fk_allocations_payments FOREIGN KEY (payment_id) REFERENCES payments (id) ON DELETE RESTRICT ON UPDATE RESTRICT,
  CONSTRAINT fk_allocations_credits FOREIGN KEY (credit_id) REFERENCES credits (id) ON DELETE RESTRICT ON UPDATE RESTRICT,
  CONSTRAINT fk_allocations_deposits_from_deposit FOREIGN KEY (from_deposit_id) REFERENCES deposits (id) ON DELETE RESTRICT ON UPDATE RESTRICT,
  CONSTRAINT fk_allocations_bills FOREIGN KEY (bill_id) REFERENCES bills (id) ON DELETE RESTRICT ON UPDATE RESTRICT,
  CONSTRAINT fk_allocations_deposits_to_deposit FOREIGN KEY (to_deposit_id) REFERENCES deposits (id) ON DELETE RESTRICT ON UPDATE RESTRICT,
  CONSTRAINT fk_allocations_reservations FOREIGN KEY (reservation_id) REFERENCES reservations (id) ON DELETE RESTRICT ON UPDATE RESTRICT,
  CONSTRAINT fk_allocations_refunds FOREIGN KEY (refund_id) REFERENCES refunds (id) ON DELETE RESTRICT ON UPDATE RESTRICT
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
