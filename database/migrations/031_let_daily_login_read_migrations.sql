-- The daily login makes the nightly backup. Without this right, the backup leaves out this table without a warning, and it cannot be restored.
GRANT SELECT ON migrations TO 'dams_app';
