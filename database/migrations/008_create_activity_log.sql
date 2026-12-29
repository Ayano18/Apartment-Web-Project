-- Details: docs/database-foundation.md, docs/database-maintenance-and-overview.md

-- One kind of action that the log records.
CREATE TABLE activity_types (
  id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  code VARCHAR(60) NOT NULL,
  name VARCHAR(150) NOT NULL,
  module ENUM('authentication','users_roles','approvals','notifications','activity_log','settings','properties_rooms','tenants','room_assignments','tenant_portal','billing','utilities','payments','expenses','maintenance','dashboard','reports') NOT NULL,
  is_admin_only TINYINT(1) NOT NULL DEFAULT 0,
  needs_review TINYINT(1) NOT NULL DEFAULT 0,
  created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  CONSTRAINT pk_activity_types PRIMARY KEY (id),
  CONSTRAINT uq_activity_types_code UNIQUE (code),
  CONSTRAINT uq_activity_types_name UNIQUE (name)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

-- One action. This is the Actions tab.
CREATE TABLE activity_log (
  id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  activity_type_id BIGINT UNSIGNED NOT NULL,
  user_id BIGINT UNSIGNED NULL,
  acted_as ENUM('admin','staff','tenant') NULL,
  person_id BIGINT UNSIGNED NULL,
  building_id BIGINT UNSIGNED NULL,
  record_type VARCHAR(50) NULL,
  record_id BIGINT UNSIGNED NULL,
  before_values JSON NULL,
  after_values JSON NULL,
  reason VARCHAR(1000) NULL,
  is_self_approved TINYINT(1) NOT NULL DEFAULT 0,
  is_same_person TINYINT(1) NOT NULL DEFAULT 0,
  covering_for_user_id BIGINT UNSIGNED NULL,
  device VARCHAR(255) NULL,
  ip_address VARCHAR(45) NULL,
  created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  CONSTRAINT pk_activity_log PRIMARY KEY (id),
  CONSTRAINT fk_activity_log_activity_types FOREIGN KEY (activity_type_id) REFERENCES activity_types (id) ON DELETE RESTRICT ON UPDATE RESTRICT,
  CONSTRAINT fk_activity_log_users FOREIGN KEY (user_id) REFERENCES users (id) ON DELETE RESTRICT ON UPDATE RESTRICT,
  CONSTRAINT fk_activity_log_people FOREIGN KEY (person_id) REFERENCES people (id) ON DELETE RESTRICT ON UPDATE RESTRICT,
  CONSTRAINT fk_activity_log_buildings FOREIGN KEY (building_id) REFERENCES buildings (id) ON DELETE RESTRICT ON UPDATE RESTRICT,
  CONSTRAINT fk_activity_log_users_covering_for FOREIGN KEY (covering_for_user_id) REFERENCES users (id) ON DELETE RESTRICT ON UPDATE RESTRICT,
  CONSTRAINT chk_activity_log_record CHECK ((record_type IS NULL) = (record_id IS NULL)),
  CONSTRAINT chk_activity_log_actor CHECK (acted_as IS NULL OR user_id IS NOT NULL),
  INDEX idx_activity_log_created (created_at),
  INDEX idx_activity_log_user_created (user_id, created_at),
  INDEX idx_activity_log_building_created (building_id, created_at),
  INDEX idx_activity_log_type_created (activity_type_id, created_at),
  INDEX idx_activity_log_record (record_type, record_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

-- One page or record opened, or one search. This is the Pages opened tab.
CREATE TABLE page_views (
  id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  user_id BIGINT UNSIGNED NOT NULL,
  path VARCHAR(255) NOT NULL,
  search_text VARCHAR(255) NULL,
  building_id BIGINT UNSIGNED NULL,
  device VARCHAR(255) NOT NULL,
  ip_address VARCHAR(45) NOT NULL,
  created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  CONSTRAINT pk_page_views PRIMARY KEY (id),
  CONSTRAINT fk_page_views_users FOREIGN KEY (user_id) REFERENCES users (id) ON DELETE RESTRICT ON UPDATE RESTRICT,
  CONSTRAINT fk_page_views_buildings FOREIGN KEY (building_id) REFERENCES buildings (id) ON DELETE RESTRICT ON UPDATE RESTRICT,
  INDEX idx_page_views_created (created_at),
  INDEX idx_page_views_user_created (user_id, created_at),
  INDEX idx_page_views_building_created (building_id, created_at)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

-- One Admin Review item that an admin marked Reviewed.
CREATE TABLE admin_reviews (
  id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  activity_log_id BIGINT UNSIGNED NOT NULL,
  reviewed_by_user_id BIGINT UNSIGNED NOT NULL,
  note VARCHAR(1000) NULL,
  created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  CONSTRAINT pk_admin_reviews PRIMARY KEY (id),
  CONSTRAINT uq_admin_reviews_activity_log_id UNIQUE (activity_log_id),
  CONSTRAINT fk_admin_reviews_activity_log FOREIGN KEY (activity_log_id) REFERENCES activity_log (id) ON DELETE RESTRICT ON UPDATE RESTRICT,
  CONSTRAINT fk_admin_reviews_users FOREIGN KEY (reviewed_by_user_id) REFERENCES users (id) ON DELETE RESTRICT ON UPDATE RESTRICT
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
