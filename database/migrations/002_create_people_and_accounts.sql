-- Details: docs/database-foundation.md

-- One kind of valid ID.
CREATE TABLE id_types (
  id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  name VARCHAR(60) NOT NULL,
  created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  CONSTRAINT pk_id_types PRIMARY KEY (id),
  CONSTRAINT uq_id_types_name UNIQUE (name)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

-- One uploaded file. Other tables point to it, so its details are kept in one place. The table that points to it decides who may open it.
CREATE TABLE files (
  id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  storage_path VARCHAR(255) NULL,
  mime_type VARCHAR(100) NOT NULL,
  erased_at DATETIME NULL,
  created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  CONSTRAINT pk_files PRIMARY KEY (id),
  CONSTRAINT uq_files_storage_path UNIQUE (storage_path),
  CONSTRAINT chk_files_erased CHECK ((erased_at IS NULL) = (storage_path IS NOT NULL))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

-- One person whose details DAMS keeps, whatever they are: tenant, staff, admin, occupant, guardian or heir.
CREATE TABLE people (
  id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  full_name VARCHAR(150) NULL,
  sex ENUM('male','female') NULL,
  birth_date DATE NULL,
  mobile_number VARCHAR(20) NULL,
  photo_file_id BIGINT UNSIGNED NULL,
  id_type_id BIGINT UNSIGNED NULL,
  id_last4 VARCHAR(4) NULL,
  id_photo_file_id BIGINT UNSIGNED NULL,
  created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  CONSTRAINT pk_people PRIMARY KEY (id),
  CONSTRAINT fk_people_files_photo FOREIGN KEY (photo_file_id) REFERENCES files (id) ON DELETE RESTRICT ON UPDATE RESTRICT,
  CONSTRAINT fk_people_id_types FOREIGN KEY (id_type_id) REFERENCES id_types (id) ON DELETE RESTRICT ON UPDATE RESTRICT,
  CONSTRAINT fk_people_files_id_photo FOREIGN KEY (id_photo_file_id) REFERENCES files (id) ON DELETE RESTRICT ON UPDATE RESTRICT,
  CONSTRAINT chk_people_id_complete CHECK ((id_type_id IS NULL) = (id_last4 IS NULL)),
  INDEX idx_people_full_name (full_name),
  INDEX idx_people_mobile_number (mobile_number)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

-- One login account. A person has at most one.
CREATE TABLE users (
  id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  person_id BIGINT UNSIGNED NOT NULL,
  email VARCHAR(254) NULL,
  password_hash VARCHAR(255) NULL,
  is_admin TINYINT(1) NOT NULL DEFAULT 0,
  is_staff TINYINT(1) NOT NULL DEFAULT 0,
  is_tenant TINYINT(1) NOT NULL DEFAULT 0,
  work_ended_at DATETIME NULL,
  failed_login_count TINYINT UNSIGNED NOT NULL DEFAULT 0,
  login_blocked_until DATETIME NULL,
  logged_out_all_at DATETIME NULL,
  wants_normal_emails TINYINT(1) NOT NULL DEFAULT 1,
  wants_daily_emails TINYINT(1) NOT NULL DEFAULT 1,
  created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  CONSTRAINT pk_users PRIMARY KEY (id),
  CONSTRAINT uq_users_person_id UNIQUE (person_id),
  CONSTRAINT uq_users_email UNIQUE (email),
  CONSTRAINT fk_users_people FOREIGN KEY (person_id) REFERENCES people (id) ON DELETE RESTRICT ON UPDATE RESTRICT,
  CONSTRAINT chk_users_sides CHECK (is_admin IN (0,1) AND is_staff IN (0,1) AND is_tenant IN (0,1) AND (is_admin = 0 OR (is_staff = 0 AND is_tenant = 0))),
  CONSTRAINT chk_users_work_ended CHECK (work_ended_at IS NULL OR (is_admin = 0 AND is_staff = 0))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

-- One emailed link or code.
CREATE TABLE user_tokens (
  id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  user_id BIGINT UNSIGNED NOT NULL,
  purpose ENUM('invitation','password_reset','login_code','email_change') NOT NULL,
  token_hash CHAR(64) NOT NULL,
  new_email VARCHAR(254) NULL,
  wrong_tries TINYINT UNSIGNED NOT NULL DEFAULT 0,
  expires_at DATETIME NOT NULL,
  used_at DATETIME NULL,
  cancelled_at DATETIME NULL,
  live_purpose VARCHAR(20) GENERATED ALWAYS AS (IF(used_at IS NULL AND cancelled_at IS NULL, purpose, NULL)) VIRTUAL,
  created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  CONSTRAINT pk_user_tokens PRIMARY KEY (id),
  CONSTRAINT uq_user_tokens_token_hash UNIQUE (token_hash),
  CONSTRAINT uq_user_tokens_live_user UNIQUE (live_purpose, user_id),
  CONSTRAINT fk_user_tokens_users FOREIGN KEY (user_id) REFERENCES users (id) ON DELETE RESTRICT ON UPDATE RESTRICT,
  CONSTRAINT chk_user_tokens_new_email CHECK (new_email IS NULL OR purpose = 'email_change'),
  CONSTRAINT chk_user_tokens_one_end CHECK (used_at IS NULL OR cancelled_at IS NULL),
  CONSTRAINT chk_user_tokens_expiry CHECK (expires_at > created_at)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

-- One browser or phone remembered for 30 days, for people who need the 6-digit code.
CREATE TABLE user_devices (
  id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  user_id BIGINT UNSIGNED NOT NULL,
  token_hash CHAR(64) NOT NULL,
  expires_at DATETIME NOT NULL,
  created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  CONSTRAINT pk_user_devices PRIMARY KEY (id),
  CONSTRAINT uq_user_devices_token_hash UNIQUE (token_hash),
  CONSTRAINT fk_user_devices_users FOREIGN KEY (user_id) REFERENCES users (id) ON DELETE RESTRICT ON UPDATE RESTRICT,
  CONSTRAINT chk_user_devices_expiry CHECK (expires_at > created_at)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

-- One agreement by one person to one version of the privacy notice or the terms.
CREATE TABLE consents (
  id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  person_id BIGINT UNSIGNED NOT NULL,
  given_by_person_id BIGINT UNSIGNED NULL,
  document ENUM('privacy_notice','terms') NOT NULL,
  document_version VARCHAR(20) NOT NULL,
  agreed_on DATE NOT NULL,
  created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  CONSTRAINT pk_consents PRIMARY KEY (id),
  CONSTRAINT fk_consents_people FOREIGN KEY (person_id) REFERENCES people (id) ON DELETE RESTRICT ON UPDATE RESTRICT,
  CONSTRAINT fk_consents_people_given_by FOREIGN KEY (given_by_person_id) REFERENCES people (id) ON DELETE RESTRICT ON UPDATE RESTRICT,
  CONSTRAINT chk_consents_given_by CHECK (given_by_person_id <> person_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
