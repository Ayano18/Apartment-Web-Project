-- Details: docs/database-foundation.md

-- One kind of notice, with its level and email rule.
CREATE TABLE notification_types (
  id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  code VARCHAR(50) NOT NULL,
  name VARCHAR(100) NOT NULL,
  level ENUM('urgent','normal','daily_list') NOT NULL,
  email_rule ENUM('none','optional','always') NOT NULL,
  created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  CONSTRAINT pk_notification_types PRIMARY KEY (id),
  CONSTRAINT uq_notification_types_code UNIQUE (code),
  CONSTRAINT uq_notification_types_name UNIQUE (name),
  CONSTRAINT chk_notification_types_urgent CHECK (level <> 'urgent' OR email_rule = 'always')
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

-- One notice to one person.
CREATE TABLE notifications (
  id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  notification_type_id BIGINT UNSIGNED NOT NULL,
  person_id BIGINT UNSIGNED NOT NULL,
  message VARCHAR(500) NOT NULL,
  link_path VARCHAR(255) NULL,
  once_key VARCHAR(100) NULL,
  opened_at DATETIME NULL,
  email_status ENUM('not_needed','waiting','sent','not_sent') NOT NULL DEFAULT 'not_needed',
  email_sent_at DATETIME NULL,
  created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  CONSTRAINT pk_notifications PRIMARY KEY (id),
  CONSTRAINT uq_notifications_once_key UNIQUE (once_key),
  CONSTRAINT fk_notifications_notification_types FOREIGN KEY (notification_type_id) REFERENCES notification_types (id) ON DELETE RESTRICT ON UPDATE RESTRICT,
  CONSTRAINT fk_notifications_people FOREIGN KEY (person_id) REFERENCES people (id) ON DELETE RESTRICT ON UPDATE RESTRICT,
  CONSTRAINT chk_notifications_sent CHECK ((email_status = 'sent') = (email_sent_at IS NOT NULL)),
  INDEX idx_notifications_person_created (person_id, created_at),
  INDEX idx_notifications_email_status_created (email_status, created_at)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

-- One notice that staff told someone face to face, by call or on paper.
CREATE TABLE in_person_notices (
  id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  notification_id BIGINT UNSIGNED NOT NULL,
  told_by_user_id BIGINT UNSIGNED NOT NULL,
  method ENUM('face_to_face','call','printed_copy') NOT NULL,
  told_on DATE NOT NULL,
  signed_file_id BIGINT UNSIGNED NULL,
  witness_name VARCHAR(150) NULL,
  created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  CONSTRAINT pk_in_person_notices PRIMARY KEY (id),
  CONSTRAINT uq_in_person_notices_notification_id UNIQUE (notification_id),
  CONSTRAINT fk_in_person_notices_notifications FOREIGN KEY (notification_id) REFERENCES notifications (id) ON DELETE RESTRICT ON UPDATE RESTRICT,
  CONSTRAINT fk_in_person_notices_users FOREIGN KEY (told_by_user_id) REFERENCES users (id) ON DELETE RESTRICT ON UPDATE RESTRICT,
  CONSTRAINT fk_in_person_notices_files FOREIGN KEY (signed_file_id) REFERENCES files (id) ON DELETE RESTRICT ON UPDATE RESTRICT
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

-- One announcement on the portal's Home page.
CREATE TABLE announcements (
  id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  title VARCHAR(150) NOT NULL,
  body TEXT NOT NULL,
  property_id BIGINT UNSIGNED NULL,
  building_id BIGINT UNSIGNED NULL,
  ends_on DATE NOT NULL,
  is_emailed TINYINT(1) NOT NULL DEFAULT 0,
  edited_at DATETIME NULL,
  taken_down_at DATETIME NULL,
  created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  CONSTRAINT pk_announcements PRIMARY KEY (id),
  CONSTRAINT fk_announcements_properties FOREIGN KEY (property_id) REFERENCES properties (id) ON DELETE RESTRICT ON UPDATE RESTRICT,
  CONSTRAINT fk_announcements_buildings FOREIGN KEY (building_id) REFERENCES buildings (id) ON DELETE RESTRICT ON UPDATE RESTRICT,
  CONSTRAINT chk_announcements_audience CHECK (property_id IS NULL OR building_id IS NULL),
  CONSTRAINT chk_announcements_ends_on CHECK (ends_on >= DATE(created_at)),
  INDEX idx_announcements_ends_on (ends_on)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
