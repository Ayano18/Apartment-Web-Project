-- Details: docs/database-tenancy.md

-- One tenant record. The name, phone number and ID are in `people`.
CREATE TABLE tenants (
  id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  person_id BIGINT UNSIGNED NOT NULL,
  registered_building_id BIGINT UNSIGNED NOT NULL,
  home_address VARCHAR(255) NULL,
  emergency_contact_name VARCHAR(150) NULL,
  emergency_contact_number VARCHAR(20) NULL,
  portal_closed_at DATETIME NULL,
  removal_paused_at DATETIME NULL,
  removal_pause_reason VARCHAR(1000) NULL,
  archived_at DATETIME NULL,
  duplicate_of_tenant_id BIGINT UNSIGNED NULL,
  created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  CONSTRAINT pk_tenants PRIMARY KEY (id),
  CONSTRAINT uq_tenants_person_id UNIQUE (person_id),
  CONSTRAINT chk_tenants_pause CHECK ((removal_paused_at IS NULL) = (removal_pause_reason IS NULL)),
  CONSTRAINT chk_tenants_duplicate CHECK (duplicate_of_tenant_id IS NULL OR archived_at IS NOT NULL),
  CONSTRAINT fk_tenants_people FOREIGN KEY (person_id) REFERENCES people (id) ON DELETE RESTRICT ON UPDATE RESTRICT,
  CONSTRAINT fk_tenants_buildings FOREIGN KEY (registered_building_id) REFERENCES buildings (id) ON DELETE RESTRICT ON UPDATE RESTRICT,
  CONSTRAINT fk_tenants_tenants FOREIGN KEY (duplicate_of_tenant_id) REFERENCES tenants (id) ON DELETE RESTRICT ON UPDATE RESTRICT
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

-- One parent or guardian of one tenant under 18. The name, phone number and ID are in `people`.
CREATE TABLE guardians (
  id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  tenant_id BIGINT UNSIGNED NOT NULL,
  person_id BIGINT UNSIGNED NOT NULL,
  relationship VARCHAR(60) NULL,
  email VARCHAR(254) NULL,
  is_emailed TINYINT(1) NOT NULL DEFAULT 1,
  created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  CONSTRAINT pk_guardians PRIMARY KEY (id),
  CONSTRAINT uq_guardians_tenant_person UNIQUE (tenant_id, person_id),
  CONSTRAINT fk_guardians_tenants FOREIGN KEY (tenant_id) REFERENCES tenants (id) ON DELETE RESTRICT ON UPDATE RESTRICT,
  CONSTRAINT fk_guardians_people FOREIGN KEY (person_id) REFERENCES people (id) ON DELETE RESTRICT ON UPDATE RESTRICT
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

-- One block that an admin allowed, with the reason. Staff can then continue once.
CREATE TABLE admin_exceptions (
  id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  person_id BIGINT UNSIGNED NOT NULL,
  kind ENUM('past_eviction','unpaid_balance','no_id','different_person','overdue_renewal','overdue_transfer','overdue_main_tenant_change','rent_increase','deposit_amount','past_date') NOT NULL,
  allowed_amount DECIMAL(12,2) NULL,
  allowed_by_user_id BIGINT UNSIGNED NOT NULL,
  reason VARCHAR(1000) NOT NULL,
  used_at DATETIME NULL,
  created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  CONSTRAINT pk_admin_exceptions PRIMARY KEY (id),
  CONSTRAINT chk_admin_exceptions_amount CHECK ((kind IN ('rent_increase', 'deposit_amount')) = (allowed_amount IS NOT NULL)),
  CONSTRAINT fk_admin_exceptions_people FOREIGN KEY (person_id) REFERENCES people (id) ON DELETE RESTRICT ON UPDATE RESTRICT,
  CONSTRAINT fk_admin_exceptions_users FOREIGN KEY (allowed_by_user_id) REFERENCES users (id) ON DELETE RESTRICT ON UPDATE RESTRICT
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
