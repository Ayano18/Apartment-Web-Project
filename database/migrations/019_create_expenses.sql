-- Details: docs/database-money.md

-- One expense category.
CREATE TABLE expense_categories (
  id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  name VARCHAR(60) NOT NULL,
  code VARCHAR(40) NULL,
  deactivated_at DATETIME NULL,
  created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  CONSTRAINT pk_expense_categories PRIMARY KEY (id),
  CONSTRAINT uq_expense_categories_name UNIQUE (name),
  CONSTRAINT uq_expense_categories_code UNIQUE (code)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

-- One monthly expense that DAMS prepares, such as internet.
CREATE TABLE recurring_expenses (
  id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  expense_category_id BIGINT UNSIGNED NOT NULL,
  building_id BIGINT UNSIGNED NULL,
  property_id BIGINT UNSIGNED NULL,
  description VARCHAR(255) NOT NULL,
  store_name VARCHAR(150) NULL,
  usual_amount DECIMAL(12,2) NOT NULL,
  day_of_month TINYINT UNSIGNED NOT NULL,
  ended_at DATETIME NULL,
  created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  CONSTRAINT pk_recurring_expenses PRIMARY KEY (id),
  CONSTRAINT chk_recurring_expenses_place CHECK (building_id IS NULL OR property_id IS NULL),
  CONSTRAINT chk_recurring_expenses_amount CHECK (usual_amount > 0),
  CONSTRAINT chk_recurring_expenses_day CHECK (day_of_month BETWEEN 1 AND 28),
  CONSTRAINT fk_recurring_expenses_expense_categories FOREIGN KEY (expense_category_id) REFERENCES expense_categories (id) ON DELETE RESTRICT ON UPDATE RESTRICT,
  CONSTRAINT fk_recurring_expenses_buildings FOREIGN KEY (building_id) REFERENCES buildings (id) ON DELETE RESTRICT ON UPDATE RESTRICT,
  CONSTRAINT fk_recurring_expenses_properties FOREIGN KEY (property_id) REFERENCES properties (id) ON DELETE RESTRICT ON UPDATE RESTRICT
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

-- One petty cash fund.
CREATE TABLE petty_cash_funds (
  id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  name VARCHAR(100) NOT NULL,
  holder_user_id BIGINT UNSIGNED NOT NULL,
  closed_at DATETIME NULL,
  created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  CONSTRAINT pk_petty_cash_funds PRIMARY KEY (id),
  CONSTRAINT uq_petty_cash_funds_name UNIQUE (name),
  CONSTRAINT fk_petty_cash_funds_users FOREIGN KEY (holder_user_id) REFERENCES users (id) ON DELETE RESTRICT ON UPDATE RESTRICT
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

-- One fixed amount of a petty cash fund. The newest approved one is the current one.
CREATE TABLE petty_cash_amounts (
  id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  petty_cash_fund_id BIGINT UNSIGNED NOT NULL,
  amount DECIMAL(12,2) NOT NULL,
  approval_request_id BIGINT UNSIGNED NOT NULL,
  created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  CONSTRAINT pk_petty_cash_amounts PRIMARY KEY (id),
  CONSTRAINT uq_petty_cash_amounts_approval_request_id UNIQUE (approval_request_id),
  CONSTRAINT chk_petty_cash_amounts_amount CHECK (amount > 0),
  CONSTRAINT fk_petty_cash_amounts_petty_cash_funds FOREIGN KEY (petty_cash_fund_id) REFERENCES petty_cash_funds (id) ON DELETE RESTRICT ON UPDATE RESTRICT,
  CONSTRAINT fk_petty_cash_amounts_approval_requests FOREIGN KEY (approval_request_id) REFERENCES approval_requests (id) ON DELETE RESTRICT ON UPDATE RESTRICT
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

-- One expense. Its final cost is calculated with `expense_adjustments`.
CREATE TABLE expenses (
  id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  expense_category_id BIGINT UNSIGNED NOT NULL,
  building_id BIGINT UNSIGNED NULL,
  property_id BIGINT UNSIGNED NULL,
  description VARCHAR(500) NOT NULL,
  store_name VARCHAR(150) NULL,
  amount DECIMAL(12,2) NOT NULL,
  approval_request_id BIGINT UNSIGNED NULL,
  is_emergency TINYINT(1) NOT NULL DEFAULT 0,
  task_id BIGINT UNSIGNED NULL,
  recurring_expense_id BIGINT UNSIGNED NULL,
  recurring_month DATE NULL,
  spent_at DATETIME NULL,
  petty_cash_fund_id BIGINT UNSIGNED NULL,
  payment_account_id BIGINT UNSIGNED NULL,
  paid_by_person_id BIGINT UNSIGNED NULL,
  receipt_file_id BIGINT UNSIGNED NULL,
  no_receipt_reason VARCHAR(500) NULL,
  completed_at DATETIME NULL,
  created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  CONSTRAINT pk_expenses PRIMARY KEY (id),
  CONSTRAINT uq_expenses_approval_request_id UNIQUE (approval_request_id),
  CONSTRAINT uq_expenses_receipt_file_id UNIQUE (receipt_file_id),
  CONSTRAINT chk_expenses_place CHECK (building_id IS NULL OR property_id IS NULL),
  CONSTRAINT chk_expenses_amount CHECK (amount > 0),
  CONSTRAINT chk_expenses_one_payer CHECK ((petty_cash_fund_id IS NOT NULL) + (payment_account_id IS NOT NULL) + (paid_by_person_id IS NOT NULL) <= 1),
  CONSTRAINT chk_expenses_month CHECK ((recurring_expense_id IS NULL) = (recurring_month IS NULL)),
  CONSTRAINT chk_expenses_sent CHECK (approval_request_id IS NOT NULL OR recurring_expense_id IS NOT NULL),
  CONSTRAINT chk_expenses_emergency CHECK (is_emergency = 0 OR spent_at IS NOT NULL),
  CONSTRAINT chk_expenses_receipt CHECK (receipt_file_id IS NULL OR no_receipt_reason IS NULL),
  CONSTRAINT chk_expenses_completed CHECK (completed_at IS NULL OR (spent_at IS NOT NULL AND (receipt_file_id IS NOT NULL OR no_receipt_reason IS NOT NULL) AND (petty_cash_fund_id IS NOT NULL OR payment_account_id IS NOT NULL OR paid_by_person_id IS NOT NULL))),
  CONSTRAINT uq_expenses_month_recurring UNIQUE (recurring_month, recurring_expense_id),
  CONSTRAINT fk_expenses_expense_categories FOREIGN KEY (expense_category_id) REFERENCES expense_categories (id) ON DELETE RESTRICT ON UPDATE RESTRICT,
  CONSTRAINT fk_expenses_buildings FOREIGN KEY (building_id) REFERENCES buildings (id) ON DELETE RESTRICT ON UPDATE RESTRICT,
  CONSTRAINT fk_expenses_properties FOREIGN KEY (property_id) REFERENCES properties (id) ON DELETE RESTRICT ON UPDATE RESTRICT,
  CONSTRAINT fk_expenses_approval_requests FOREIGN KEY (approval_request_id) REFERENCES approval_requests (id) ON DELETE RESTRICT ON UPDATE RESTRICT,
  CONSTRAINT fk_expenses_tasks FOREIGN KEY (task_id) REFERENCES tasks (id) ON DELETE RESTRICT ON UPDATE RESTRICT,
  CONSTRAINT fk_expenses_recurring_expenses FOREIGN KEY (recurring_expense_id) REFERENCES recurring_expenses (id) ON DELETE RESTRICT ON UPDATE RESTRICT,
  CONSTRAINT fk_expenses_petty_cash_funds FOREIGN KEY (petty_cash_fund_id) REFERENCES petty_cash_funds (id) ON DELETE RESTRICT ON UPDATE RESTRICT,
  CONSTRAINT fk_expenses_payment_accounts FOREIGN KEY (payment_account_id) REFERENCES payment_accounts (id) ON DELETE RESTRICT ON UPDATE RESTRICT,
  CONSTRAINT fk_expenses_people FOREIGN KEY (paid_by_person_id) REFERENCES people (id) ON DELETE RESTRICT ON UPDATE RESTRICT,
  CONSTRAINT fk_expenses_files FOREIGN KEY (receipt_file_id) REFERENCES files (id) ON DELETE RESTRICT ON UPDATE RESTRICT
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

-- One later change to the cost of an expense.
CREATE TABLE expense_adjustments (
  id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  expense_id BIGINT UNSIGNED NOT NULL,
  kind ENUM('unspent','extra','store_refund','company_refund','reversal') NOT NULL,
  amount DECIMAL(12,2) NOT NULL,
  happened_on DATE NOT NULL,
  receipt_file_id BIGINT UNSIGNED NULL,
  approval_request_id BIGINT UNSIGNED NULL,
  created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  CONSTRAINT pk_expense_adjustments PRIMARY KEY (id),
  CONSTRAINT uq_expense_adjustments_receipt_file_id UNIQUE (receipt_file_id),
  CONSTRAINT uq_expense_adjustments_approval_request_id UNIQUE (approval_request_id),
  CONSTRAINT chk_expense_adjustments_amount CHECK (amount > 0),
  CONSTRAINT chk_expense_adjustments_approval CHECK ((kind IN ('extra', 'company_refund', 'reversal')) = (approval_request_id IS NOT NULL)),
  CONSTRAINT fk_expense_adjustments_expenses FOREIGN KEY (expense_id) REFERENCES expenses (id) ON DELETE RESTRICT ON UPDATE RESTRICT,
  CONSTRAINT fk_expense_adjustments_files FOREIGN KEY (receipt_file_id) REFERENCES files (id) ON DELETE RESTRICT ON UPDATE RESTRICT,
  CONSTRAINT fk_expense_adjustments_approval_requests FOREIGN KEY (approval_request_id) REFERENCES approval_requests (id) ON DELETE RESTRICT ON UPDATE RESTRICT
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

-- One repayment to the person who paid an expense with their own money.
CREATE TABLE expense_repayments (
  id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  expense_id BIGINT UNSIGNED NOT NULL,
  petty_cash_fund_id BIGINT UNSIGNED NULL,
  payment_account_id BIGINT UNSIGNED NULL,
  reference_number VARCHAR(40) NULL,
  signed_file_id BIGINT UNSIGNED NULL,
  created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  CONSTRAINT pk_expense_repayments PRIMARY KEY (id),
  CONSTRAINT uq_expense_repayments_expense_id UNIQUE (expense_id),
  CONSTRAINT uq_expense_repayments_signed_file_id UNIQUE (signed_file_id),
  CONSTRAINT chk_expense_repayments_source CHECK ((petty_cash_fund_id IS NULL) <> (payment_account_id IS NULL)),
  CONSTRAINT chk_expense_repayments_reference CHECK ((payment_account_id IS NULL) = (reference_number IS NULL)),
  CONSTRAINT fk_expense_repayments_expenses FOREIGN KEY (expense_id) REFERENCES expenses (id) ON DELETE RESTRICT ON UPDATE RESTRICT,
  CONSTRAINT fk_expense_repayments_petty_cash_funds FOREIGN KEY (petty_cash_fund_id) REFERENCES petty_cash_funds (id) ON DELETE RESTRICT ON UPDATE RESTRICT,
  CONSTRAINT fk_expense_repayments_payment_accounts FOREIGN KEY (payment_account_id) REFERENCES payment_accounts (id) ON DELETE RESTRICT ON UPDATE RESTRICT,
  CONSTRAINT fk_expense_repayments_files FOREIGN KEY (signed_file_id) REFERENCES files (id) ON DELETE RESTRICT ON UPDATE RESTRICT
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
