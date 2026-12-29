-- Details: docs/database-tenancy.md

-- One temporary move to another room or bed during a repair. The stay does not change.
CREATE TABLE temporary_moves (
  id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  stay_id BIGINT UNSIGNED NOT NULL,
  room_id BIGINT UNSIGNED NULL,
  bed_id BIGINT UNSIGNED NULL,
  task_id BIGINT UNSIGNED NOT NULL,
  starts_on DATE NOT NULL,
  expected_return_on DATE NOT NULL,
  returned_on DATE NULL,
  live_stay_id BIGINT UNSIGNED GENERATED ALWAYS AS (IF(returned_on IS NULL, stay_id, NULL)) VIRTUAL,
  live_room_id BIGINT UNSIGNED GENERATED ALWAYS AS (IF(returned_on IS NULL, room_id, NULL)) VIRTUAL,
  live_bed_id BIGINT UNSIGNED GENERATED ALWAYS AS (IF(returned_on IS NULL, bed_id, NULL)) VIRTUAL,
  created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  CONSTRAINT pk_temporary_moves PRIMARY KEY (id),
  CONSTRAINT chk_temporary_moves_room_or_bed CHECK ((room_id IS NULL) <> (bed_id IS NULL)),
  CONSTRAINT chk_temporary_moves_dates CHECK (expected_return_on >= starts_on AND returned_on >= starts_on),
  CONSTRAINT uq_temporary_moves_live_stay_id UNIQUE (live_stay_id),
  CONSTRAINT uq_temporary_moves_live_room_id UNIQUE (live_room_id),
  CONSTRAINT uq_temporary_moves_live_bed_id UNIQUE (live_bed_id),
  CONSTRAINT fk_temporary_moves_stays FOREIGN KEY (stay_id) REFERENCES stays (id) ON DELETE RESTRICT ON UPDATE RESTRICT,
  CONSTRAINT fk_temporary_moves_rooms FOREIGN KEY (room_id) REFERENCES rooms (id) ON DELETE RESTRICT ON UPDATE RESTRICT,
  CONSTRAINT fk_temporary_moves_beds FOREIGN KEY (bed_id) REFERENCES beds (id) ON DELETE RESTRICT ON UPDATE RESTRICT,
  CONSTRAINT fk_temporary_moves_tasks FOREIGN KEY (task_id) REFERENCES tasks (id) ON DELETE RESTRICT ON UPDATE RESTRICT
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

-- One thing that belongs in a room or bed space, such as a fan or key.
CREATE TABLE checklist_items (
  id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  room_id BIGINT UNSIGNED NULL,
  bed_id BIGINT UNSIGNED NULL,
  name VARCHAR(100) NOT NULL,
  removed_at DATETIME NULL,
  created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  CONSTRAINT pk_checklist_items PRIMARY KEY (id),
  CONSTRAINT chk_checklist_items_room_or_bed CHECK ((room_id IS NULL) <> (bed_id IS NULL)),
  CONSTRAINT fk_checklist_items_rooms FOREIGN KEY (room_id) REFERENCES rooms (id) ON DELETE RESTRICT ON UPDATE RESTRICT,
  CONSTRAINT fk_checklist_items_beds FOREIGN KEY (bed_id) REFERENCES beds (id) ON DELETE RESTRICT ON UPDATE RESTRICT
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

-- One filled-in room checklist.
CREATE TABLE checklists (
  id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  stay_id BIGINT UNSIGNED NULL,
  temporary_move_id BIGINT UNSIGNED NULL,
  kind ENUM('move_in','move_out') NOT NULL,
  checked_on DATE NOT NULL,
  signed_file_id BIGINT UNSIGNED NULL,
  created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  CONSTRAINT pk_checklists PRIMARY KEY (id),
  CONSTRAINT uq_checklists_signed_file_id UNIQUE (signed_file_id),
  CONSTRAINT chk_checklists_stay_or_move CHECK ((stay_id IS NULL) <> (temporary_move_id IS NULL)),
  CONSTRAINT uq_checklists_kind_stay UNIQUE (kind, stay_id),
  CONSTRAINT uq_checklists_kind_move UNIQUE (kind, temporary_move_id),
  CONSTRAINT fk_checklists_stays FOREIGN KEY (stay_id) REFERENCES stays (id) ON DELETE RESTRICT ON UPDATE RESTRICT,
  CONSTRAINT fk_checklists_temporary_moves FOREIGN KEY (temporary_move_id) REFERENCES temporary_moves (id) ON DELETE RESTRICT ON UPDATE RESTRICT,
  CONSTRAINT fk_checklists_files FOREIGN KEY (signed_file_id) REFERENCES files (id) ON DELETE RESTRICT ON UPDATE RESTRICT
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

-- The condition of one item on one checklist.
CREATE TABLE checklist_results (
  checklist_id BIGINT UNSIGNED NOT NULL,
  checklist_item_id BIGINT UNSIGNED NOT NULL,
  item_condition ENUM('good','damaged','missing') NOT NULL,
  photo_file_id BIGINT UNSIGNED NULL,
  note VARCHAR(255) NULL,
  created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  CONSTRAINT pk_checklist_results PRIMARY KEY (checklist_id, checklist_item_id),
  CONSTRAINT uq_checklist_results_photo_file_id UNIQUE (photo_file_id),
  CONSTRAINT chk_checklist_results_photo CHECK (item_condition = 'good' OR photo_file_id IS NOT NULL),
  CONSTRAINT fk_checklist_results_checklists FOREIGN KEY (checklist_id) REFERENCES checklists (id) ON DELETE RESTRICT ON UPDATE RESTRICT,
  CONSTRAINT fk_checklist_results_checklist_items FOREIGN KEY (checklist_item_id) REFERENCES checklist_items (id) ON DELETE RESTRICT ON UPDATE RESTRICT,
  CONSTRAINT fk_checklist_results_files FOREIGN KEY (photo_file_id) REFERENCES files (id) ON DELETE RESTRICT ON UPDATE RESTRICT
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
