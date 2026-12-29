-- Starting rows: the three approval areas and every kind of request.
-- From: docs/foundation.md, "Who approves" and "What needs approval".
-- Cancelling an approved change is a request of the same kind that points to the first one.

START TRANSACTION;

INSERT INTO approval_areas (code, name) VALUES ('financial', 'Financial'), ('property', 'Property'), ('tenancy', 'Tenancy');

SET @financial = (SELECT id FROM approval_areas WHERE code = 'financial');
SET @property = (SELECT id FROM approval_areas WHERE code = 'property');
SET @tenancy = (SELECT id FROM approval_areas WHERE code = 'tenancy');

INSERT INTO approval_types (code, name, approval_area_id, decision_rule, needs_second_admin) VALUES
  ('expense', 'Expense', @financial, 'area_admin', 0),
  ('expense_extra', 'Amount spent above what was approved', @financial, 'area_admin', 0),
  ('company_bill', 'Bill of the electric or water company', @financial, 'area_admin', 0),
  ('bill_reversal', 'Reverse a bill', @financial, 'area_admin', 0),
  ('payment_reversal', 'Reverse a payment', @financial, 'area_admin', 0),
  ('expense_reversal', 'Reverse an approved expense', @financial, 'area_admin', 0),
  ('special_credit', 'Special refund or credit', @financial, 'area_admin', 0),
  ('transfer_return', 'Return unidentified money to its sender', @financial, 'area_admin', 0),
  ('damage_charge', 'Damage charge that is not on the price list', @financial, 'area_admin', 0),
  ('uncollectible', 'Mark a balance uncollectible', @financial, 'area_admin', 0),
  ('owner_withdrawal', 'Owner withdrawal', @financial, 'area_admin', 1),
  ('payment_account', 'Add a payment account, or change its name or number', @financial, 'area_admin', 1),
  ('refund_rules', 'Change the refund rules', @financial, 'area_admin', 0),
  ('price_list', 'Change the price list', @financial, 'area_admin', 0),
  ('utility_charging', 'Change how utilities are charged', @financial, 'area_admin', 0),
  ('petty_cash', 'Open a petty cash fund, or change its amount', @financial, 'area_admin', 0),
  ('place_add', 'Add a property, building, floor, room or bed', @property, 'area_admin', 0),
  ('place_archive', 'Archive a property, building, floor, room or bed', @property, 'area_admin', 0),
  ('place_restore', 'Restore a property, building, floor, room or bed', @property, 'area_admin', 0),
  ('rate_change', 'Change a rate', @property, 'area_admin', 0),
  ('room_change', 'Change a room''s capacity, type, male, female or mixed setting, or Rent Control answer', @property, 'area_admin', 0),
  ('not_for_rent', 'Mark a room Not available for rent', @property, 'area_admin', 0),
  ('available_again', 'Make a room available for rent again', @property, 'area_admin', 0),
  ('early_move_out', 'Leave early or with short notice', @tenancy, 'area_admin', 0),
  ('ended_by_owner', 'Stay ended by the owner', @tenancy, 'area_admin', 0),
  ('evicted', 'Eviction', @tenancy, 'area_admin', 0),
  ('abandoned', 'Abandoned room or bed', @tenancy, 'area_admin', 0),
  ('main_tenant_change', 'Change the main tenant before the contract ends', @tenancy, 'area_admin', 0),
  ('stay_void', 'Void a stay that was recorded by mistake', @tenancy, 'area_admin', 0),
  ('add_admin', 'Add an admin', NULL, 'all_other_admins', 0),
  ('remove_admin', 'Remove an admin', NULL, 'objection_deadline', 0),
  ('take_area', 'Take an approval area', NULL, 'objection_deadline', 0),
  ('admin_email', 'Change the email address of an admin who lost access', NULL, 'fixed_wait', 0);

COMMIT;
