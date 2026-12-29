-- Details: docs/database-foundation.md

-- One approval area.
CREATE TABLE approval_areas (
  id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  code VARCHAR(20) NOT NULL,
  name VARCHAR(50) NOT NULL,
  created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  CONSTRAINT pk_approval_areas PRIMARY KEY (id),
  CONSTRAINT uq_approval_areas_code UNIQUE (code),
  CONSTRAINT uq_approval_areas_name UNIQUE (name)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

-- One area held by one admin, from the day it was given until it ended.
CREATE TABLE admin_areas (
  id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  user_id BIGINT UNSIGNED NOT NULL,
  approval_area_id BIGINT UNSIGNED NOT NULL,
  ended_at DATETIME NULL,
  live_area_id BIGINT UNSIGNED GENERATED ALWAYS AS (IF(ended_at IS NULL, approval_area_id, NULL)) VIRTUAL,
  created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  CONSTRAINT pk_admin_areas PRIMARY KEY (id),
  CONSTRAINT uq_admin_areas_live_area_user UNIQUE (live_area_id, user_id),
  CONSTRAINT fk_admin_areas_users FOREIGN KEY (user_id) REFERENCES users (id) ON DELETE RESTRICT ON UPDATE RESTRICT,
  CONSTRAINT fk_admin_areas_approval_areas FOREIGN KEY (approval_area_id) REFERENCES approval_areas (id) ON DELETE RESTRICT ON UPDATE RESTRICT
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

-- One temporary cover: one admin decides for another in one area between two dates.
CREATE TABLE approval_covers (
  id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  approval_area_id BIGINT UNSIGNED NOT NULL,
  covered_user_id BIGINT UNSIGNED NOT NULL,
  cover_user_id BIGINT UNSIGNED NOT NULL,
  starts_on DATE NOT NULL,
  ends_on DATE NOT NULL,
  created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  CONSTRAINT pk_approval_covers PRIMARY KEY (id),
  CONSTRAINT fk_approval_covers_approval_areas FOREIGN KEY (approval_area_id) REFERENCES approval_areas (id) ON DELETE RESTRICT ON UPDATE RESTRICT,
  CONSTRAINT fk_approval_covers_users_covered FOREIGN KEY (covered_user_id) REFERENCES users (id) ON DELETE RESTRICT ON UPDATE RESTRICT,
  CONSTRAINT fk_approval_covers_users_cover FOREIGN KEY (cover_user_id) REFERENCES users (id) ON DELETE RESTRICT ON UPDATE RESTRICT,
  CONSTRAINT chk_approval_covers_two_people CHECK (covered_user_id <> cover_user_id),
  CONSTRAINT chk_approval_covers_dates CHECK (ends_on >= starts_on)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

-- One kind of action that needs approval, with the area and the way it is decided.
CREATE TABLE approval_types (
  id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  code VARCHAR(50) NOT NULL,
  name VARCHAR(100) NOT NULL,
  approval_area_id BIGINT UNSIGNED NULL,
  decision_rule ENUM('area_admin','all_other_admins','objection_deadline','fixed_wait') NOT NULL,
  needs_second_admin TINYINT(1) NOT NULL DEFAULT 0,
  created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  CONSTRAINT pk_approval_types PRIMARY KEY (id),
  CONSTRAINT uq_approval_types_code UNIQUE (code),
  CONSTRAINT uq_approval_types_name UNIQUE (name),
  CONSTRAINT fk_approval_types_approval_areas FOREIGN KEY (approval_area_id) REFERENCES approval_areas (id) ON DELETE RESTRICT ON UPDATE RESTRICT,
  CONSTRAINT chk_approval_types_area CHECK ((decision_rule = 'area_admin') = (approval_area_id IS NOT NULL))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

-- One request. The details of what is requested are in the table of its own module, which points here.
CREATE TABLE approval_requests (
  id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  approval_type_id BIGINT UNSIGNED NOT NULL,
  requested_by_user_id BIGINT UNSIGNED NOT NULL,
  summary VARCHAR(255) NOT NULL,
  reason VARCHAR(1000) NULL,
  previous_request_id BIGINT UNSIGNED NULL,
  cancels_request_id BIGINT UNSIGNED NULL,
  outcome ENUM('approved','rejected','withdrawn') NULL,
  closed_at DATETIME NULL,
  created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  CONSTRAINT pk_approval_requests PRIMARY KEY (id),
  CONSTRAINT fk_approval_requests_approval_types FOREIGN KEY (approval_type_id) REFERENCES approval_types (id) ON DELETE RESTRICT ON UPDATE RESTRICT,
  CONSTRAINT fk_approval_requests_users FOREIGN KEY (requested_by_user_id) REFERENCES users (id) ON DELETE RESTRICT ON UPDATE RESTRICT,
  CONSTRAINT fk_approval_requests_previous FOREIGN KEY (previous_request_id) REFERENCES approval_requests (id) ON DELETE RESTRICT ON UPDATE RESTRICT,
  CONSTRAINT fk_approval_requests_cancels FOREIGN KEY (cancels_request_id) REFERENCES approval_requests (id) ON DELETE RESTRICT ON UPDATE RESTRICT,
  CONSTRAINT chk_approval_requests_closed CHECK ((outcome IS NULL) = (closed_at IS NULL)),
  INDEX idx_approval_requests_outcome_created (outcome, created_at)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

-- One admin's decision on one request. Adding an admin has one row for each other admin.
CREATE TABLE approval_decisions (
  id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  approval_request_id BIGINT UNSIGNED NOT NULL,
  decided_by_user_id BIGINT UNSIGNED NOT NULL,
  decision ENUM('approve','reject','object') NOT NULL,
  reason VARCHAR(1000) NULL,
  approval_cover_id BIGINT UNSIGNED NULL,
  created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  CONSTRAINT pk_approval_decisions PRIMARY KEY (id),
  CONSTRAINT uq_approval_decisions_request_admin UNIQUE (approval_request_id, decided_by_user_id),
  CONSTRAINT fk_approval_decisions_approval_requests FOREIGN KEY (approval_request_id) REFERENCES approval_requests (id) ON DELETE RESTRICT ON UPDATE RESTRICT,
  CONSTRAINT fk_approval_decisions_users FOREIGN KEY (decided_by_user_id) REFERENCES users (id) ON DELETE RESTRICT ON UPDATE RESTRICT,
  CONSTRAINT fk_approval_decisions_approval_covers FOREIGN KEY (approval_cover_id) REFERENCES approval_covers (id) ON DELETE RESTRICT ON UPDATE RESTRICT,
  CONSTRAINT chk_approval_decisions_reason CHECK (decision <> 'reject' OR reason IS NOT NULL)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

-- One request to add or remove an admin, take an area, or change the email address of an admin who lost access.
CREATE TABLE admin_changes (
  id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  approval_request_id BIGINT UNSIGNED NOT NULL,
  target_user_id BIGINT UNSIGNED NOT NULL,
  approval_area_id BIGINT UNSIGNED NULL,
  takes_over_user_id BIGINT UNSIGNED NULL,
  new_email VARCHAR(254) NULL,
  deadline_at DATETIME NULL,
  created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  CONSTRAINT pk_admin_changes PRIMARY KEY (id),
  CONSTRAINT uq_admin_changes_approval_request_id UNIQUE (approval_request_id),
  CONSTRAINT fk_admin_changes_approval_requests FOREIGN KEY (approval_request_id) REFERENCES approval_requests (id) ON DELETE RESTRICT ON UPDATE RESTRICT,
  CONSTRAINT fk_admin_changes_users_target FOREIGN KEY (target_user_id) REFERENCES users (id) ON DELETE RESTRICT ON UPDATE RESTRICT,
  CONSTRAINT fk_admin_changes_approval_areas FOREIGN KEY (approval_area_id) REFERENCES approval_areas (id) ON DELETE RESTRICT ON UPDATE RESTRICT,
  CONSTRAINT fk_admin_changes_users_takes_over FOREIGN KEY (takes_over_user_id) REFERENCES users (id) ON DELETE RESTRICT ON UPDATE RESTRICT,
  CONSTRAINT chk_admin_changes_takes_over CHECK (takes_over_user_id <> target_user_id),
  CONSTRAINT chk_admin_changes_area CHECK (approval_area_id IS NULL OR takes_over_user_id IS NOT NULL),
  CONSTRAINT chk_admin_changes_deadline CHECK (deadline_at >= created_at + INTERVAL 7 DAY)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
