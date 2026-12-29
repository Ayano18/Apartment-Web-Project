-- Starting rows: what a role can allow, and the five starter roles.
-- From: docs/foundation.md, "Roles and buildings" and "Starter roles", and the role tables of the other module documents.
-- Not a permission, because every role has it: reporting a problem, and recording an emergency expense paid with the person's own money.

START TRANSACTION;

INSERT INTO permissions (code, name, section) VALUES
  ('properties_rooms.view', 'Properties & Rooms: View', 'module'),
  ('properties_rooms.create', 'Properties & Rooms: Create (make reservations)', 'module'),
  ('properties_rooms.edit', 'Properties & Rooms: Edit (change and cancel reservations)', 'module'),
  ('tenants.view', 'Tenants: View', 'module'),
  ('tenants.create', 'Tenants: Create (register tenants)', 'module'),
  ('tenants.edit', 'Tenants: Edit (change details, send portal invitations)', 'module'),
  ('room_assignments.view', 'Room Assignments: View', 'module'),
  ('room_assignments.create', 'Room Assignments: Create (contracts and move-ins)', 'module'),
  ('room_assignments.edit', 'Room Assignments: Edit (renewals, transfers and move-outs)', 'module'),
  ('billing.view', 'Billing: View', 'module'),
  ('billing.create', 'Billing: Create (add damage charges and see them)', 'module'),
  ('billing.edit', 'Billing: Edit (request bill reversals and special refunds)', 'module'),
  ('utilities.view', 'Utilities: View', 'module'),
  ('utilities.create', 'Utilities: Create (read meters)', 'module'),
  ('utilities.edit', 'Utilities: Edit (enter company bills, issue utility bills)', 'module'),
  ('payments.view', 'Payments: View', 'module'),
  ('payments.create', 'Payments: Create (upload payment proofs and see them)', 'module'),
  ('payments.edit', 'Payments: Edit (receive and return cash, request payment reversals)', 'module'),
  ('expenses.view', 'Expenses: View (all except salaries and owner withdrawals)', 'module'),
  ('expenses.create', 'Expenses: Create (request expenses and see own)', 'module'),
  ('expenses.edit', 'Expenses: Edit (hold petty cash)', 'module'),
  ('maintenance.view', 'Maintenance: View (all tasks, without costs)', 'module'),
  ('maintenance.edit', 'Maintenance: Edit (manage tasks and see costs)', 'module'),
  ('tenants.view_ids', 'View tenant ID documents', 'sensitive'),
  ('tenants.view_contacts', 'View contact and emergency details', 'sensitive'),
  ('tenants.view_balances', 'View balances and payment history', 'sensitive'),
  ('reports.export', 'Export or print data', 'sensitive'),
  ('activity_log.view', 'View the activity log', 'sensitive'),
  ('payments.confirm_online', 'Confirm GCash and bank payments', 'sensitive'),
  ('reports.income_expenses', 'Report: Income and Expenses', 'report'),
  ('reports.collections', 'Report: Collections', 'report'),
  ('reports.unpaid_balances', 'Report: Unpaid Balances', 'report'),
  ('reports.money_held', 'Report: Money Held', 'report'),
  ('reports.occupancy', 'Report: Occupancy', 'report'),
  ('reports.maintenance', 'Report: Maintenance', 'report'),
  ('maintenance.repair_work', 'Does repair work', 'work'),
  ('maintenance.cleaning_work', 'Does cleaning work', 'work'),
  ('announcements.post', 'Post announcements', 'announcements');

INSERT INTO roles (name) VALUES ('Front Desk'), ('Cashier'), ('Management'), ('Maintenance'), ('Cleaning');

-- A role without a row for a permission does not have it.
INSERT INTO role_permissions (role_id, permission_id, is_allowed, is_starter_default)
SELECT r.id, p.id, 1, 1 FROM roles r JOIN permissions p ON p.code IN (
  'properties_rooms.view', 'properties_rooms.create', 'properties_rooms.edit',
  'tenants.view', 'tenants.create', 'tenants.edit', 'tenants.view_ids', 'tenants.view_contacts',
  'room_assignments.view', 'room_assignments.create', 'room_assignments.edit',
  'billing.create', 'utilities.create', 'payments.create', 'maintenance.view',
  'reports.occupancy')
WHERE r.name = 'Front Desk';

INSERT INTO role_permissions (role_id, permission_id, is_allowed, is_starter_default)
SELECT r.id, p.id, 1, 1 FROM roles r JOIN permissions p ON p.code IN (
  'properties_rooms.view', 'tenants.view', 'tenants.view_balances', 'room_assignments.view',
  'billing.view', 'utilities.view',
  'payments.view', 'payments.create', 'payments.edit',
  'reports.collections', 'reports.unpaid_balances')
WHERE r.name = 'Cashier';

INSERT INTO role_permissions (role_id, permission_id, is_allowed, is_starter_default)
SELECT r.id, p.id, 1, 1 FROM roles r JOIN permissions p ON p.code IN (
  'properties_rooms.view', 'properties_rooms.create', 'properties_rooms.edit',
  'tenants.view', 'tenants.create', 'tenants.edit', 'tenants.view_ids', 'tenants.view_contacts', 'tenants.view_balances',
  'room_assignments.view', 'room_assignments.create', 'room_assignments.edit',
  'billing.view', 'billing.create', 'billing.edit',
  'utilities.view', 'utilities.create', 'utilities.edit',
  'payments.view', 'payments.create',
  'expenses.view', 'expenses.create', 'expenses.edit',
  'maintenance.view', 'maintenance.edit',
  'reports.collections', 'reports.unpaid_balances', 'reports.occupancy', 'reports.maintenance',
  'announcements.post')
WHERE r.name = 'Management';

INSERT INTO role_permissions (role_id, permission_id, is_allowed, is_starter_default)
SELECT r.id, p.id, 1, 1 FROM roles r JOIN permissions p ON p.code IN (
  'properties_rooms.view', 'utilities.create', 'expenses.create', 'maintenance.repair_work')
WHERE r.name = 'Maintenance';

INSERT INTO role_permissions (role_id, permission_id, is_allowed, is_starter_default)
SELECT r.id, p.id, 1, 1 FROM roles r JOIN permissions p ON p.code IN (
  'properties_rooms.view', 'maintenance.cleaning_work')
WHERE r.name = 'Cleaning';

COMMIT;
