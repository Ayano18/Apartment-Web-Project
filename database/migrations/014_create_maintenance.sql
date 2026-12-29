-- Details: docs/database-maintenance-and-overview.md

-- One schedule that makes DAMS create the same task regularly.
CREATE TABLE repeating_tasks (
  id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  task_type ENUM('repair','cleaning') NOT NULL,
  building_id BIGINT UNSIGNED NULL,
  shared_area VARCHAR(100) NULL,
  room_id BIGINT UNSIGNED NULL,
  bed_id BIGINT UNSIGNED NULL,
  description VARCHAR(1000) NOT NULL,
  usual_worker_user_id BIGINT UNSIGNED NULL,
  every_count SMALLINT UNSIGNED NOT NULL,
  every_unit ENUM('day','week','month') NOT NULL,
  starts_on DATE NOT NULL,
  paused_at DATETIME NULL,
  created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  CONSTRAINT pk_repeating_tasks PRIMARY KEY (id),
  CONSTRAINT chk_repeating_tasks_one_place CHECK ((building_id IS NOT NULL) + (room_id IS NOT NULL) + (bed_id IS NOT NULL) = 1),
  CONSTRAINT chk_repeating_tasks_shared_area CHECK ((building_id IS NULL) = (shared_area IS NULL)),
  CONSTRAINT chk_repeating_tasks_every CHECK (every_count >= 1),
  CONSTRAINT fk_repeating_tasks_buildings FOREIGN KEY (building_id) REFERENCES buildings (id) ON DELETE RESTRICT ON UPDATE RESTRICT,
  CONSTRAINT fk_repeating_tasks_rooms FOREIGN KEY (room_id) REFERENCES rooms (id) ON DELETE RESTRICT ON UPDATE RESTRICT,
  CONSTRAINT fk_repeating_tasks_beds FOREIGN KEY (bed_id) REFERENCES beds (id) ON DELETE RESTRICT ON UPDATE RESTRICT,
  CONSTRAINT fk_repeating_tasks_users FOREIGN KEY (usual_worker_user_id) REFERENCES users (id) ON DELETE RESTRICT ON UPDATE RESTRICT
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

-- One repair or cleaning job. Its stage is the newest row in `task_updates`.
CREATE TABLE tasks (
  id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  task_type ENUM('repair','cleaning') NOT NULL,
  building_id BIGINT UNSIGNED NULL,
  shared_area VARCHAR(100) NULL,
  room_id BIGINT UNSIGNED NULL,
  bed_id BIGINT UNSIGNED NULL,
  description VARCHAR(1000) NOT NULL,
  urgency ENUM('normal','emergency') NOT NULL DEFAULT 'normal',
  target_on DATE NOT NULL,
  reported_by_user_id BIGINT UNSIGNED NULL,
  told_by_name VARCHAR(150) NULL,
  visit_times VARCHAR(255) NULL,
  may_enter TINYINT(1) NULL,
  worker_user_id BIGINT UNSIGNED NULL,
  repairman_name VARCHAR(150) NULL,
  repairman_shop VARCHAR(150) NULL,
  repairman_number VARCHAR(20) NULL,
  is_tenant_damage TINYINT(1) NOT NULL DEFAULT 0,
  fixed_confirmed_at DATETIME NULL,
  earlier_task_id BIGINT UNSIGNED NULL,
  cleaning_cause ENUM('move_out','check_out','transfer','temporary_move') NULL,
  repeating_task_id BIGINT UNSIGNED NULL,
  repeat_due_on DATE NULL,
  created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  CONSTRAINT pk_tasks PRIMARY KEY (id),
  CONSTRAINT chk_tasks_one_place CHECK ((building_id IS NOT NULL) + (room_id IS NOT NULL) + (bed_id IS NOT NULL) = 1),
  CONSTRAINT chk_tasks_shared_area CHECK ((building_id IS NULL) = (shared_area IS NULL)),
  CONSTRAINT chk_tasks_cleaning_cause CHECK (cleaning_cause IS NULL OR task_type = 'cleaning'),
  CONSTRAINT chk_tasks_repeating CHECK ((repeating_task_id IS NULL) = (repeat_due_on IS NULL)),
  CONSTRAINT uq_tasks_due_repeating UNIQUE (repeat_due_on, repeating_task_id),
  CONSTRAINT fk_tasks_buildings FOREIGN KEY (building_id) REFERENCES buildings (id) ON DELETE RESTRICT ON UPDATE RESTRICT,
  CONSTRAINT fk_tasks_rooms FOREIGN KEY (room_id) REFERENCES rooms (id) ON DELETE RESTRICT ON UPDATE RESTRICT,
  CONSTRAINT fk_tasks_beds FOREIGN KEY (bed_id) REFERENCES beds (id) ON DELETE RESTRICT ON UPDATE RESTRICT,
  CONSTRAINT fk_tasks_users_reported_by_user FOREIGN KEY (reported_by_user_id) REFERENCES users (id) ON DELETE RESTRICT ON UPDATE RESTRICT,
  CONSTRAINT fk_tasks_users_worker_user FOREIGN KEY (worker_user_id) REFERENCES users (id) ON DELETE RESTRICT ON UPDATE RESTRICT,
  CONSTRAINT fk_tasks_tasks FOREIGN KEY (earlier_task_id) REFERENCES tasks (id) ON DELETE RESTRICT ON UPDATE RESTRICT,
  CONSTRAINT fk_tasks_repeating_tasks FOREIGN KEY (repeating_task_id) REFERENCES repeating_tasks (id) ON DELETE RESTRICT ON UPDATE RESTRICT
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

-- One change in the progress of a task.
CREATE TABLE task_updates (
  id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  task_id BIGINT UNSIGNED NOT NULL,
  stage ENUM('reported','assigned','in_progress','hold_requested','on_hold','done','cancelled') NOT NULL,
  changed_by_user_id BIGINT UNSIGNED NULL,
  reason VARCHAR(1000) NULL,
  expected_on DATE NULL,
  is_for_approval TINYINT(1) NOT NULL DEFAULT 0,
  created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  CONSTRAINT pk_task_updates PRIMARY KEY (id),
  CONSTRAINT chk_task_updates_hold CHECK (stage NOT IN ('hold_requested', 'on_hold') OR (reason IS NOT NULL AND (expected_on IS NOT NULL OR is_for_approval = 1))),
  CONSTRAINT chk_task_updates_cancelled CHECK (stage <> 'cancelled' OR reason IS NOT NULL),
  CONSTRAINT fk_task_updates_tasks FOREIGN KEY (task_id) REFERENCES tasks (id) ON DELETE RESTRICT ON UPDATE RESTRICT,
  CONSTRAINT fk_task_updates_users FOREIGN KEY (changed_by_user_id) REFERENCES users (id) ON DELETE RESTRICT ON UPDATE RESTRICT
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

-- One visit to an occupied room, planned or in an emergency.
CREATE TABLE task_visits (
  id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  task_id BIGINT UNSIGNED NULL,
  room_id BIGINT UNSIGNED NULL,
  kind ENUM('tenant_asked','owner_needs','emergency') NOT NULL,
  planned_at DATETIME NULL,
  entered_at DATETIME NULL,
  entered_by_user_id BIGINT UNSIGNED NULL,
  reason VARCHAR(1000) NULL,
  cancelled_at DATETIME NULL,
  created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  CONSTRAINT pk_task_visits PRIMARY KEY (id),
  CONSTRAINT chk_task_visits_task_or_room CHECK ((task_id IS NULL) <> (room_id IS NULL)),
  CONSTRAINT chk_task_visits_planned CHECK (kind = 'emergency' OR planned_at IS NOT NULL),
  CONSTRAINT chk_task_visits_emergency CHECK (kind <> 'emergency' OR (entered_at IS NOT NULL AND reason IS NOT NULL)),
  CONSTRAINT chk_task_visits_entered CHECK ((entered_at IS NULL) = (entered_by_user_id IS NULL)),
  CONSTRAINT chk_task_visits_room_reason CHECK (room_id IS NULL OR reason IS NOT NULL),
  CONSTRAINT fk_task_visits_tasks FOREIGN KEY (task_id) REFERENCES tasks (id) ON DELETE RESTRICT ON UPDATE RESTRICT,
  CONSTRAINT fk_task_visits_rooms FOREIGN KEY (room_id) REFERENCES rooms (id) ON DELETE RESTRICT ON UPDATE RESTRICT,
  CONSTRAINT fk_task_visits_users FOREIGN KEY (entered_by_user_id) REFERENCES users (id) ON DELETE RESTRICT ON UPDATE RESTRICT
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

-- One photo of a task.
CREATE TABLE task_photos (
  id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  task_id BIGINT UNSIGNED NOT NULL,
  file_id BIGINT UNSIGNED NOT NULL,
  kind ENUM('problem','finished','tenant_damage') NOT NULL,
  created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  CONSTRAINT pk_task_photos PRIMARY KEY (id),
  CONSTRAINT uq_task_photos_file_id UNIQUE (file_id),
  CONSTRAINT fk_task_photos_tasks FOREIGN KEY (task_id) REFERENCES tasks (id) ON DELETE RESTRICT ON UPDATE RESTRICT,
  CONSTRAINT fk_task_photos_files FOREIGN KEY (file_id) REFERENCES files (id) ON DELETE RESTRICT ON UPDATE RESTRICT
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

-- One report that a room or bed is not safe to use. New rentals are blocked while it is open.
CREATE TABLE unsafe_reports (
  id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  task_id BIGINT UNSIGNED NOT NULL,
  ended_at DATETIME NULL,
  ended_by_user_id BIGINT UNSIGNED NULL,
  unavailable_period_id BIGINT UNSIGNED NULL,
  safe_reason VARCHAR(1000) NULL,
  created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  CONSTRAINT pk_unsafe_reports PRIMARY KEY (id),
  CONSTRAINT uq_unsafe_reports_task_id UNIQUE (task_id),
  CONSTRAINT chk_unsafe_reports_ended CHECK ((ended_at IS NULL) = (ended_by_user_id IS NULL) AND (unavailable_period_id IS NOT NULL) + (safe_reason IS NOT NULL) = (ended_at IS NOT NULL)),
  CONSTRAINT fk_unsafe_reports_tasks FOREIGN KEY (task_id) REFERENCES tasks (id) ON DELETE RESTRICT ON UPDATE RESTRICT,
  CONSTRAINT fk_unsafe_reports_users FOREIGN KEY (ended_by_user_id) REFERENCES users (id) ON DELETE RESTRICT ON UPDATE RESTRICT,
  CONSTRAINT fk_unsafe_reports_unavailable_periods FOREIGN KEY (unavailable_period_id) REFERENCES unavailable_periods (id) ON DELETE RESTRICT ON UPDATE RESTRICT
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
