-- Tables used by tools, not by DAMS itself.

-- One migration file that was used on this database. The migrate command adds the rows.
CREATE TABLE migrations (
  file_name VARCHAR(255) NOT NULL,
  applied_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  CONSTRAINT pk_migrations PRIMARY KEY (file_name)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

-- One logged-in browser. The columns are the ones that express-mysql-session expects.
-- IF NOT EXISTS: the library makes this table itself if DAMS is started before the migrations are used.
CREATE TABLE IF NOT EXISTS sessions (
  session_id VARCHAR(128) COLLATE utf8mb4_bin NOT NULL,
  expires INT UNSIGNED NOT NULL,
  data MEDIUMTEXT COLLATE utf8mb4_bin NULL,
  CONSTRAINT pk_sessions PRIMARY KEY (session_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
