-- Details: docs/database-tenancy.md

-- One unbroken rental by one tenant, from move-in to move-out. It has one deposit and one set of billing dates.
CREATE TABLE tenancies (
  id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  tenant_id BIGINT UNSIGNED NOT NULL,
  billing_starts_on DATE NULL,
  is_opening_record TINYINT(1) NOT NULL DEFAULT 0,
  cancelled_at DATETIME NULL,
  closed_at DATETIME NULL,
  created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  CONSTRAINT pk_tenancies PRIMARY KEY (id),
  CONSTRAINT chk_tenancies_one_end CHECK (cancelled_at IS NULL OR closed_at IS NULL),
  CONSTRAINT fk_tenancies_tenants FOREIGN KEY (tenant_id) REFERENCES tenants (id) ON DELETE RESTRICT ON UPDATE RESTRICT
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

-- One rental contract, printed by DAMS and signed on paper.
CREATE TABLE contracts (
  id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  tenancy_id BIGINT UNSIGNED NOT NULL,
  starts_on DATE NOT NULL,
  ends_on DATE NOT NULL,
  rent_amount DECIMAL(12,2) NOT NULL,
  deposit_amount DECIMAL(12,2) NOT NULL,
  signed_on DATE NULL,
  signed_file_id BIGINT UNSIGNED NULL,
  is_signed_by_guardian TINYINT(1) NOT NULL DEFAULT 0,
  cancelled_at DATETIME NULL,
  created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  CONSTRAINT pk_contracts PRIMARY KEY (id),
  CONSTRAINT uq_contracts_signed_file_id UNIQUE (signed_file_id),
  CONSTRAINT chk_contracts_dates CHECK (ends_on > starts_on),
  CONSTRAINT chk_contracts_amounts CHECK (rent_amount > 0 AND deposit_amount >= 0),
  CONSTRAINT fk_contracts_tenancies FOREIGN KEY (tenancy_id) REFERENCES tenancies (id) ON DELETE RESTRICT ON UPDATE RESTRICT,
  CONSTRAINT fk_contracts_files FOREIGN KEY (signed_file_id) REFERENCES files (id) ON DELETE RESTRICT ON UPDATE RESTRICT
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

-- One tenant in one room or bed, with a start and an end.
CREATE TABLE stays (
  id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  tenancy_id BIGINT UNSIGNED NOT NULL,
  room_id BIGINT UNSIGNED NULL,
  bed_id BIGINT UNSIGNED NULL,
  stay_type ENUM('monthly','daily') NOT NULL,
  reservation_id BIGINT UNSIGNED NULL,
  starts_on DATE NOT NULL,
  planned_end_on DATE NULL,
  ended_on DATE NULL,
  transfer_reason VARCHAR(1000) NULL,
  transfer_slip_file_id BIGINT UNSIGNED NULL,
  is_owner_caused TINYINT(1) NOT NULL DEFAULT 0,
  voided_at DATETIME NULL,
  live_room_id BIGINT UNSIGNED GENERATED ALWAYS AS (IF(ended_on IS NULL AND voided_at IS NULL, room_id, NULL)) VIRTUAL,
  live_bed_id BIGINT UNSIGNED GENERATED ALWAYS AS (IF(ended_on IS NULL AND voided_at IS NULL, bed_id, NULL)) VIRTUAL,
  live_reservation_id BIGINT UNSIGNED GENERATED ALWAYS AS (IF(voided_at IS NULL, reservation_id, NULL)) VIRTUAL,
  created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  CONSTRAINT pk_stays PRIMARY KEY (id),
  CONSTRAINT chk_stays_room_or_bed CHECK ((room_id IS NULL) <> (bed_id IS NULL)),
  CONSTRAINT chk_stays_daily_bed CHECK (stay_type = 'monthly' OR bed_id IS NOT NULL),
  CONSTRAINT chk_stays_planned_end CHECK ((stay_type = 'daily') = (planned_end_on IS NOT NULL)),
  CONSTRAINT chk_stays_dates CHECK (planned_end_on > starts_on AND ended_on >= starts_on),
  CONSTRAINT chk_stays_transfer CHECK (transfer_reason IS NOT NULL OR (transfer_slip_file_id IS NULL AND is_owner_caused = 0)),
  CONSTRAINT uq_stays_live_room_id UNIQUE (live_room_id),
  CONSTRAINT uq_stays_live_bed_id UNIQUE (live_bed_id),
  CONSTRAINT uq_stays_live_reservation_id UNIQUE (live_reservation_id),
  CONSTRAINT fk_stays_tenancies FOREIGN KEY (tenancy_id) REFERENCES tenancies (id) ON DELETE RESTRICT ON UPDATE RESTRICT,
  CONSTRAINT fk_stays_rooms FOREIGN KEY (room_id) REFERENCES rooms (id) ON DELETE RESTRICT ON UPDATE RESTRICT,
  CONSTRAINT fk_stays_beds FOREIGN KEY (bed_id) REFERENCES beds (id) ON DELETE RESTRICT ON UPDATE RESTRICT,
  CONSTRAINT fk_stays_reservations FOREIGN KEY (reservation_id) REFERENCES reservations (id) ON DELETE RESTRICT ON UPDATE RESTRICT,
  CONSTRAINT fk_stays_files FOREIGN KEY (transfer_slip_file_id) REFERENCES files (id) ON DELETE RESTRICT ON UPDATE RESTRICT
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

-- One saved rate of a stay, from a date. A stay keeps its own rate when the room's price changes.
CREATE TABLE stay_rates (
  id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  stay_id BIGINT UNSIGNED NOT NULL,
  amount DECIMAL(12,2) NOT NULL,
  starts_on DATE NOT NULL,
  rate_id BIGINT UNSIGNED NULL,
  contract_id BIGINT UNSIGNED NULL,
  cancelled_at DATETIME NULL,
  live_starts_on DATE GENERATED ALWAYS AS (IF(cancelled_at IS NULL, starts_on, NULL)) VIRTUAL,
  created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  CONSTRAINT pk_stay_rates PRIMARY KEY (id),
  CONSTRAINT chk_stay_rates_amount CHECK (amount > 0),
  CONSTRAINT chk_stay_rates_one_source CHECK (rate_id IS NULL OR contract_id IS NULL),
  CONSTRAINT uq_stay_rates_live_date_stay UNIQUE (live_starts_on, stay_id),
  CONSTRAINT fk_stay_rates_stays FOREIGN KEY (stay_id) REFERENCES stays (id) ON DELETE RESTRICT ON UPDATE RESTRICT,
  CONSTRAINT fk_stay_rates_rates FOREIGN KEY (rate_id) REFERENCES rates (id) ON DELETE RESTRICT ON UPDATE RESTRICT,
  CONSTRAINT fk_stay_rates_contracts FOREIGN KEY (contract_id) REFERENCES contracts (id) ON DELETE RESTRICT ON UPDATE RESTRICT
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

-- One other person living in a whole room with the main tenant. The name, phone number and ID are in `people`.
CREATE TABLE occupants (
  id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  stay_id BIGINT UNSIGNED NOT NULL,
  person_id BIGINT UNSIGNED NOT NULL,
  relationship VARCHAR(60) NULL,
  moved_in_on DATE NOT NULL,
  moved_out_on DATE NULL,
  created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  CONSTRAINT pk_occupants PRIMARY KEY (id),
  CONSTRAINT chk_occupants_dates CHECK (moved_out_on >= moved_in_on),
  CONSTRAINT uq_occupants_stay_person_date UNIQUE (stay_id, person_id, moved_in_on),
  CONSTRAINT fk_occupants_stays FOREIGN KEY (stay_id) REFERENCES stays (id) ON DELETE RESTRICT ON UPDATE RESTRICT,
  CONSTRAINT fk_occupants_people FOREIGN KEY (person_id) REFERENCES people (id) ON DELETE RESTRICT ON UPDATE RESTRICT
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

-- One handover of a whole room to another occupant.
CREATE TABLE main_tenant_changes (
  id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  occupant_id BIGINT UNSIGNED NOT NULL,
  changes_on DATE NOT NULL,
  approval_request_id BIGINT UNSIGNED NULL,
  new_tenancy_id BIGINT UNSIGNED NULL,
  created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  CONSTRAINT pk_main_tenant_changes PRIMARY KEY (id),
  CONSTRAINT uq_main_tenant_changes_approval_request_id UNIQUE (approval_request_id),
  CONSTRAINT uq_main_tenant_changes_new_tenancy_id UNIQUE (new_tenancy_id),
  CONSTRAINT fk_main_tenant_changes_occupants FOREIGN KEY (occupant_id) REFERENCES occupants (id) ON DELETE RESTRICT ON UPDATE RESTRICT,
  CONSTRAINT fk_main_tenant_changes_approval_requests FOREIGN KEY (approval_request_id) REFERENCES approval_requests (id) ON DELETE RESTRICT ON UPDATE RESTRICT,
  CONSTRAINT fk_main_tenant_changes_tenancies FOREIGN KEY (new_tenancy_id) REFERENCES tenancies (id) ON DELETE RESTRICT ON UPDATE RESTRICT
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

-- One request to void a wrong stay, with the correct one if there is one.
CREATE TABLE stay_voids (
  id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  approval_request_id BIGINT UNSIGNED NOT NULL,
  stay_id BIGINT UNSIGNED NOT NULL,
  correct_room_id BIGINT UNSIGNED NULL,
  correct_bed_id BIGINT UNSIGNED NULL,
  correct_starts_on DATE NULL,
  correct_ended_on DATE NULL,
  correct_rate_amount DECIMAL(12,2) NULL,
  new_stay_id BIGINT UNSIGNED NULL,
  created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  CONSTRAINT pk_stay_voids PRIMARY KEY (id),
  CONSTRAINT uq_stay_voids_approval_request_id UNIQUE (approval_request_id),
  CONSTRAINT uq_stay_voids_new_stay_id UNIQUE (new_stay_id),
  CONSTRAINT chk_stay_voids_complete CHECK (((correct_room_id IS NULL) <> (correct_bed_id IS NULL)) = (correct_starts_on IS NOT NULL) AND (correct_starts_on IS NULL) = (correct_rate_amount IS NULL) AND (correct_room_id IS NULL OR correct_bed_id IS NULL)),
  CONSTRAINT chk_stay_voids_dates CHECK (correct_ended_on >= correct_starts_on),
  CONSTRAINT chk_stay_voids_rate CHECK (correct_rate_amount > 0),
  CONSTRAINT fk_stay_voids_approval_requests FOREIGN KEY (approval_request_id) REFERENCES approval_requests (id) ON DELETE RESTRICT ON UPDATE RESTRICT,
  CONSTRAINT fk_stay_voids_stays_stay FOREIGN KEY (stay_id) REFERENCES stays (id) ON DELETE RESTRICT ON UPDATE RESTRICT,
  CONSTRAINT fk_stay_voids_rooms FOREIGN KEY (correct_room_id) REFERENCES rooms (id) ON DELETE RESTRICT ON UPDATE RESTRICT,
  CONSTRAINT fk_stay_voids_beds FOREIGN KEY (correct_bed_id) REFERENCES beds (id) ON DELETE RESTRICT ON UPDATE RESTRICT,
  CONSTRAINT fk_stay_voids_stays_new_stay FOREIGN KEY (new_stay_id) REFERENCES stays (id) ON DELETE RESTRICT ON UPDATE RESTRICT
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
