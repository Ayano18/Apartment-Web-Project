-- Details: docs/database-money.md

-- One way of charging electricity or water in a building or a room, from a date.
CREATE TABLE utility_charge_rules (
  id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  building_id BIGINT UNSIGNED NULL,
  room_id BIGINT UNSIGNED NULL,
  utility ENUM('electricity','water') NOT NULL,
  way ENUM('room_meter','shared','fixed','included','tenant_pays_company','same_as_building') NOT NULL,
  fixed_amount DECIMAL(12,2) NULL,
  starts_on DATE NOT NULL,
  approval_request_id BIGINT UNSIGNED NOT NULL,
  created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  CONSTRAINT pk_utility_charge_rules PRIMARY KEY (id),
  CONSTRAINT chk_utility_charge_rules_building_or_room CHECK ((building_id IS NULL) <> (room_id IS NULL)),
  CONSTRAINT chk_utility_charge_rules_fixed CHECK ((way = 'fixed') = (fixed_amount IS NOT NULL)),
  CONSTRAINT chk_utility_charge_rules_fixed_amount CHECK (fixed_amount > 0),
  CONSTRAINT chk_utility_charge_rules_whole_building CHECK (way <> 'shared' OR building_id IS NOT NULL),
  CONSTRAINT chk_utility_charge_rules_one_room CHECK (way <> 'same_as_building' OR room_id IS NOT NULL),
  CONSTRAINT fk_utility_charge_rules_buildings FOREIGN KEY (building_id) REFERENCES buildings (id) ON DELETE RESTRICT ON UPDATE RESTRICT,
  CONSTRAINT fk_utility_charge_rules_rooms FOREIGN KEY (room_id) REFERENCES rooms (id) ON DELETE RESTRICT ON UPDATE RESTRICT,
  CONSTRAINT fk_utility_charge_rules_approval_requests FOREIGN KEY (approval_request_id) REFERENCES approval_requests (id) ON DELETE RESTRICT ON UPDATE RESTRICT
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

-- One monthly cycle of a building.
CREATE TABLE utility_periods (
  id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  building_id BIGINT UNSIGNED NOT NULL,
  starts_on DATE NOT NULL,
  ends_on DATE NOT NULL,
  issued_at DATETIME NULL,
  created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  CONSTRAINT pk_utility_periods PRIMARY KEY (id),
  CONSTRAINT chk_utility_periods_dates CHECK (ends_on > starts_on),
  CONSTRAINT uq_utility_periods_building_start UNIQUE (building_id, starts_on),
  CONSTRAINT fk_utility_periods_buildings FOREIGN KEY (building_id) REFERENCES buildings (id) ON DELETE RESTRICT ON UPDATE RESTRICT
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

-- One electric or water meter of a room.
CREATE TABLE meters (
  id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  room_id BIGINT UNSIGNED NOT NULL,
  utility ENUM('electricity','water') NOT NULL,
  meter_number VARCHAR(40) NULL,
  installed_on DATE NOT NULL,
  removed_on DATE NULL,
  live_utility VARCHAR(20) GENERATED ALWAYS AS (IF(removed_on IS NULL, utility, NULL)) VIRTUAL,
  created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  CONSTRAINT pk_meters PRIMARY KEY (id),
  CONSTRAINT chk_meters_dates CHECK (removed_on >= installed_on),
  CONSTRAINT uq_meters_live_utility_room UNIQUE (live_utility, room_id),
  CONSTRAINT fk_meters_rooms FOREIGN KEY (room_id) REFERENCES rooms (id) ON DELETE RESTRICT ON UPDATE RESTRICT
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

-- One reading of a meter.
CREATE TABLE meter_readings (
  id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  meter_id BIGINT UNSIGNED NOT NULL,
  read_on DATE NOT NULL,
  reading DECIMAL(12,3) NOT NULL,
  kind ENUM('monthly','moving','starting') NOT NULL,
  estimate_reason ENUM('missed','broken') NULL,
  photo_file_id BIGINT UNSIGNED NULL,
  created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  CONSTRAINT pk_meter_readings PRIMARY KEY (id),
  CONSTRAINT uq_meter_readings_photo_file_id UNIQUE (photo_file_id),
  CONSTRAINT chk_meter_readings_reading CHECK (reading >= 0),
  CONSTRAINT chk_meter_readings_photo CHECK (photo_file_id IS NOT NULL OR estimate_reason IS NOT NULL OR kind = 'starting'),
  CONSTRAINT uq_meter_readings_meter_date UNIQUE (meter_id, read_on),
  CONSTRAINT fk_meter_readings_meters FOREIGN KEY (meter_id) REFERENCES meters (id) ON DELETE RESTRICT ON UPDATE RESTRICT,
  CONSTRAINT fk_meter_readings_files FOREIGN KEY (photo_file_id) REFERENCES files (id) ON DELETE RESTRICT ON UPDATE RESTRICT
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
