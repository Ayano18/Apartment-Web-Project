-- Details: docs/database-foundation.md

-- One building assigned to one staff member, from the day it was assigned until it ended.
CREATE TABLE user_buildings (
  id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  user_id BIGINT UNSIGNED NOT NULL,
  building_id BIGINT UNSIGNED NOT NULL,
  ended_at DATETIME NULL,
  live_building_id BIGINT UNSIGNED GENERATED ALWAYS AS (IF(ended_at IS NULL, building_id, NULL)) VIRTUAL,
  created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  CONSTRAINT pk_user_buildings PRIMARY KEY (id),
  CONSTRAINT uq_user_buildings_live_building_user UNIQUE (live_building_id, user_id),
  CONSTRAINT fk_user_buildings_users FOREIGN KEY (user_id) REFERENCES users (id) ON DELETE RESTRICT ON UPDATE RESTRICT,
  CONSTRAINT fk_user_buildings_buildings FOREIGN KEY (building_id) REFERENCES buildings (id) ON DELETE RESTRICT ON UPDATE RESTRICT
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
