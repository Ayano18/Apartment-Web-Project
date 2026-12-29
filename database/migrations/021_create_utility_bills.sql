-- Details: docs/database-money.md

-- One bill from the electric or water company. Its amount, photo and approval are in `expenses`.
CREATE TABLE company_bills (
  id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  utility_period_id BIGINT UNSIGNED NOT NULL,
  utility ENUM('electricity','water') NOT NULL,
  expense_id BIGINT UNSIGNED NOT NULL,
  usage_amount DECIMAL(12,3) NULL,
  readings_confirmed_by_user_id BIGINT UNSIGNED NULL,
  readings_confirmed_reason VARCHAR(1000) NULL,
  withdrawn_at DATETIME NULL,
  live_utility VARCHAR(20) GENERATED ALWAYS AS (IF(withdrawn_at IS NULL, utility, NULL)) VIRTUAL,
  created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  CONSTRAINT pk_company_bills PRIMARY KEY (id),
  CONSTRAINT uq_company_bills_expense_id UNIQUE (expense_id),
  CONSTRAINT chk_company_bills_usage CHECK (usage_amount > 0),
  CONSTRAINT chk_company_bills_confirmed CHECK ((readings_confirmed_by_user_id IS NULL) = (readings_confirmed_reason IS NULL)),
  CONSTRAINT uq_company_bills_live_utility_period UNIQUE (live_utility, utility_period_id),
  CONSTRAINT fk_company_bills_utility_periods FOREIGN KEY (utility_period_id) REFERENCES utility_periods (id) ON DELETE RESTRICT ON UPDATE RESTRICT,
  CONSTRAINT fk_company_bills_expenses FOREIGN KEY (expense_id) REFERENCES expenses (id) ON DELETE RESTRICT ON UPDATE RESTRICT,
  CONSTRAINT fk_company_bills_users FOREIGN KEY (readings_confirmed_by_user_id) REFERENCES users (id) ON DELETE RESTRICT ON UPDATE RESTRICT
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

-- The calculation behind one utility line on a bill. The amount is on that line.
CREATE TABLE utility_shares (
  id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  bill_line_id BIGINT UNSIGNED NOT NULL,
  utility ENUM('electricity','water') NOT NULL,
  utility_charge_rule_id BIGINT UNSIGNED NOT NULL,
  temporary_move_id BIGINT UNSIGNED NULL,
  own_days SMALLINT UNSIGNED NOT NULL,
  total_days SMALLINT UNSIGNED NULL,
  usage_amount DECIMAL(12,3) NULL,
  unit_rate DECIMAL(12,6) NULL,
  lowered_to DECIMAL(9,8) NULL,
  is_estimated TINYINT(1) NOT NULL DEFAULT 0,
  corrects_share_id BIGINT UNSIGNED NULL,
  created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  CONSTRAINT pk_utility_shares PRIMARY KEY (id),
  CONSTRAINT uq_utility_shares_bill_line_id UNIQUE (bill_line_id),
  CONSTRAINT chk_utility_shares_days CHECK (total_days IS NULL OR own_days <= total_days),
  CONSTRAINT chk_utility_shares_lowered CHECK (lowered_to > 0 AND lowered_to < 1),
  CONSTRAINT chk_utility_shares_rate CHECK ((usage_amount IS NULL) = (unit_rate IS NULL)),
  CONSTRAINT fk_utility_shares_bill_lines FOREIGN KEY (bill_line_id) REFERENCES bill_lines (id) ON DELETE RESTRICT ON UPDATE RESTRICT,
  CONSTRAINT fk_utility_shares_utility_charge_rules FOREIGN KEY (utility_charge_rule_id) REFERENCES utility_charge_rules (id) ON DELETE RESTRICT ON UPDATE RESTRICT,
  CONSTRAINT fk_utility_shares_temporary_moves FOREIGN KEY (temporary_move_id) REFERENCES temporary_moves (id) ON DELETE RESTRICT ON UPDATE RESTRICT,
  CONSTRAINT fk_utility_shares_utility_shares FOREIGN KEY (corrects_share_id) REFERENCES utility_shares (id) ON DELETE RESTRICT ON UPDATE RESTRICT
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
