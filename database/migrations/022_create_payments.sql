-- Details: docs/database-money.md

-- One proof of a GCash or bank payment. It is Confirmed when a payment points to it, Rejected when it has a rejection, and Waiting otherwise.
CREATE TABLE payment_proofs (
  id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  tenant_id BIGINT UNSIGNED NOT NULL,
  uploaded_by_user_id BIGINT UNSIGNED NOT NULL,
  payment_account_id BIGINT UNSIGNED NOT NULL,
  bill_id BIGINT UNSIGNED NULL,
  reservation_id BIGINT UNSIGNED NULL,
  amount DECIMAL(12,2) NOT NULL,
  reference_number VARCHAR(40) NOT NULL,
  sent_on DATE NOT NULL,
  sender_name VARCHAR(150) NOT NULL,
  screenshot_file_id BIGINT UNSIGNED NOT NULL,
  rejected_at DATETIME NULL,
  rejected_by_user_id BIGINT UNSIGNED NULL,
  reject_reason VARCHAR(1000) NULL,
  created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  CONSTRAINT pk_payment_proofs PRIMARY KEY (id),
  CONSTRAINT uq_payment_proofs_screenshot_file_id UNIQUE (screenshot_file_id),
  CONSTRAINT uq_payment_proofs_proof_tenant UNIQUE (id, tenant_id),
  CONSTRAINT chk_payment_proofs_amount CHECK (amount > 0),
  CONSTRAINT chk_payment_proofs_one_target CHECK (bill_id IS NULL OR reservation_id IS NULL),
  CONSTRAINT chk_payment_proofs_rejected CHECK ((rejected_at IS NULL) = (reject_reason IS NULL) AND (rejected_at IS NULL) = (rejected_by_user_id IS NULL)),
  CONSTRAINT fk_payment_proofs_tenants FOREIGN KEY (tenant_id) REFERENCES tenants (id) ON DELETE RESTRICT ON UPDATE RESTRICT,
  CONSTRAINT fk_payment_proofs_users_uploaded_by_user FOREIGN KEY (uploaded_by_user_id) REFERENCES users (id) ON DELETE RESTRICT ON UPDATE RESTRICT,
  CONSTRAINT fk_payment_proofs_payment_accounts FOREIGN KEY (payment_account_id) REFERENCES payment_accounts (id) ON DELETE RESTRICT ON UPDATE RESTRICT,
  CONSTRAINT fk_payment_proofs_bills FOREIGN KEY (bill_id) REFERENCES bills (id) ON DELETE RESTRICT ON UPDATE RESTRICT,
  CONSTRAINT fk_payment_proofs_reservations FOREIGN KEY (reservation_id) REFERENCES reservations (id) ON DELETE RESTRICT ON UPDATE RESTRICT,
  CONSTRAINT fk_payment_proofs_files FOREIGN KEY (screenshot_file_id) REFERENCES files (id) ON DELETE RESTRICT ON UPDATE RESTRICT,
  CONSTRAINT fk_payment_proofs_users_rejected_by_user FOREIGN KEY (rejected_by_user_id) REFERENCES users (id) ON DELETE RESTRICT ON UPDATE RESTRICT
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

-- One payment received, with its receipt.
CREATE TABLE payments (
  id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  receipt_number VARCHAR(20) NOT NULL,
  tenant_id BIGINT UNSIGNED NOT NULL,
  amount DECIMAL(12,2) NOT NULL,
  incoming_transfer_id BIGINT UNSIGNED NULL,
  payment_proof_id BIGINT UNSIGNED NULL,
  received_by_user_id BIGINT UNSIGNED NOT NULL,
  cash_paid_on DATE NULL,
  payer_name VARCHAR(150) NULL,
  is_bill_chosen TINYINT(1) NOT NULL DEFAULT 0,
  paper_receipt_number VARCHAR(20) NULL,
  paper_receipt_file_id BIGINT UNSIGNED NULL,
  invoice_number VARCHAR(40) NULL,
  request_key CHAR(36) NOT NULL,
  voided_at DATETIME NULL,
  live_payment_proof_id BIGINT UNSIGNED GENERATED ALWAYS AS (IF(voided_at IS NULL, payment_proof_id, NULL)) VIRTUAL,
  live_paper_receipt_number VARCHAR(20) GENERATED ALWAYS AS (IF(voided_at IS NULL, paper_receipt_number, NULL)) VIRTUAL,
  created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  CONSTRAINT pk_payments PRIMARY KEY (id),
  CONSTRAINT uq_payments_receipt_number UNIQUE (receipt_number),
  CONSTRAINT uq_payments_paper_receipt_file_id UNIQUE (paper_receipt_file_id),
  CONSTRAINT uq_payments_request_key UNIQUE (request_key),
  CONSTRAINT fk_payments_payment_proofs FOREIGN KEY (payment_proof_id, tenant_id) REFERENCES payment_proofs (id, tenant_id) ON DELETE RESTRICT ON UPDATE RESTRICT,
  CONSTRAINT chk_payments_amount CHECK (amount > 0),
  CONSTRAINT chk_payments_cash_date CHECK ((incoming_transfer_id IS NULL) = (cash_paid_on IS NOT NULL)),
  CONSTRAINT chk_payments_proof CHECK (payment_proof_id IS NULL OR incoming_transfer_id IS NOT NULL),
  CONSTRAINT chk_payments_payer CHECK (payer_name IS NULL OR incoming_transfer_id IS NULL),
  CONSTRAINT chk_payments_paper_receipt CHECK (paper_receipt_file_id IS NULL OR paper_receipt_number IS NOT NULL),
  CONSTRAINT uq_payments_live_payment_proof_id UNIQUE (live_payment_proof_id),
  CONSTRAINT uq_payments_live_paper_receipt_number UNIQUE (live_paper_receipt_number),
  CONSTRAINT fk_payments_tenants FOREIGN KEY (tenant_id) REFERENCES tenants (id) ON DELETE RESTRICT ON UPDATE RESTRICT,
  CONSTRAINT fk_payments_incoming_transfers FOREIGN KEY (incoming_transfer_id) REFERENCES incoming_transfers (id) ON DELETE RESTRICT ON UPDATE RESTRICT,
  CONSTRAINT fk_payments_users FOREIGN KEY (received_by_user_id) REFERENCES users (id) ON DELETE RESTRICT ON UPDATE RESTRICT,
  CONSTRAINT fk_payments_files FOREIGN KEY (paper_receipt_file_id) REFERENCES files (id) ON DELETE RESTRICT ON UPDATE RESTRICT
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

-- One request to reverse a payment.
CREATE TABLE payment_reversals (
  id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  payment_id BIGINT UNSIGNED NOT NULL,
  approval_request_id BIGINT UNSIGNED NOT NULL,
  created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  CONSTRAINT pk_payment_reversals PRIMARY KEY (id),
  CONSTRAINT uq_payment_reversals_approval_request_id UNIQUE (approval_request_id),
  CONSTRAINT fk_payment_reversals_payments FOREIGN KEY (payment_id) REFERENCES payments (id) ON DELETE RESTRICT ON UPDATE RESTRICT,
  CONSTRAINT fk_payment_reversals_approval_requests FOREIGN KEY (approval_request_id) REFERENCES approval_requests (id) ON DELETE RESTRICT ON UPDATE RESTRICT
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

-- One request by a tenant to check a bill or a rejected proof.
CREATE TABLE review_requests (
  id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  bill_id BIGINT UNSIGNED NULL,
  payment_proof_id BIGINT UNSIGNED NULL,
  message VARCHAR(1000) NOT NULL,
  decision ENUM('kept','corrected') NULL,
  answer VARCHAR(1000) NULL,
  decided_by_user_id BIGINT UNSIGNED NULL,
  closed_at DATETIME NULL,
  created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  CONSTRAINT pk_review_requests PRIMARY KEY (id),
  CONSTRAINT chk_review_requests_bill_or_proof CHECK ((bill_id IS NULL) <> (payment_proof_id IS NULL)),
  CONSTRAINT chk_review_requests_closed CHECK ((closed_at IS NULL) = (decision IS NULL) AND (closed_at IS NULL) = (answer IS NULL) AND (closed_at IS NULL) = (decided_by_user_id IS NULL)),
  CONSTRAINT fk_review_requests_bills FOREIGN KEY (bill_id) REFERENCES bills (id) ON DELETE RESTRICT ON UPDATE RESTRICT,
  CONSTRAINT fk_review_requests_payment_proofs FOREIGN KEY (payment_proof_id) REFERENCES payment_proofs (id) ON DELETE RESTRICT ON UPDATE RESTRICT,
  CONSTRAINT fk_review_requests_users FOREIGN KEY (decided_by_user_id) REFERENCES users (id) ON DELETE RESTRICT ON UPDATE RESTRICT
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
