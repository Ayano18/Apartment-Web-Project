-- Details: docs/database-money.md

-- The last number used in one series in one year.
CREATE TABLE number_counters (
  series ENUM('bill','receipt') NOT NULL,
  counter_year SMALLINT UNSIGNED NOT NULL,
  last_number INT UNSIGNED NOT NULL DEFAULT 0,
  created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  CONSTRAINT pk_number_counters PRIMARY KEY (series, counter_year)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

-- One item on the price list at one price, such as a lost key.
CREATE TABLE price_list_items (
  id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  name VARCHAR(100) NOT NULL,
  price DECIMAL(12,2) NULL,
  replaces_item_id BIGINT UNSIGNED NULL,
  approval_request_id BIGINT UNSIGNED NOT NULL,
  created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  CONSTRAINT pk_price_list_items PRIMARY KEY (id),
  CONSTRAINT chk_price_list_items_price CHECK (price > 0),
  CONSTRAINT chk_price_list_items_removal CHECK (price IS NOT NULL OR replaces_item_id IS NOT NULL),
  CONSTRAINT fk_price_list_items_price_list_items FOREIGN KEY (replaces_item_id) REFERENCES price_list_items (id) ON DELETE RESTRICT ON UPDATE RESTRICT,
  CONSTRAINT fk_price_list_items_approval_requests FOREIGN KEY (approval_request_id) REFERENCES approval_requests (id) ON DELETE RESTRICT ON UPDATE RESTRICT
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

-- One issued bill. Its amount is the total of its lines.
CREATE TABLE bills (
  id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  bill_number VARCHAR(20) NOT NULL,
  stay_id BIGINT UNSIGNED NOT NULL,
  bill_type ENUM('rent','utility','daily_stay','damage') NOT NULL,
  period_starts_on DATE NULL,
  period_ends_on DATE NULL,
  utility_period_id BIGINT UNSIGNED NULL,
  due_on DATE NOT NULL,
  overdue_on DATE NOT NULL,
  is_opening_record TINYINT(1) NOT NULL DEFAULT 0,
  voided_at DATETIME NULL,
  live_rent_month DATE GENERATED ALWAYS AS (IF(bill_type = 'rent' AND voided_at IS NULL, period_starts_on, NULL)) VIRTUAL,
  live_utility_period_id BIGINT UNSIGNED GENERATED ALWAYS AS (IF(voided_at IS NULL, utility_period_id, NULL)) VIRTUAL,
  created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  CONSTRAINT pk_bills PRIMARY KEY (id),
  CONSTRAINT uq_bills_bill_number UNIQUE (bill_number),
  CONSTRAINT chk_bills_rent_month CHECK (bill_type <> 'rent' OR is_opening_record = 1 OR period_starts_on IS NOT NULL),
  CONSTRAINT chk_bills_utility_period CHECK ((bill_type = 'utility' AND is_opening_record = 0) = (utility_period_id IS NOT NULL)),
  CONSTRAINT chk_bills_period CHECK ((period_starts_on IS NULL) = (period_ends_on IS NULL)),
  CONSTRAINT chk_bills_period_dates CHECK (period_ends_on >= period_starts_on),
  CONSTRAINT chk_bills_overdue CHECK (overdue_on > due_on),
  CONSTRAINT uq_bills_live_rent_month_stay UNIQUE (live_rent_month, stay_id),
  CONSTRAINT uq_bills_live_utility_period_stay UNIQUE (live_utility_period_id, stay_id),
  CONSTRAINT fk_bills_stays FOREIGN KEY (stay_id) REFERENCES stays (id) ON DELETE RESTRICT ON UPDATE RESTRICT,
  CONSTRAINT fk_bills_utility_periods FOREIGN KEY (utility_period_id) REFERENCES utility_periods (id) ON DELETE RESTRICT ON UPDATE RESTRICT
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

-- One charge for new damage or a lost item.
CREATE TABLE damage_charges (
  id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  stay_id BIGINT UNSIGNED NOT NULL,
  price_list_item_id BIGINT UNSIGNED NULL,
  description VARCHAR(500) NOT NULL,
  amount DECIMAL(12,2) NULL,
  photo_file_id BIGINT UNSIGNED NULL,
  approval_request_id BIGINT UNSIGNED NULL,
  task_id BIGINT UNSIGNED NULL,
  created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  CONSTRAINT pk_damage_charges PRIMARY KEY (id),
  CONSTRAINT uq_damage_charges_photo_file_id UNIQUE (photo_file_id),
  CONSTRAINT uq_damage_charges_approval_request_id UNIQUE (approval_request_id),
  CONSTRAINT chk_damage_charges_amount CHECK (amount > 0),
  CONSTRAINT chk_damage_charges_price_or_approval CHECK ((price_list_item_id IS NULL) = (amount IS NOT NULL) AND (price_list_item_id IS NULL) = (approval_request_id IS NOT NULL)),
  CONSTRAINT chk_damage_charges_photo CHECK (price_list_item_id IS NOT NULL OR photo_file_id IS NOT NULL),
  CONSTRAINT fk_damage_charges_stays FOREIGN KEY (stay_id) REFERENCES stays (id) ON DELETE RESTRICT ON UPDATE RESTRICT,
  CONSTRAINT fk_damage_charges_price_list_items FOREIGN KEY (price_list_item_id) REFERENCES price_list_items (id) ON DELETE RESTRICT ON UPDATE RESTRICT,
  CONSTRAINT fk_damage_charges_files FOREIGN KEY (photo_file_id) REFERENCES files (id) ON DELETE RESTRICT ON UPDATE RESTRICT,
  CONSTRAINT fk_damage_charges_approval_requests FOREIGN KEY (approval_request_id) REFERENCES approval_requests (id) ON DELETE RESTRICT ON UPDATE RESTRICT,
  CONSTRAINT fk_damage_charges_tasks FOREIGN KEY (task_id) REFERENCES tasks (id) ON DELETE RESTRICT ON UPDATE RESTRICT
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

-- One amount on a bill.
CREATE TABLE bill_lines (
  id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  bill_id BIGINT UNSIGNED NOT NULL,
  description VARCHAR(255) NOT NULL,
  amount DECIMAL(12,2) NOT NULL,
  damage_charge_id BIGINT UNSIGNED NULL,
  created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  CONSTRAINT pk_bill_lines PRIMARY KEY (id),
  CONSTRAINT uq_bill_lines_damage_charge_id UNIQUE (damage_charge_id),
  CONSTRAINT chk_bill_lines_amount CHECK (amount <> 0),
  CONSTRAINT fk_bill_lines_bills FOREIGN KEY (bill_id) REFERENCES bills (id) ON DELETE RESTRICT ON UPDATE RESTRICT,
  CONSTRAINT fk_bill_lines_damage_charges FOREIGN KEY (damage_charge_id) REFERENCES damage_charges (id) ON DELETE RESTRICT ON UPDATE RESTRICT
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

-- One request to reverse a wrong bill, or one bill that DAMS cancelled.
CREATE TABLE bill_reversals (
  id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  bill_id BIGINT UNSIGNED NOT NULL,
  kind ENUM('reversed','cancelled') NOT NULL,
  approval_request_id BIGINT UNSIGNED NULL,
  created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  CONSTRAINT pk_bill_reversals PRIMARY KEY (id),
  CONSTRAINT uq_bill_reversals_approval_request_id UNIQUE (approval_request_id),
  CONSTRAINT chk_bill_reversals_approval CHECK ((kind = 'reversed') = (approval_request_id IS NOT NULL)),
  CONSTRAINT fk_bill_reversals_bills FOREIGN KEY (bill_id) REFERENCES bills (id) ON DELETE RESTRICT ON UPDATE RESTRICT,
  CONSTRAINT fk_bill_reversals_approval_requests FOREIGN KEY (approval_request_id) REFERENCES approval_requests (id) ON DELETE RESTRICT ON UPDATE RESTRICT
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
