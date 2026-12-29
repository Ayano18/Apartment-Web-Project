-- Details: docs/database-properties-and-rooms.md

-- One version of the refund rules. The newest approved version is the current one.
CREATE TABLE refund_rules (
  id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  daily_free_cancel_days SMALLINT UNSIGNED NOT NULL,
  daily_kept_nights SMALLINT UNSIGNED NOT NULL,
  monthly_free_cancel_days SMALLINT UNSIGNED NOT NULL,
  monthly_late_refund_percent DECIMAL(5,2) NOT NULL,
  approval_request_id BIGINT UNSIGNED NULL,
  created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  CONSTRAINT pk_refund_rules PRIMARY KEY (id),
  CONSTRAINT uq_refund_rules_approval_request_id UNIQUE (approval_request_id),
  CONSTRAINT chk_refund_rules_percent CHECK (monthly_late_refund_percent BETWEEN 0 AND 100),
  CONSTRAINT fk_refund_rules_approval_requests FOREIGN KEY (approval_request_id) REFERENCES approval_requests (id) ON DELETE RESTRICT ON UPDATE RESTRICT
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

-- One reservation of one room or bed.
CREATE TABLE reservations (
  id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  tenant_id BIGINT UNSIGNED NOT NULL,
  room_id BIGINT UNSIGNED NULL,
  bed_id BIGINT UNSIGNED NULL,
  stay_type ENUM('monthly','daily') NOT NULL,
  starts_on DATE NOT NULL,
  ends_on DATE NULL,
  rate_amount DECIMAL(12,2) NOT NULL,
  check_in_time TIME NOT NULL,
  refund_rule_id BIGINT UNSIGNED NOT NULL,
  pay_by DATETIME NOT NULL,
  cancelled_at DATETIME NULL,
  cancel_reason ENUM('guest_cancelled','did_not_arrive','not_paid','lost_to_other_guest','owner_at_fault','dates_changed_late','entered_wrongly') NULL,
  cancel_note VARCHAR(1000) NULL,
  created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  CONSTRAINT pk_reservations PRIMARY KEY (id),
  CONSTRAINT chk_reservations_room_or_bed CHECK ((room_id IS NULL) <> (bed_id IS NULL)),
  CONSTRAINT chk_reservations_daily_bed CHECK (stay_type = 'monthly' OR bed_id IS NOT NULL),
  CONSTRAINT chk_reservations_end_date CHECK ((stay_type = 'daily') = (ends_on IS NOT NULL)),
  CONSTRAINT chk_reservations_dates CHECK (ends_on > starts_on),
  CONSTRAINT chk_reservations_rate CHECK (rate_amount > 0),
  CONSTRAINT chk_reservations_cancelled CHECK ((cancelled_at IS NULL) = (cancel_reason IS NULL)),
  CONSTRAINT fk_reservations_tenants FOREIGN KEY (tenant_id) REFERENCES tenants (id) ON DELETE RESTRICT ON UPDATE RESTRICT,
  CONSTRAINT fk_reservations_rooms FOREIGN KEY (room_id) REFERENCES rooms (id) ON DELETE RESTRICT ON UPDATE RESTRICT,
  CONSTRAINT fk_reservations_beds FOREIGN KEY (bed_id) REFERENCES beds (id) ON DELETE RESTRICT ON UPDATE RESTRICT,
  CONSTRAINT fk_reservations_refund_rules FOREIGN KEY (refund_rule_id) REFERENCES refund_rules (id) ON DELETE RESTRICT ON UPDATE RESTRICT
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
