-- Details: docs/database-money.md

-- A handover that was typed wrongly or never happened. It can be cancelled until the receiver confirms it.
ALTER TABLE cash_moves
  ADD COLUMN cancelled_at DATETIME NULL AFTER confirmed_at,
  ADD CONSTRAINT chk_cash_moves_one_end CHECK (confirmed_at IS NULL OR cancelled_at IS NULL);

GRANT UPDATE (cancelled_at) ON cash_moves TO 'dams_app';
