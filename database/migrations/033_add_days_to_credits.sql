-- Details: docs/database-money.md

-- The days that a credit for an unusable room is for, so no day is given back twice.
ALTER TABLE credits
  ADD COLUMN period_starts_on DATE NULL AFTER explanation,
  ADD COLUMN period_ends_on DATE NULL AFTER period_starts_on,
  ADD CONSTRAINT chk_credits_period CHECK ((period_starts_on IS NULL) = (period_ends_on IS NULL) AND period_ends_on >= period_starts_on);
