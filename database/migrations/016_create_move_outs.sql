-- Details: docs/database-tenancy.md, docs/database-money.md

-- One request from the portal to renew a contract or move out. Repair requests are in `tasks`.
CREATE TABLE tenant_requests (
  id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  tenancy_id BIGINT UNSIGNED NOT NULL,
  kind ENUM('renewal','move_out') NOT NULL,
  contract_months SMALLINT UNSIGNED NULL,
  move_out_on DATE NULL,
  closed_at DATETIME NULL,
  result ENUM('done','refused','cancelled_by_tenant') NULL,
  answer VARCHAR(1000) NULL,
  created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  CONSTRAINT pk_tenant_requests PRIMARY KEY (id),
  CONSTRAINT chk_tenant_requests_details CHECK ((kind = 'renewal') = (contract_months IS NOT NULL) AND (kind = 'move_out') = (move_out_on IS NOT NULL)),
  CONSTRAINT chk_tenant_requests_months CHECK (contract_months >= 1),
  CONSTRAINT chk_tenant_requests_closed CHECK ((closed_at IS NULL) = (result IS NULL)),
  CONSTRAINT fk_tenant_requests_tenancies FOREIGN KEY (tenancy_id) REFERENCES tenancies (id) ON DELETE RESTRICT ON UPDATE RESTRICT
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

-- One reason for moving out, and what it causes.
CREATE TABLE move_out_reasons (
  id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  code VARCHAR(40) NOT NULL,
  name VARCHAR(100) NOT NULL,
  needs_approval TINYINT(1) NOT NULL DEFAULT 0,
  is_admin_only TINYINT(1) NOT NULL DEFAULT 0,
  is_warned_on_return TINYINT(1) NOT NULL DEFAULT 0,
  created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  CONSTRAINT pk_move_out_reasons PRIMARY KEY (id),
  CONSTRAINT uq_move_out_reasons_code UNIQUE (code),
  CONSTRAINT uq_move_out_reasons_name UNIQUE (name)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

-- One planned or finished move-out. The day the tenant really left is in `stays`.
CREATE TABLE move_outs (
  id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  tenancy_id BIGINT UNSIGNED NOT NULL,
  move_out_reason_id BIGINT UNSIGNED NOT NULL,
  tenant_request_id BIGINT UNSIGNED NULL,
  notice_on DATE NULL,
  planned_on DATE NOT NULL,
  explanation VARCHAR(1000) NULL,
  legal_ground ENUM('owner_needs_it','ordered_repairs','contract_expired') NULL,
  last_contact_on DATE NULL,
  belongings_witness_name VARCHAR(150) NULL,
  approval_request_id BIGINT UNSIGNED NULL,
  danger_decision ENUM('dangerous','not_dangerous') NULL,
  danger_reason VARCHAR(1000) NULL,
  danger_decided_by_user_id BIGINT UNSIGNED NULL,
  cancelled_at DATETIME NULL,
  live_tenancy_id BIGINT UNSIGNED GENERATED ALWAYS AS (IF(cancelled_at IS NULL, tenancy_id, NULL)) VIRTUAL,
  created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  CONSTRAINT pk_move_outs PRIMARY KEY (id),
  CONSTRAINT uq_move_outs_tenant_request_id UNIQUE (tenant_request_id),
  CONSTRAINT uq_move_outs_approval_request_id UNIQUE (approval_request_id),
  CONSTRAINT chk_move_outs_one_notice CHECK (tenant_request_id IS NULL OR notice_on IS NULL),
  CONSTRAINT chk_move_outs_danger CHECK ((danger_decision IS NULL) = (danger_reason IS NULL) AND (danger_decision IS NULL) = (danger_decided_by_user_id IS NULL)),
  CONSTRAINT uq_move_outs_live_tenancy_id UNIQUE (live_tenancy_id),
  CONSTRAINT fk_move_outs_tenancies FOREIGN KEY (tenancy_id) REFERENCES tenancies (id) ON DELETE RESTRICT ON UPDATE RESTRICT,
  CONSTRAINT fk_move_outs_move_out_reasons FOREIGN KEY (move_out_reason_id) REFERENCES move_out_reasons (id) ON DELETE RESTRICT ON UPDATE RESTRICT,
  CONSTRAINT fk_move_outs_tenant_requests FOREIGN KEY (tenant_request_id) REFERENCES tenant_requests (id) ON DELETE RESTRICT ON UPDATE RESTRICT,
  CONSTRAINT fk_move_outs_approval_requests FOREIGN KEY (approval_request_id) REFERENCES approval_requests (id) ON DELETE RESTRICT ON UPDATE RESTRICT,
  CONSTRAINT fk_move_outs_users FOREIGN KEY (danger_decided_by_user_id) REFERENCES users (id) ON DELETE RESTRICT ON UPDATE RESTRICT
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

-- One document or photo of a move-out.
CREATE TABLE move_out_files (
  id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  move_out_id BIGINT UNSIGNED NOT NULL,
  file_id BIGINT UNSIGNED NOT NULL,
  kind ENUM('court_document','death_document','heir_proof','belongings','danger_photo','signed_paper') NOT NULL,
  description VARCHAR(255) NULL,
  created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  CONSTRAINT pk_move_out_files PRIMARY KEY (id),
  CONSTRAINT uq_move_out_files_file_id UNIQUE (file_id),
  CONSTRAINT fk_move_out_files_move_outs FOREIGN KEY (move_out_id) REFERENCES move_outs (id) ON DELETE RESTRICT ON UPDATE RESTRICT,
  CONSTRAINT fk_move_out_files_files FOREIGN KEY (file_id) REFERENCES files (id) ON DELETE RESTRICT ON UPDATE RESTRICT
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

-- One attempt to reach a tenant.
CREATE TABLE contact_attempts (
  id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  tenancy_id BIGINT UNSIGNED NOT NULL,
  attempted_at DATETIME NOT NULL,
  contacted ENUM('tenant','emergency_contact') NOT NULL,
  method ENUM('call','text','email','visit','letter') NOT NULL,
  is_final_notice TINYINT(1) NOT NULL DEFAULT 0,
  result VARCHAR(500) NOT NULL,
  created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  CONSTRAINT pk_contact_attempts PRIMARY KEY (id),
  CONSTRAINT fk_contact_attempts_tenancies FOREIGN KEY (tenancy_id) REFERENCES tenancies (id) ON DELETE RESTRICT ON UPDATE RESTRICT
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

-- One request to mark a former tenant's balance as uncollectible.
CREATE TABLE uncollectible_marks (
  id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  tenancy_id BIGINT UNSIGNED NOT NULL,
  approval_request_id BIGINT UNSIGNED NOT NULL,
  removed_at DATETIME NULL,
  created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  CONSTRAINT pk_uncollectible_marks PRIMARY KEY (id),
  CONSTRAINT uq_uncollectible_marks_approval_request_id UNIQUE (approval_request_id),
  CONSTRAINT fk_uncollectible_marks_tenancies FOREIGN KEY (tenancy_id) REFERENCES tenancies (id) ON DELETE RESTRICT ON UPDATE RESTRICT,
  CONSTRAINT fk_uncollectible_marks_approval_requests FOREIGN KEY (approval_request_id) REFERENCES approval_requests (id) ON DELETE RESTRICT ON UPDATE RESTRICT
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
