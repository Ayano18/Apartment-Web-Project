-- Details: docs/database-properties-and-rooms.md

-- One property, such as Sunrise Dormitory.
CREATE TABLE properties (
  id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  name VARCHAR(150) NOT NULL,
  address VARCHAR(255) NOT NULL,
  status ENUM('requested','active','archived','not_added') NOT NULL DEFAULT 'requested',
  approval_request_id BIGINT UNSIGNED NOT NULL,
  live_name VARCHAR(150) GENERATED ALWAYS AS (IF(status = 'active', name, NULL)) VIRTUAL,
  created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  CONSTRAINT pk_properties PRIMARY KEY (id),
  CONSTRAINT uq_properties_live_name UNIQUE (live_name),
  CONSTRAINT fk_properties_approval_requests FOREIGN KEY (approval_request_id) REFERENCES approval_requests (id) ON DELETE RESTRICT ON UPDATE RESTRICT
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

-- One building of a property.
CREATE TABLE buildings (
  id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  property_id BIGINT UNSIGNED NOT NULL,
  name VARCHAR(100) NOT NULL,
  address VARCHAR(255) NULL,
  meter_reading_day TINYINT UNSIGNED NULL,
  status ENUM('requested','active','archived','not_added') NOT NULL DEFAULT 'requested',
  approval_request_id BIGINT UNSIGNED NOT NULL,
  live_name VARCHAR(100) GENERATED ALWAYS AS (IF(status = 'active', name, NULL)) VIRTUAL,
  created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  CONSTRAINT pk_buildings PRIMARY KEY (id),
  CONSTRAINT chk_buildings_reading_day CHECK (meter_reading_day BETWEEN 1 AND 28),
  CONSTRAINT uq_buildings_live_name_property UNIQUE (live_name, property_id),
  CONSTRAINT fk_buildings_properties FOREIGN KEY (property_id) REFERENCES properties (id) ON DELETE RESTRICT ON UPDATE RESTRICT,
  CONSTRAINT fk_buildings_approval_requests FOREIGN KEY (approval_request_id) REFERENCES approval_requests (id) ON DELETE RESTRICT ON UPDATE RESTRICT
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

-- One floor of a building.
CREATE TABLE floors (
  id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  building_id BIGINT UNSIGNED NOT NULL,
  name VARCHAR(60) NOT NULL,
  status ENUM('requested','active','archived','not_added') NOT NULL DEFAULT 'requested',
  approval_request_id BIGINT UNSIGNED NOT NULL,
  live_name VARCHAR(60) GENERATED ALWAYS AS (IF(status = 'active', name, NULL)) VIRTUAL,
  created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  CONSTRAINT pk_floors PRIMARY KEY (id),
  CONSTRAINT uq_floors_building_floor UNIQUE (building_id, id),
  CONSTRAINT uq_floors_live_name_building UNIQUE (live_name, building_id),
  CONSTRAINT fk_floors_buildings FOREIGN KEY (building_id) REFERENCES buildings (id) ON DELETE RESTRICT ON UPDATE RESTRICT,
  CONSTRAINT fk_floors_approval_requests FOREIGN KEY (approval_request_id) REFERENCES approval_requests (id) ON DELETE RESTRICT ON UPDATE RESTRICT
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

-- One room type, such as Studio or Bed space.
CREATE TABLE room_types (
  id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  name VARCHAR(60) NOT NULL,
  rental_mode ENUM('room','bed') NOT NULL,
  default_capacity SMALLINT UNSIGNED NOT NULL,
  deactivated_at DATETIME NULL,
  created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  CONSTRAINT pk_room_types PRIMARY KEY (id),
  CONSTRAINT uq_room_types_name UNIQUE (name),
  CONSTRAINT chk_room_types_capacity CHECK (default_capacity >= 1)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

-- One room.
CREATE TABLE rooms (
  id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  building_id BIGINT UNSIGNED NOT NULL,
  floor_id BIGINT UNSIGNED NOT NULL,
  room_number VARCHAR(20) NOT NULL,
  room_type_id BIGINT UNSIGNED NOT NULL,
  capacity SMALLINT UNSIGNED NULL,
  sex_setting ENUM('male_only','female_only','mixed') NOT NULL,
  stay_setting ENUM('monthly','daily','both') NULL,
  is_rent_controlled TINYINT(1) NOT NULL DEFAULT 0,
  status ENUM('requested','active','archived','not_added') NOT NULL DEFAULT 'requested',
  approval_request_id BIGINT UNSIGNED NOT NULL,
  live_room_number VARCHAR(20) GENERATED ALWAYS AS (IF(status = 'active', room_number, NULL)) VIRTUAL,
  created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  CONSTRAINT pk_rooms PRIMARY KEY (id),
  CONSTRAINT fk_rooms_floors FOREIGN KEY (building_id, floor_id) REFERENCES floors (building_id, id) ON DELETE RESTRICT ON UPDATE RESTRICT,
  CONSTRAINT chk_rooms_capacity CHECK (capacity >= 1),
  CONSTRAINT chk_rooms_rental_mode CHECK ((capacity IS NULL) = (stay_setting IS NOT NULL)),
  CONSTRAINT chk_rooms_bed_room_not_mixed CHECK (stay_setting IS NULL OR sex_setting <> 'mixed'),
  CONSTRAINT uq_rooms_live_number_building UNIQUE (live_room_number, building_id),
  CONSTRAINT fk_rooms_room_types FOREIGN KEY (room_type_id) REFERENCES room_types (id) ON DELETE RESTRICT ON UPDATE RESTRICT,
  CONSTRAINT fk_rooms_approval_requests FOREIGN KEY (approval_request_id) REFERENCES approval_requests (id) ON DELETE RESTRICT ON UPDATE RESTRICT
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

-- One bed in a room that is rented by bed.
CREATE TABLE beds (
  id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  room_id BIGINT UNSIGNED NOT NULL,
  label VARCHAR(20) NOT NULL,
  status ENUM('requested','active','archived','not_added') NOT NULL DEFAULT 'requested',
  approval_request_id BIGINT UNSIGNED NOT NULL,
  live_label VARCHAR(20) GENERATED ALWAYS AS (IF(status = 'active', label, NULL)) VIRTUAL,
  created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  CONSTRAINT pk_beds PRIMARY KEY (id),
  CONSTRAINT uq_beds_live_label_room UNIQUE (live_label, room_id),
  CONSTRAINT fk_beds_rooms FOREIGN KEY (room_id) REFERENCES rooms (id) ON DELETE RESTRICT ON UPDATE RESTRICT,
  CONSTRAINT fk_beds_approval_requests FOREIGN KEY (approval_request_id) REFERENCES approval_requests (id) ON DELETE RESTRICT ON UPDATE RESTRICT
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
