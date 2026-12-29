-- Details: docs/database-money.md

-- One count of the cash that one person holds.
CREATE TABLE cash_counts (
  id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  user_id BIGINT UNSIGNED NOT NULL,
  counted_amount DECIMAL(12,2) NOT NULL,
  difference_reason VARCHAR(1000) NULL,
  created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  CONSTRAINT pk_cash_counts PRIMARY KEY (id),
  CONSTRAINT chk_cash_counts_amount CHECK (counted_amount >= 0),
  CONSTRAINT fk_cash_counts_users FOREIGN KEY (user_id) REFERENCES users (id) ON DELETE RESTRICT ON UPDATE RESTRICT
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

-- One move of the business's own cash or account money. It is not income or an expense.
CREATE TABLE cash_moves (
  id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  from_user_id BIGINT UNSIGNED NULL,
  from_petty_cash_fund_id BIGINT UNSIGNED NULL,
  from_payment_account_id BIGINT UNSIGNED NULL,
  to_user_id BIGINT UNSIGNED NULL,
  to_petty_cash_fund_id BIGINT UNSIGNED NULL,
  to_payment_account_id BIGINT UNSIGNED NULL,
  amount DECIMAL(12,2) NOT NULL,
  slip_file_id BIGINT UNSIGNED NULL,
  confirmed_at DATETIME NULL,
  created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  CONSTRAINT pk_cash_moves PRIMARY KEY (id),
  CONSTRAINT uq_cash_moves_slip_file_id UNIQUE (slip_file_id),
  CONSTRAINT chk_cash_moves_one_source CHECK ((from_user_id IS NOT NULL) + (from_petty_cash_fund_id IS NOT NULL) + (from_payment_account_id IS NOT NULL) = 1),
  CONSTRAINT chk_cash_moves_one_target CHECK ((to_user_id IS NOT NULL) + (to_petty_cash_fund_id IS NOT NULL) + (to_payment_account_id IS NOT NULL) = 1),
  CONSTRAINT chk_cash_moves_two_places CHECK (NOT (from_user_id <=> to_user_id AND from_petty_cash_fund_id <=> to_petty_cash_fund_id AND from_payment_account_id <=> to_payment_account_id)),
  CONSTRAINT chk_cash_moves_amount CHECK (amount > 0),
  CONSTRAINT chk_cash_moves_slip CHECK (from_user_id IS NULL OR to_payment_account_id IS NULL OR slip_file_id IS NOT NULL),
  CONSTRAINT fk_cash_moves_users_from_user FOREIGN KEY (from_user_id) REFERENCES users (id) ON DELETE RESTRICT ON UPDATE RESTRICT,
  CONSTRAINT fk_cash_moves_petty_cash_funds_from_petty_cash_fund FOREIGN KEY (from_petty_cash_fund_id) REFERENCES petty_cash_funds (id) ON DELETE RESTRICT ON UPDATE RESTRICT,
  CONSTRAINT fk_cash_moves_payment_accounts_from_payment_account FOREIGN KEY (from_payment_account_id) REFERENCES payment_accounts (id) ON DELETE RESTRICT ON UPDATE RESTRICT,
  CONSTRAINT fk_cash_moves_users_to_user FOREIGN KEY (to_user_id) REFERENCES users (id) ON DELETE RESTRICT ON UPDATE RESTRICT,
  CONSTRAINT fk_cash_moves_petty_cash_funds_to_petty_cash_fund FOREIGN KEY (to_petty_cash_fund_id) REFERENCES petty_cash_funds (id) ON DELETE RESTRICT ON UPDATE RESTRICT,
  CONSTRAINT fk_cash_moves_payment_accounts_to_payment_account FOREIGN KEY (to_payment_account_id) REFERENCES payment_accounts (id) ON DELETE RESTRICT ON UPDATE RESTRICT,
  CONSTRAINT fk_cash_moves_files FOREIGN KEY (slip_file_id) REFERENCES files (id) ON DELETE RESTRICT ON UPDATE RESTRICT
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

-- One amount the owner took out or added, or one balance on the starting day.
CREATE TABLE owner_transactions (
  id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  kind ENUM('withdrawal','added','starting_balance') NOT NULL,
  amount DECIMAL(12,2) NOT NULL,
  payment_account_id BIGINT UNSIGNED NULL,
  cash_user_id BIGINT UNSIGNED NULL,
  happened_on DATE NOT NULL,
  approval_request_id BIGINT UNSIGNED NULL,
  created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  CONSTRAINT pk_owner_transactions PRIMARY KEY (id),
  CONSTRAINT uq_owner_transactions_approval_request_id UNIQUE (approval_request_id),
  CONSTRAINT chk_owner_transactions_amount CHECK (amount > 0),
  CONSTRAINT chk_owner_transactions_account_or_cash CHECK ((payment_account_id IS NULL) <> (cash_user_id IS NULL)),
  CONSTRAINT chk_owner_transactions_approval CHECK ((kind = 'withdrawal') = (approval_request_id IS NOT NULL)),
  CONSTRAINT fk_owner_transactions_payment_accounts FOREIGN KEY (payment_account_id) REFERENCES payment_accounts (id) ON DELETE RESTRICT ON UPDATE RESTRICT,
  CONSTRAINT fk_owner_transactions_users FOREIGN KEY (cash_user_id) REFERENCES users (id) ON DELETE RESTRICT ON UPDATE RESTRICT,
  CONSTRAINT fk_owner_transactions_approval_requests FOREIGN KEY (approval_request_id) REFERENCES approval_requests (id) ON DELETE RESTRICT ON UPDATE RESTRICT
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
