-- What the two DAMS logins may do. Details: docs/database.md, "Database logins"
-- A later migration that adds a table must also give dams_app its rights to that table.
-- Run this file with a database selected: a table name without a database means the selected one.

CREATE ROLE IF NOT EXISTS 'dams_app', 'dams_removal';

-- Daily login: it never deletes, and it changes only the listed columns of final records.
GRANT SELECT, INSERT, UPDATE, DELETE ON sessions TO 'dams_app';
GRANT SELECT ON id_types TO 'dams_app';
GRANT SELECT, INSERT, UPDATE (storage_path, erased_at) ON files TO 'dams_app';
GRANT SELECT, INSERT, UPDATE ON people TO 'dams_app';
GRANT SELECT, INSERT, UPDATE ON users TO 'dams_app';
GRANT SELECT, INSERT, UPDATE (wrong_tries, used_at, cancelled_at, new_email) ON user_tokens TO 'dams_app';
GRANT SELECT, INSERT ON user_devices TO 'dams_app';
GRANT SELECT, INSERT ON consents TO 'dams_app';

GRANT SELECT, INSERT, UPDATE ON roles TO 'dams_app';
GRANT SELECT ON permissions TO 'dams_app';
GRANT SELECT, INSERT, UPDATE (is_allowed) ON role_permissions TO 'dams_app';
GRANT SELECT, INSERT, UPDATE (ended_at) ON user_roles TO 'dams_app';

GRANT SELECT ON approval_areas TO 'dams_app';
GRANT SELECT, INSERT, UPDATE (ended_at) ON admin_areas TO 'dams_app';
GRANT SELECT, INSERT, UPDATE (starts_on, ends_on) ON approval_covers TO 'dams_app';
GRANT SELECT ON approval_types TO 'dams_app';
GRANT SELECT, INSERT, UPDATE (outcome, closed_at) ON approval_requests TO 'dams_app';
GRANT SELECT, INSERT ON approval_decisions TO 'dams_app';
GRANT SELECT, INSERT, UPDATE (deadline_at, new_email) ON admin_changes TO 'dams_app';

GRANT SELECT, INSERT, UPDATE ON properties TO 'dams_app';
GRANT SELECT, INSERT, UPDATE ON buildings TO 'dams_app';
GRANT SELECT, INSERT, UPDATE ON floors TO 'dams_app';
GRANT SELECT, INSERT, UPDATE (name, default_capacity, deactivated_at) ON room_types TO 'dams_app';
GRANT SELECT, INSERT, UPDATE ON rooms TO 'dams_app';
GRANT SELECT, INSERT, UPDATE ON beds TO 'dams_app';

GRANT SELECT, INSERT, UPDATE (ended_at) ON user_buildings TO 'dams_app';

GRANT SELECT ON notification_types TO 'dams_app';
GRANT SELECT, INSERT, UPDATE (opened_at, email_status, email_sent_at) ON notifications TO 'dams_app';
GRANT SELECT, INSERT, UPDATE (signed_file_id, witness_name) ON in_person_notices TO 'dams_app';
GRANT SELECT, INSERT, UPDATE ON announcements TO 'dams_app';

GRANT SELECT ON activity_types TO 'dams_app';
GRANT SELECT, INSERT ON activity_log TO 'dams_app';
GRANT SELECT, INSERT ON page_views TO 'dams_app';
GRANT SELECT, INSERT ON admin_reviews TO 'dams_app';

GRANT SELECT, UPDATE ON settings TO 'dams_app';

GRANT SELECT, INSERT ON room_changes TO 'dams_app';
GRANT SELECT, INSERT ON rates TO 'dams_app';
GRANT SELECT, INSERT, UPDATE (expected_end_on, ended_on, end_approval_request_id) ON unavailable_periods TO 'dams_app';
GRANT SELECT, INSERT ON nonpaying_headcounts TO 'dams_app';
GRANT SELECT, INSERT ON archive_request_items TO 'dams_app';

GRANT SELECT, INSERT, UPDATE ON tenants TO 'dams_app';
GRANT SELECT, INSERT, UPDATE ON guardians TO 'dams_app';
GRANT SELECT, INSERT, UPDATE (used_at) ON admin_exceptions TO 'dams_app';

GRANT SELECT, INSERT ON refund_rules TO 'dams_app';
GRANT SELECT, INSERT, UPDATE ON reservations TO 'dams_app';

GRANT SELECT, INSERT, UPDATE ON tenancies TO 'dams_app';
GRANT SELECT, INSERT, UPDATE (signed_on, signed_file_id, is_signed_by_guardian, cancelled_at) ON contracts TO 'dams_app';
GRANT SELECT, INSERT, UPDATE ON stays TO 'dams_app';
GRANT SELECT, INSERT, UPDATE (cancelled_at) ON stay_rates TO 'dams_app';
GRANT SELECT, INSERT, UPDATE ON occupants TO 'dams_app';
GRANT SELECT, INSERT, UPDATE (new_tenancy_id) ON main_tenant_changes TO 'dams_app';
GRANT SELECT, INSERT, UPDATE (new_stay_id) ON stay_voids TO 'dams_app';

GRANT SELECT, INSERT, UPDATE ON repeating_tasks TO 'dams_app';
GRANT SELECT, INSERT, UPDATE ON tasks TO 'dams_app';
GRANT SELECT, INSERT ON task_updates TO 'dams_app';
GRANT SELECT, INSERT, UPDATE ON task_visits TO 'dams_app';
GRANT SELECT, INSERT ON task_photos TO 'dams_app';
GRANT SELECT, INSERT, UPDATE (ended_at, ended_by_user_id, unavailable_period_id, safe_reason) ON unsafe_reports TO 'dams_app';

GRANT SELECT, INSERT, UPDATE (expected_return_on, returned_on) ON temporary_moves TO 'dams_app';
GRANT SELECT, INSERT, UPDATE ON checklist_items TO 'dams_app';
GRANT SELECT, INSERT, UPDATE (signed_file_id) ON checklists TO 'dams_app';
GRANT SELECT, INSERT ON checklist_results TO 'dams_app';

GRANT SELECT, INSERT, UPDATE (closed_at, result, answer) ON tenant_requests TO 'dams_app';
GRANT SELECT ON move_out_reasons TO 'dams_app';
GRANT SELECT, INSERT, UPDATE ON move_outs TO 'dams_app';
GRANT SELECT, INSERT ON move_out_files TO 'dams_app';
GRANT SELECT, INSERT ON contact_attempts TO 'dams_app';
GRANT SELECT, INSERT, UPDATE (removed_at) ON uncollectible_marks TO 'dams_app';

GRANT SELECT, INSERT, UPDATE (is_on) ON payment_accounts TO 'dams_app';
GRANT SELECT, INSERT ON account_checks TO 'dams_app';
GRANT SELECT, INSERT, UPDATE (account_check_id, voided_at) ON incoming_transfers TO 'dams_app';
GRANT SELECT, INSERT, UPDATE (reference_number, returned_at) ON transfer_returns TO 'dams_app';

GRANT SELECT, INSERT ON utility_charge_rules TO 'dams_app';
GRANT SELECT, INSERT, UPDATE (issued_at) ON utility_periods TO 'dams_app';
GRANT SELECT, INSERT, UPDATE (meter_number, removed_on) ON meters TO 'dams_app';
GRANT SELECT, INSERT, UPDATE ON meter_readings TO 'dams_app';

GRANT SELECT, INSERT, UPDATE ON expense_categories TO 'dams_app';
GRANT SELECT, INSERT, UPDATE ON recurring_expenses TO 'dams_app';
GRANT SELECT, INSERT, UPDATE ON petty_cash_funds TO 'dams_app';
GRANT SELECT, INSERT ON petty_cash_amounts TO 'dams_app';
GRANT SELECT, INSERT, UPDATE ON expenses TO 'dams_app';
GRANT SELECT, INSERT ON expense_adjustments TO 'dams_app';
GRANT SELECT, INSERT, UPDATE (signed_file_id) ON expense_repayments TO 'dams_app';

GRANT SELECT, INSERT, UPDATE (last_number) ON number_counters TO 'dams_app';
GRANT SELECT, INSERT ON price_list_items TO 'dams_app';
GRANT SELECT, INSERT, UPDATE (voided_at) ON bills TO 'dams_app';
GRANT SELECT, INSERT ON damage_charges TO 'dams_app';
GRANT SELECT, INSERT ON bill_lines TO 'dams_app';
GRANT SELECT, INSERT ON bill_reversals TO 'dams_app';

GRANT SELECT, INSERT, UPDATE (withdrawn_at, readings_confirmed_by_user_id, readings_confirmed_reason) ON company_bills TO 'dams_app';
GRANT SELECT, INSERT ON utility_shares TO 'dams_app';

GRANT SELECT, INSERT, UPDATE (rejected_at, rejected_by_user_id, reject_reason) ON payment_proofs TO 'dams_app';
GRANT SELECT, INSERT, UPDATE (voided_at, invoice_number) ON payments TO 'dams_app';
GRANT SELECT, INSERT ON payment_reversals TO 'dams_app';
GRANT SELECT, INSERT, UPDATE (decision, answer, decided_by_user_id, closed_at) ON review_requests TO 'dams_app';

GRANT SELECT, INSERT, UPDATE ON deposits TO 'dams_app';
GRANT SELECT, INSERT ON deposit_interest TO 'dams_app';
GRANT SELECT, INSERT ON deposit_interest_shares TO 'dams_app';
GRANT SELECT, INSERT ON credits TO 'dams_app';
GRANT SELECT, INSERT, UPDATE (signed_file_id) ON refunds TO 'dams_app';
GRANT SELECT, INSERT ON allocations TO 'dams_app';

GRANT SELECT, INSERT, UPDATE (difference_reason) ON cash_counts TO 'dams_app';
GRANT SELECT, INSERT, UPDATE (confirmed_at) ON cash_moves TO 'dams_app';
GRANT SELECT, INSERT ON owner_transactions TO 'dams_app';

-- Removal login: empties personal details every night.
GRANT SELECT ON * TO 'dams_removal';
GRANT INSERT, UPDATE (before_values, after_values) ON activity_log TO 'dams_removal';
GRANT DELETE ON page_views TO 'dams_removal';
GRANT UPDATE ON people TO 'dams_removal';
GRANT UPDATE (email) ON users TO 'dams_removal';
GRANT UPDATE (new_email) ON user_tokens TO 'dams_removal';
GRANT UPDATE (storage_path, erased_at) ON files TO 'dams_removal';
GRANT UPDATE (witness_name) ON in_person_notices TO 'dams_removal';
GRANT UPDATE (home_address, emergency_contact_name, emergency_contact_number) ON tenants TO 'dams_removal';
GRANT UPDATE (relationship, email) ON guardians TO 'dams_removal';
GRANT UPDATE (relationship) ON occupants TO 'dams_removal';
GRANT UPDATE (told_by_name, visit_times) ON tasks TO 'dams_removal';
