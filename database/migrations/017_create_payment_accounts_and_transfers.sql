-- Details: docs/database-money.md

-- One GCash or bank account of the owner.
CREATE TABLE payment_accounts (
  id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  kind ENUM('gcash','bank') NOT NULL,
  bank_name VARCHAR(100) NULL,
  account_name VARCHAR(150) NOT NULL,
  account_number VARCHAR(40) NOT NULL,
  is_on TINYINT(1) NOT NULL DEFAULT 0,
  replaces_account_id BIGINT UNSIGNED NULL,
  approval_request_id BIGINT UNSIGNED NOT NULL,
  created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  CONSTRAINT pk_payment_accounts PRIMARY KEY (id),
  CONSTRAINT uq_payment_accounts_approval_request_id UNIQUE (approval_request_id),
  CONSTRAINT chk_payment_accounts_bank CHECK ((kind = 'bank') = (bank_name IS NOT NULL)),
  CONSTRAINT fk_payment_accounts_payment_accounts FOREIGN KEY (replaces_account_id) REFERENCES payment_accounts (id) ON DELETE RESTRICT ON UPDATE RESTRICT,
  CONSTRAINT fk_payment_accounts_approval_requests FOREIGN KEY (approval_request_id) REFERENCES approval_requests (id) ON DELETE RESTRICT ON UPDATE RESTRICT
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

-- One weekly check by one admin, comparing transfers with the real accounts.
CREATE TABLE account_checks (
  id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  checked_by_user_id BIGINT UNSIGNED NOT NULL,
  week_starts_on DATE NOT NULL,
  problem_note VARCHAR(1000) NULL,
  created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  CONSTRAINT pk_account_checks PRIMARY KEY (id),
  CONSTRAINT uq_account_checks_week_user UNIQUE (week_starts_on, checked_by_user_id),
  CONSTRAINT fk_account_checks_users FOREIGN KEY (checked_by_user_id) REFERENCES users (id) ON DELETE RESTRICT ON UPDATE RESTRICT
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

-- One transfer that someone saw in the owner's real account. The part that was not used for a payment or returned is unidentified money.
CREATE TABLE incoming_transfers (
  id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  payment_account_id BIGINT UNSIGNED NOT NULL,
  reference_number VARCHAR(40) NOT NULL,
  amount DECIMAL(12,2) NOT NULL,
  sent_on DATE NOT NULL,
  sender_name VARCHAR(150) NOT NULL,
  account_check_id BIGINT UNSIGNED NULL,
  voided_at DATETIME NULL,
  live_reference_number VARCHAR(40) GENERATED ALWAYS AS (IF(voided_at IS NULL, reference_number, NULL)) VIRTUAL,
  created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  CONSTRAINT pk_incoming_transfers PRIMARY KEY (id),
  CONSTRAINT chk_incoming_transfers_amount CHECK (amount > 0),
  CONSTRAINT uq_incoming_transfers_live_reference_number UNIQUE (live_reference_number),
  CONSTRAINT fk_incoming_transfers_payment_accounts FOREIGN KEY (payment_account_id) REFERENCES payment_accounts (id) ON DELETE RESTRICT ON UPDATE RESTRICT,
  CONSTRAINT fk_incoming_transfers_account_checks FOREIGN KEY (account_check_id) REFERENCES account_checks (id) ON DELETE RESTRICT ON UPDATE RESTRICT
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

-- One return of unidentified money to its sender.
CREATE TABLE transfer_returns (
  id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  incoming_transfer_id BIGINT UNSIGNED NOT NULL,
  amount DECIMAL(12,2) NOT NULL,
  approval_request_id BIGINT UNSIGNED NOT NULL,
  reference_number VARCHAR(40) NULL,
  returned_at DATETIME NULL,
  created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  CONSTRAINT pk_transfer_returns PRIMARY KEY (id),
  CONSTRAINT uq_transfer_returns_approval_request_id UNIQUE (approval_request_id),
  CONSTRAINT chk_transfer_returns_amount CHECK (amount > 0),
  CONSTRAINT chk_transfer_returns_returned CHECK ((returned_at IS NULL) = (reference_number IS NULL)),
  CONSTRAINT fk_transfer_returns_incoming_transfers FOREIGN KEY (incoming_transfer_id) REFERENCES incoming_transfers (id) ON DELETE RESTRICT ON UPDATE RESTRICT,
  CONSTRAINT fk_transfer_returns_approval_requests FOREIGN KEY (approval_request_id) REFERENCES approval_requests (id) ON DELETE RESTRICT ON UPDATE RESTRICT
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
