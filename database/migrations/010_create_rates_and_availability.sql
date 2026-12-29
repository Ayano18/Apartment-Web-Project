-- Details: docs/database-properties-and-rooms.md

-- One requested change to a room's type, capacity, sex setting or Rent Control answer. After approval, DAMS changes the room.
CREATE TABLE room_changes (
  id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  approval_request_id BIGINT UNSIGNED NOT NULL,
  room_id BIGINT UNSIGNED NOT NULL,
  new_room_type_id BIGINT UNSIGNED NULL,
  new_capacity SMALLINT UNSIGNED NULL,
  new_stay_setting ENUM('monthly','daily','both') NULL,
  new_sex_setting ENUM('male_only','female_only','mixed') NULL,
  new_is_rent_controlled TINYINT(1) NULL,
  created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  CONSTRAINT pk_room_changes PRIMARY KEY (id),
  CONSTRAINT uq_room_changes_approval_request_id UNIQUE (approval_request_id),
  CONSTRAINT chk_room_changes_something CHECK (COALESCE(new_room_type_id, new_capacity, new_stay_setting, new_sex_setting, new_is_rent_controlled) IS NOT NULL),
  CONSTRAINT chk_room_changes_capacity CHECK (new_capacity >= 1),
  CONSTRAINT fk_room_changes_approval_requests FOREIGN KEY (approval_request_id) REFERENCES approval_requests (id) ON DELETE RESTRICT ON UPDATE RESTRICT,
  CONSTRAINT fk_room_changes_rooms FOREIGN KEY (room_id) REFERENCES rooms (id) ON DELETE RESTRICT ON UPDATE RESTRICT,
  CONSTRAINT fk_room_changes_room_types FOREIGN KEY (new_room_type_id) REFERENCES room_types (id) ON DELETE RESTRICT ON UPDATE RESTRICT
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

-- One price of a room or a bed, from a date. The newest approved price that has started is the current one.
CREATE TABLE rates (
  id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  room_id BIGINT UNSIGNED NULL,
  bed_id BIGINT UNSIGNED NULL,
  rate_type ENUM('monthly','nightly') NOT NULL,
  amount DECIMAL(12,2) NOT NULL,
  starts_on DATE NOT NULL,
  applies_to ENUM('new_tenants','everyone') NOT NULL,
  approval_request_id BIGINT UNSIGNED NOT NULL,
  created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  CONSTRAINT pk_rates PRIMARY KEY (id),
  CONSTRAINT chk_rates_room_or_bed CHECK ((room_id IS NULL) <> (bed_id IS NULL)),
  CONSTRAINT chk_rates_amount CHECK (amount > 0),
  CONSTRAINT fk_rates_rooms FOREIGN KEY (room_id) REFERENCES rooms (id) ON DELETE RESTRICT ON UPDATE RESTRICT,
  CONSTRAINT fk_rates_beds FOREIGN KEY (bed_id) REFERENCES beds (id) ON DELETE RESTRICT ON UPDATE RESTRICT,
  CONSTRAINT fk_rates_approval_requests FOREIGN KEY (approval_request_id) REFERENCES approval_requests (id) ON DELETE RESTRICT ON UPDATE RESTRICT
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

-- One period in which a room or bed is Under maintenance or Not available for rent.
CREATE TABLE unavailable_periods (
  id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  room_id BIGINT UNSIGNED NULL,
  bed_id BIGINT UNSIGNED NULL,
  kind ENUM('under_maintenance','not_for_rent') NOT NULL,
  purpose ENUM('owner_use','renovation','storage','staff_housing','other') NULL,
  reason VARCHAR(1000) NULL,
  starts_on DATE NOT NULL,
  expected_end_on DATE NULL,
  ended_on DATE NULL,
  approval_request_id BIGINT UNSIGNED NULL,
  end_approval_request_id BIGINT UNSIGNED NULL,
  created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  CONSTRAINT pk_unavailable_periods PRIMARY KEY (id),
  CONSTRAINT uq_unavailable_periods_approval_request_id UNIQUE (approval_request_id),
  CONSTRAINT uq_unavailable_periods_end_approval_request_id UNIQUE (end_approval_request_id),
  CONSTRAINT chk_unavailable_periods_room_or_bed CHECK ((room_id IS NULL) <> (bed_id IS NULL)),
  CONSTRAINT chk_unavailable_periods_purpose CHECK ((kind = 'not_for_rent') = (purpose IS NOT NULL)),
  CONSTRAINT chk_unavailable_periods_reason CHECK ((purpose IS NOT NULL AND purpose <> 'other') OR reason IS NOT NULL),
  CONSTRAINT chk_unavailable_periods_approval CHECK ((kind = 'not_for_rent') = (approval_request_id IS NOT NULL)),
  CONSTRAINT chk_unavailable_periods_end_date CHECK ((kind = 'under_maintenance') = (expected_end_on IS NOT NULL)),
  CONSTRAINT chk_unavailable_periods_end_approval CHECK (end_approval_request_id IS NULL OR kind = 'not_for_rent'),
  CONSTRAINT chk_unavailable_periods_dates CHECK (expected_end_on >= starts_on AND ended_on >= starts_on),
  CONSTRAINT fk_unavailable_periods_rooms FOREIGN KEY (room_id) REFERENCES rooms (id) ON DELETE RESTRICT ON UPDATE RESTRICT,
  CONSTRAINT fk_unavailable_periods_beds FOREIGN KEY (bed_id) REFERENCES beds (id) ON DELETE RESTRICT ON UPDATE RESTRICT,
  CONSTRAINT fk_unavailable_periods_approval_requests_approval_request FOREIGN KEY (approval_request_id) REFERENCES approval_requests (id) ON DELETE RESTRICT ON UPDATE RESTRICT,
  CONSTRAINT fk_unavailable_periods_approval_requests_end_approval_request FOREIGN KEY (end_approval_request_id) REFERENCES approval_requests (id) ON DELETE RESTRICT ON UPDATE RESTRICT
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

-- The number of owner's family or live-in staff in a room or bed that is not for rent, from a date.
CREATE TABLE nonpaying_headcounts (
  id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  unavailable_period_id BIGINT UNSIGNED NOT NULL,
  starts_on DATE NOT NULL,
  people_count SMALLINT UNSIGNED NOT NULL,
  created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  CONSTRAINT pk_nonpaying_headcounts PRIMARY KEY (id),
  CONSTRAINT uq_nonpaying_headcounts_period_date UNIQUE (unavailable_period_id, starts_on),
  CONSTRAINT fk_nonpaying_headcounts_unavailable_periods FOREIGN KEY (unavailable_period_id) REFERENCES unavailable_periods (id) ON DELETE RESTRICT ON UPDATE RESTRICT
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

-- One property, building, floor, room or bed in one request to archive or restore.
CREATE TABLE archive_request_items (
  id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  approval_request_id BIGINT UNSIGNED NOT NULL,
  property_id BIGINT UNSIGNED NULL,
  building_id BIGINT UNSIGNED NULL,
  floor_id BIGINT UNSIGNED NULL,
  room_id BIGINT UNSIGNED NULL,
  bed_id BIGINT UNSIGNED NULL,
  created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  CONSTRAINT pk_archive_request_items PRIMARY KEY (id),
  CONSTRAINT chk_archive_request_items_one_thing CHECK ((property_id IS NOT NULL) + (building_id IS NOT NULL) + (floor_id IS NOT NULL) + (room_id IS NOT NULL) + (bed_id IS NOT NULL) = 1),
  CONSTRAINT fk_archive_request_items_approval_requests FOREIGN KEY (approval_request_id) REFERENCES approval_requests (id) ON DELETE RESTRICT ON UPDATE RESTRICT,
  CONSTRAINT fk_archive_request_items_properties FOREIGN KEY (property_id) REFERENCES properties (id) ON DELETE RESTRICT ON UPDATE RESTRICT,
  CONSTRAINT fk_archive_request_items_buildings FOREIGN KEY (building_id) REFERENCES buildings (id) ON DELETE RESTRICT ON UPDATE RESTRICT,
  CONSTRAINT fk_archive_request_items_floors FOREIGN KEY (floor_id) REFERENCES floors (id) ON DELETE RESTRICT ON UPDATE RESTRICT,
  CONSTRAINT fk_archive_request_items_rooms FOREIGN KEY (room_id) REFERENCES rooms (id) ON DELETE RESTRICT ON UPDATE RESTRICT,
  CONSTRAINT fk_archive_request_items_beds FOREIGN KEY (bed_id) REFERENCES beds (id) ON DELETE RESTRICT ON UPDATE RESTRICT
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
