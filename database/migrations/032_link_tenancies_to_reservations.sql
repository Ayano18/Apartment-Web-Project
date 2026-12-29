-- Details: docs/database-tenancy.md

-- The reservation that a contract is made for. A tenant can wait for several rooms, each with its own contract and deposit.
ALTER TABLE tenancies
  ADD COLUMN reservation_id BIGINT UNSIGNED NULL AFTER tenant_id,
  ADD CONSTRAINT fk_tenancies_reservations FOREIGN KEY (reservation_id) REFERENCES reservations (id) ON DELETE RESTRICT ON UPDATE RESTRICT;

-- Contracts that wait for a move-in now. Until this file, a tenant could have only one.
UPDATE tenancies n
SET n.reservation_id = (
  SELECT z.id FROM reservations z
  WHERE z.tenant_id = n.tenant_id AND z.stay_type = 'monthly' AND z.cancelled_at IS NULL AND NOT EXISTS (SELECT 1 FROM stays s WHERE s.reservation_id = z.id AND s.voided_at IS NULL)
  ORDER BY z.starts_on = n.billing_starts_on DESC, z.id LIMIT 1)
WHERE n.cancelled_at IS NULL AND n.closed_at IS NULL AND NOT EXISTS (SELECT 1 FROM stays s WHERE s.tenancy_id = n.id AND s.voided_at IS NULL);
