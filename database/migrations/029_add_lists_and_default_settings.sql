-- Starting rows: the short lists, the refund rules and the settings row.

START TRANSACTION;

-- From: docs/tenancy.md, "Valid ID". The list itself is a proposal: the documents name only the school ID.
INSERT INTO id_types (name) VALUES
  ('Philippine National ID'), ('Passport'), ('Driver''s license'), ('UMID'), ('PRC ID'), ('Postal ID'),
  ('Voter''s ID'), ('Senior citizen ID'), ('PWD ID'), ('School ID'), ('Other government ID');

-- From: docs/tenancy.md, "Moving out"
INSERT INTO move_out_reasons (code, name, needs_approval, is_admin_only, is_warned_on_return) VALUES
  ('contract_ended', 'Contract ended', 0, 0, 0),
  ('notice_given', 'Tenant gave 30 days'' notice', 0, 0, 0),
  ('leaves_early', 'Tenant leaves early or with short notice', 1, 0, 0),
  ('dangerous', 'Room is dangerous', 0, 0, 0),
  ('ended_by_owner', 'Ended by owner', 1, 1, 0),
  ('evicted', 'Evicted', 1, 1, 1),
  ('abandoned', 'Abandoned', 1, 1, 0),
  ('deceased', 'Deceased', 0, 1, 0);

-- From: docs/money.md, "Recording an expense". A code marks the categories that the code of DAMS depends on.
INSERT INTO expense_categories (name, code) VALUES
  ('Utilities', 'utilities'), ('Repairs', 'repairs'), ('Supplies', NULL), ('Salaries', 'salaries'), ('Taxes and fees', NULL), ('Other', NULL);

-- From: docs/properties-and-rooms.md, "Room types". The default capacities are a proposal. Admins can change them.
INSERT INTO room_types (name, rental_mode, default_capacity) VALUES
  ('Single', 'room', 1), ('Shared', 'room', 2), ('Studio', 'room', 2), ('Family unit', 'room', 4), ('Bed space', 'bed', 6);

-- From: docs/properties-and-rooms.md, "Cancellations and no-shows"
INSERT INTO refund_rules (daily_free_cancel_days, daily_kept_nights, monthly_free_cancel_days, monthly_late_refund_percent) VALUES (1, 1, 7, 50);

-- The default values are in 009_create_settings.sql. The empty ones are filled in by the admins.
INSERT INTO settings (id) VALUES (1);

COMMIT;
