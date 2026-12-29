# Foundation Tables in Detail

The 27 Foundation tables. The rules come from [foundation.md](foundation.md), and the table list and design rules are in [database.md](database.md). They hold people and accounts, roles, approvals, notices, the activity log and the settings.

**Tested on December 29, 2026** on a temporary MySQL 9.7.4 server: 228 checks passed. All 131 constraints (foreign keys, unique rules and value checks) rejected at least one wrong row.

## Choices to know about

1. **An account has three switches:** admin, staff and tenant. MySQL itself refuses an admin who is also staff or a tenant.
2. **Removed access is kept with an end date.** This applies to roles, buildings and approval areas, so DAMS can always tell what someone could do on a past day.
3. **A sent request cannot be edited.** The daily login may only add how it ended.
4. **Emailed links and codes are saved only in a protected form.** Someone who copies the database cannot use them.
5. **Settings are one row with one column each.** MySQL can then check every value, and an empty column is what the Finish setup list shows.
6. **Two periods are fixed in the code, not in Settings,** because the settings list does not include them: 1 year for the phone number and photo of former staff, and 10 years for former tenants who still owe money.
7. **A signed notice counts from the day its photo is uploaded.** This follows the rule that it counts as not given until then.

**Known limit:** personal details are blanked from their own columns and from "before and after" in the log. They are not searched for inside sentences. So the messages and summaries that DAMS writes must never contain a phone number, an address, a birth date, or the name of an occupant or guardian, and the reason box should tell people not to type them.

**The removal login** runs only the nightly removal. It can read every table and add log entries. It can change `people`, and only these other columns: `users.email`, `user_tokens.new_email`, `files.storage_path` and `erased_at`, `in_person_notices.witness_name`, and `activity_log.before_values` and `after_values`. `page_views` is the only table it can delete from. The columns of the other groups are in [database.md](database.md#removing-personal-data).

## Relationships

`properties` and `buildings` are in [database-properties-and-rooms.md](database-properties-and-rooms.md). A line with a circle means "may have none".

```mermaid
erDiagram
  files |o--o{ people : "photo, ID photo"
  id_types |o--o{ people : "kind of ID"
  people ||--o| users : "may have an account"
  people ||--o{ consents : "agreed to"
  users ||--o{ user_tokens : "is sent"
  users ||--o{ user_devices : "is remembered on"
  users ||--o{ user_roles : "holds"
  roles ||--o{ user_roles : "is held as"
  roles ||--o{ role_permissions : "allows"
  permissions ||--o{ role_permissions : "is allowed by"
  users ||--o{ user_buildings : "works in"
  buildings ||--o{ user_buildings : "has staff"
```

```mermaid
erDiagram
  users ||--o{ admin_areas : "covers"
  approval_areas ||--o{ admin_areas : "is covered by"
  approval_areas ||--o{ approval_covers : "is covered for a time"
  users ||--o{ approval_covers : "is away, or covers"
  approval_areas |o--o{ approval_types : "decides"
  approval_types ||--o{ approval_requests : "is the kind of"
  users ||--o{ approval_requests : "asks"
  approval_requests |o--o{ approval_requests : "replaces or cancels"
  approval_requests ||--o{ approval_decisions : "gets"
  users ||--o{ approval_decisions : "makes"
  approval_covers |o--o{ approval_decisions : "was used for"
  approval_requests ||--o| admin_changes : "has details in"
  users ||--o{ admin_changes : "is changed, or takes over"
  approval_areas |o--o{ admin_changes : "is taken"
```

```mermaid
erDiagram
  notification_types ||--o{ notifications : "is the kind of"
  people ||--o{ notifications : "receives"
  notifications ||--o| in_person_notices : "was told as"
  users ||--o{ in_person_notices : "told"
  files |o--o{ in_person_notices : "signed copy"
  properties |o--o{ announcements : "sees"
  buildings |o--o{ announcements : "sees"
  activity_types ||--o{ activity_log : "is the kind of"
  users |o--o{ activity_log : "did"
  people |o--o{ activity_log : "is described in"
  buildings |o--o{ activity_log : "is about"
  users ||--o{ page_views : "opened"
  buildings |o--o{ page_views : "is about"
```

## Data dictionary

How to read the tables:

- **May be empty** says why a column can be empty. "No" means that it is always filled in.
- **Blanked** means that DAMS empties it when the time to keep it is over.
- **Snapshot** marks a value that is copied on purpose, because it must stay as it was.
- **Daily login** is the database login that DAMS uses every day. It cannot delete rows in any of these tables.
- Every foreign key uses `ON DELETE RESTRICT ON UPDATE RESTRICT`. It is named `fk_`, the table, then the table it points to.
- `ENUM` is used only for short lists that are part of the code and have no details of their own.

### People and accounts

#### `people`

One person whose details DAMS keeps, whatever they are: tenant, staff, admin, occupant, guardian or heir.

- **From:** tenancy.md: Information collected
- **Lifecycle:** Kept. Personal details are blanked when their time is over
- **Daily login may:** Read, add, change

| Column | Type | May be empty | Default | Key | Meaning |
|---|---|---|---|---|---|
| `id` | BIGINT UNSIGNED | No | automatic | Primary | Key |
| `full_name` | VARCHAR(150) | Blanked for occupants and guardians. A tenant or account holder keeps it |  |  | Full name |
| `sex` | ENUM: male, female | Asked before reserving. Not asked for staff |  |  | For male-only and female-only rooms |
| `birth_date` | DATE | Asked before move-in. Blanked |  |  | Date of birth |
| `mobile_number` | VARCHAR(20) | Blanked |  |  | Mobile number |
| `photo_file_id` | BIGINT UNSIGNED | Optional |  | → `files` | Profile photo (Accounts) |
| `id_type_id` | BIGINT UNSIGNED | Asked before move-in. Blanked |  | → `id_types` | Kind of ID shown (tenancy.md: Valid ID) |
| `id_last4` | VARCHAR(4) | Same as the ID type |  |  | Last 4 characters of the ID number (tenancy.md: Valid ID) |
| `id_photo_file_id` | BIGINT UNSIGNED | Only tenants have one |  | → `files` | Photo of the ID, tenants only (tenancy.md: Valid ID) |
| `created_at` | DATETIME | No | now |  | When registered |
| `updated_at` | DATETIME | No | now |  | Last change |

- `chk_people_id_complete`: `(id_type_id IS NULL) = (id_last4 IS NULL)`
- `idx_people_full_name`: search index `(full_name)`
- `idx_people_mobile_number`: search index `(mobile_number)`

#### `id_types`

One kind of valid ID.

- **From:** tenancy.md: Valid ID
- **Lifecycle:** Fixed list, added by a migration
- **Daily login may:** Read

| Column | Type | May be empty | Default | Key | Meaning |
|---|---|---|---|---|---|
| `id` | BIGINT UNSIGNED | No | automatic | Primary | Key |
| `name` | VARCHAR(60) | No |  | Unique | Such as Passport or School ID |
| `created_at` | DATETIME | No | now |  | When added |

#### `files`

One uploaded file. Other tables point to it, so its details are kept in one place. The table that points to it decides who may open it.

- **From:** foundation.md: Keeping and removing personal data
- **Lifecycle:** Kept. The file itself can be erased, and the row then shows when
- **Daily login may:** Read, add, change `storage_path` and `erased_at`

| Column | Type | May be empty | Default | Key | Meaning |
|---|---|---|---|---|---|
| `id` | BIGINT UNSIGNED | No | automatic | Primary | Key |
| `storage_path` | VARCHAR(255) | Emptied when the file is erased |  | Unique | Place in the private folder (tech-stack.md: Security, rule 4) |
| `mime_type` | VARCHAR(100) | No |  |  | Kind of file, needed to show it (tech-stack.md: Security, rule 4) |
| `erased_at` | DATETIME | Not erased |  |  | When DAMS erased the file |
| `created_at` | DATETIME | No | now |  | When uploaded |

- `chk_files_erased`: `(erased_at IS NULL) = (storage_path IS NOT NULL)`

#### `users`

One login account. A person has at most one.

- **From:** foundation.md: Accounts
- **Lifecycle:** Deactivated, never deleted
- **Daily login may:** Read, add, change

| Column | Type | May be empty | Default | Key | Meaning |
|---|---|---|---|---|---|
| `id` | BIGINT UNSIGNED | No | automatic | Primary | Key |
| `person_id` | BIGINT UNSIGNED | No |  | Unique, → `people` | Whose account it is |
| `email` | VARCHAR(254) | Blanked for former tenants |  | Unique | Email address used to log in |
| `password_hash` | VARCHAR(255) | No password until the invitation is accepted |  |  | Protected form of the password (Passwords) |
| `is_admin` | TINYINT(1) | No | 0 |  | Admin side is on (Admins) |
| `is_staff` | TINYINT(1) | No | 0 |  | Staff side is on |
| `is_tenant` | TINYINT(1) | No | 0 |  | Tenant side (portal) is on |
| `work_ended_at` | DATETIME | Still working, or never worked here |  |  | When the admin or staff side was last switched off (Keeping and removing personal data) |
| `failed_login_count` | TINYINT UNSIGNED | No | 0 |  | Wrong passwords or codes in a row (Logging in) |
| `login_blocked_until` | DATETIME | Not waiting |  |  | End of the 15-minute wait (Logging in) |
| `logged_out_all_at` | DATETIME | Never used |  |  | Logins from before this moment no longer work (Logging in) |
| `wants_normal_emails` | TINYINT(1) | No | 1 |  | Emails for Normal notices (How they are sent) |
| `wants_daily_emails` | TINYINT(1) | No | 1 |  | Emails for daily lists (How they are sent) |
| `created_at` | DATETIME | No | now |  | When created |
| `updated_at` | DATETIME | No | now |  | Last change |

- `chk_users_sides`: `is_admin IN (0,1) AND is_staff IN (0,1) AND is_tenant IN (0,1) AND (is_admin = 0 OR (is_staff = 0 AND is_tenant = 0))`
- `chk_users_work_ended`: `work_ended_at IS NULL OR (is_admin = 0 AND is_staff = 0)`

#### `user_tokens`

One emailed link or code.

- **From:** foundation.md: Invitations
- **Lifecycle:** Used, cancelled or expired, never deleted
- **Daily login may:** Read, add, change `wrong_tries`, `used_at`, `cancelled_at` and `new_email`

| Column | Type | May be empty | Default | Key | Meaning |
|---|---|---|---|---|---|
| `id` | BIGINT UNSIGNED | No | automatic | Primary | Key |
| `user_id` | BIGINT UNSIGNED | No |  | → `users` | Account it is for |
| `purpose` | ENUM: invitation, password_reset, login_code, email_change | No |  |  | What it is for (Invitations; Passwords; Logging in; Changing an email address) |
| `token_hash` | CHAR(64) | No |  | Unique | Protected form of the link or code. The real one is never saved |
| `new_email` | VARCHAR(254) | Only for an email change. Blanked once it is used or cancelled |  |  | New address waiting to be confirmed (Changing an email address) |
| `wrong_tries` | TINYINT UNSIGNED | No | 0 |  | Wrong codes typed (Logging in) |
| `expires_at` | DATETIME | No |  |  | End of 3 days, 30 minutes or 10 minutes |
| `used_at` | DATETIME | Not used yet |  |  | When used |
| `cancelled_at` | DATETIME | Not cancelled |  |  | When a newer one replaced it |
| `live_purpose` | VARCHAR(20) | Used or cancelled | by MySQL |  | Filled in by MySQL. Allows only one open link or code per purpose |
| `created_at` | DATETIME | No | now |  | When sent |

- `chk_user_tokens_new_email`: `new_email IS NULL OR purpose = 'email_change'`
- `chk_user_tokens_one_end`: `used_at IS NULL OR cancelled_at IS NULL`
- `chk_user_tokens_expiry`: `expires_at > created_at`
- `uq_user_tokens_live_user`: unique `(live_purpose, user_id)`

#### `user_devices`

One browser or phone remembered for 30 days, for people who need the 6-digit code.

- **From:** foundation.md: Logging in
- **Lifecycle:** Expires by itself
- **Daily login may:** Read, add

| Column | Type | May be empty | Default | Key | Meaning |
|---|---|---|---|---|---|
| `id` | BIGINT UNSIGNED | No | automatic | Primary | Key |
| `user_id` | BIGINT UNSIGNED | No |  | → `users` | Account that used the device |
| `token_hash` | CHAR(64) | No |  | Unique | Protected form of the mark saved in the browser |
| `expires_at` | DATETIME | No |  |  | End of the 30 days |
| `created_at` | DATETIME | No | now |  | When the code was accepted |

- `chk_user_devices_expiry`: `expires_at > created_at`

#### `consents`

One agreement by one person to one version of the privacy notice or the terms.

- **From:** Invitations; tenancy.md: Information collected
- **Lifecycle:** Never changed
- **Daily login may:** Read, add

| Column | Type | May be empty | Default | Key | Meaning |
|---|---|---|---|---|---|
| `id` | BIGINT UNSIGNED | No | automatic | Primary | Key |
| `person_id` | BIGINT UNSIGNED | No |  | → `people` | Who the agreement is about |
| `given_by_person_id` | BIGINT UNSIGNED | The person agreed for themselves |  | → `people` | Parent or guardian who agreed for a child |
| `document` | ENUM: privacy_notice, terms | No |  |  | What was agreed to |
| `document_version` | VARCHAR(20) | No |  |  | Version they saw, such as 2027-01-15 |
| `agreed_on` | DATE | No |  |  | Date they agreed |
| `created_at` | DATETIME | No | now |  | When recorded |

- `chk_consents_given_by`: `given_by_person_id <> person_id`

### Roles

#### `roles`

One role. A role with starter defaults in `role_permissions` is a starter role.

- **From:** foundation.md: Roles and buildings
- **Lifecycle:** Renamed or deactivated, never deleted
- **Daily login may:** Read, add, change

| Column | Type | May be empty | Default | Key | Meaning |
|---|---|---|---|---|---|
| `id` | BIGINT UNSIGNED | No | automatic | Primary | Key |
| `name` | VARCHAR(50) | No |  | Unique | Such as Cashier |
| `deactivated_at` | DATETIME | Active |  |  | When switched off |
| `created_at` | DATETIME | No | now |  | When created |
| `updated_at` | DATETIME | No | now |  | Last change |

#### `permissions`

One thing a role can allow: View, Create or Edit in a module, a sensitive permission, a report, repair or cleaning work, or announcements.

- **From:** foundation.md: Roles and buildings
- **Lifecycle:** Fixed list, added by a migration
- **Daily login may:** Read

| Column | Type | May be empty | Default | Key | Meaning |
|---|---|---|---|---|---|
| `id` | BIGINT UNSIGNED | No | automatic | Primary | Key |
| `code` | VARCHAR(60) | No |  | Unique | Name used in the code, such as tenants.view |
| `name` | VARCHAR(100) | No |  | Unique | Text shown on the role screen |
| `section` | ENUM: module, sensitive, report, work, announcements | No |  |  | Part of the role screen it belongs to |
| `created_at` | DATETIME | No | now |  | When added |

#### `role_permissions`

One permission of one role.

- **From:** foundation.md: Roles and buildings
- **Lifecycle:** Switched on or off, never deleted
- **Daily login may:** Read, add, change `is_allowed`

| Column | Type | May be empty | Default | Key | Meaning |
|---|---|---|---|---|---|
| `role_id` | BIGINT UNSIGNED | No |  | Primary, → `roles` | Role |
| `permission_id` | BIGINT UNSIGNED | No |  | Primary, → `permissions` | Permission |
| `is_allowed` | TINYINT(1) | No | 0 |  | The role has it now |
| `is_starter_default` | TINYINT(1) | No | 0 |  | The starter role came with it. Restore default copies this to `is_allowed` (Starter roles) |
| `created_at` | DATETIME | No | now |  | When first set |
| `updated_at` | DATETIME | No | now |  | Last change |

- `chk_role_permissions_flags`: `is_allowed IN (0,1) AND is_starter_default IN (0,1)`

#### `user_roles`

One role held by one staff member, from the day it was given until it ended.

- **From:** foundation.md: Roles and buildings
- **Lifecycle:** Ended, never deleted
- **Daily login may:** Read, add, change `ended_at`

| Column | Type | May be empty | Default | Key | Meaning |
|---|---|---|---|---|---|
| `id` | BIGINT UNSIGNED | No | automatic | Primary | Key |
| `user_id` | BIGINT UNSIGNED | No |  | → `users` | Staff member |
| `role_id` | BIGINT UNSIGNED | No |  | → `roles` | Role |
| `ended_at` | DATETIME | Still held |  |  | When taken away |
| `live_role_id` | BIGINT UNSIGNED | Ended | by MySQL |  | Filled in by MySQL. Stops the same role being given twice |
| `created_at` | DATETIME | No | now |  | When given |

- `uq_user_roles_live_role_user`: unique `(live_role_id, user_id)`

#### `user_buildings`

One building assigned to one staff member, from the day it was assigned until it ended.

- **From:** foundation.md: Roles and buildings
- **Lifecycle:** Ended, never deleted
- **Daily login may:** Read, add, change `ended_at`

| Column | Type | May be empty | Default | Key | Meaning |
|---|---|---|---|---|---|
| `id` | BIGINT UNSIGNED | No | automatic | Primary | Key |
| `user_id` | BIGINT UNSIGNED | No |  | → `users` | Staff member |
| `building_id` | BIGINT UNSIGNED | No |  | → `buildings` | Building |
| `ended_at` | DATETIME | Still assigned |  |  | When taken away |
| `live_building_id` | BIGINT UNSIGNED | Ended | by MySQL |  | Filled in by MySQL. Stops the same building being assigned twice |
| `created_at` | DATETIME | No | now |  | When assigned |

- `uq_user_buildings_live_building_user`: unique `(live_building_id, user_id)`

### Approvals

#### `approval_areas`

One approval area.

- **From:** foundation.md: Who approves
- **Lifecycle:** Fixed list, added by a migration
- **Daily login may:** Read

| Column | Type | May be empty | Default | Key | Meaning |
|---|---|---|---|---|---|
| `id` | BIGINT UNSIGNED | No | automatic | Primary | Key |
| `code` | VARCHAR(20) | No |  | Unique | financial, property or tenancy |
| `name` | VARCHAR(50) | No |  | Unique | Text shown on screen |
| `created_at` | DATETIME | No | now |  | When added |

#### `admin_areas`

One area held by one admin, from the day it was given until it ended.

- **From:** foundation.md: Giving and taking areas
- **Lifecycle:** Ended, never deleted
- **Daily login may:** Read, add, change `ended_at`

| Column | Type | May be empty | Default | Key | Meaning |
|---|---|---|---|---|---|
| `id` | BIGINT UNSIGNED | No | automatic | Primary | Key |
| `user_id` | BIGINT UNSIGNED | No |  | → `users` | Admin |
| `approval_area_id` | BIGINT UNSIGNED | No |  | → `approval_areas` | Area |
| `ended_at` | DATETIME | Still held |  |  | When given up or taken |
| `live_area_id` | BIGINT UNSIGNED | Ended | by MySQL |  | Filled in by MySQL. Stops the same area being given twice |
| `created_at` | DATETIME | No | now |  | When given |

- `uq_admin_areas_live_area_user`: unique `(live_area_id, user_id)`

#### `approval_covers`

One temporary cover: one admin decides for another in one area between two dates.

- **From:** foundation.md: Giving and taking areas
- **Lifecycle:** Ends by its date
- **Daily login may:** Read, add, change `starts_on` and `ends_on`

| Column | Type | May be empty | Default | Key | Meaning |
|---|---|---|---|---|---|
| `id` | BIGINT UNSIGNED | No | automatic | Primary | Key |
| `approval_area_id` | BIGINT UNSIGNED | No |  | → `approval_areas` | Area being covered |
| `covered_user_id` | BIGINT UNSIGNED | No |  | → `users` | Admin who is away |
| `cover_user_id` | BIGINT UNSIGNED | No |  | → `users` | Admin who decides for them |
| `starts_on` | DATE | No |  |  | First day |
| `ends_on` | DATE | No |  |  | Last day. The cover then ends by itself |
| `created_at` | DATETIME | No | now |  | When arranged |
| `updated_at` | DATETIME | No | now |  | Last change |

- `chk_approval_covers_two_people`: `covered_user_id <> cover_user_id`
- `chk_approval_covers_dates`: `ends_on >= starts_on`

#### `approval_types`

One kind of action that needs approval, with the area and the way it is decided.

- **From:** foundation.md: What needs approval
- **Lifecycle:** Fixed list, added by a migration
- **Daily login may:** Read

| Column | Type | May be empty | Default | Key | Meaning |
|---|---|---|---|---|---|
| `id` | BIGINT UNSIGNED | No | automatic | Primary | Key |
| `code` | VARCHAR(50) | No |  | Unique | Name used in the code, such as expense |
| `name` | VARCHAR(100) | No |  | Unique | Text shown on screen |
| `approval_area_id` | BIGINT UNSIGNED | The four special rules have no area |  | → `approval_areas` | Area that decides |
| `decision_rule` | ENUM: area_admin, all_other_admins, objection_deadline, fixed_wait | No |  |  | How it is decided |
| `needs_second_admin` | TINYINT(1) | No | 0 |  | The requester can never approve it (Sensitive money needs a second admin) |
| `created_at` | DATETIME | No | now |  | When added |

- `chk_approval_types_area`: `(decision_rule = 'area_admin') = (approval_area_id IS NOT NULL)`

#### `approval_requests`

One request. The details of what is requested are in the table of its own module, which points here.

- **From:** foundation.md: The life of a request
- **Lifecycle:** Never edited. Only its ending is added
- **Daily login may:** Read, add, change `outcome` and `closed_at`

| Column | Type | May be empty | Default | Key | Meaning |
|---|---|---|---|---|---|
| `id` | BIGINT UNSIGNED | No | automatic | Primary | Key |
| `approval_type_id` | BIGINT UNSIGNED | No |  | → `approval_types` | Kind of action |
| `requested_by_user_id` | BIGINT UNSIGNED | No |  | → `users` | Who asked. Decides who may approve |
| `summary` | VARCHAR(255) | No |  |  | Snapshot: the line the approver read, such as "Expense, water pump, ₱4,500". It must stay as it was, even if a name or number changes later |
| `reason` | VARCHAR(1000) | Only when the action requires a reason |  |  | Why |
| `previous_request_id` | BIGINT UNSIGNED | First request |  | → `approval_requests` | Withdrawn or rejected request that this one replaces |
| `cancels_request_id` | BIGINT UNSIGNED | Not a cancellation |  | → `approval_requests` | Approved change, not started yet, that this request cancels |
| `outcome` | ENUM: approved, rejected, withdrawn | Still waiting |  |  | How it ended |
| `closed_at` | DATETIME | Still waiting |  |  | When it ended |
| `created_at` | DATETIME | No | now |  | When sent |

- `chk_approval_requests_closed`: `(outcome IS NULL) = (closed_at IS NULL)`
- `idx_approval_requests_outcome_created`: search index `(outcome, created_at)`

#### `approval_decisions`

One admin's decision on one request. Adding an admin has one row for each other admin.

- **From:** foundation.md: The life of a request
- **Lifecycle:** Never changed
- **Daily login may:** Read, add

| Column | Type | May be empty | Default | Key | Meaning |
|---|---|---|---|---|---|
| `id` | BIGINT UNSIGNED | No | automatic | Primary | Key |
| `approval_request_id` | BIGINT UNSIGNED | No |  | → `approval_requests` | Request |
| `decided_by_user_id` | BIGINT UNSIGNED | No |  | → `users` | Admin who decided |
| `decision` | ENUM: approve, reject, object | No |  |  | Object is used for removing an admin, taking an area, or an admin cancelling a change of their email address |
| `reason` | VARCHAR(1000) | Required only when rejecting |  |  | Why |
| `approval_cover_id` | BIGINT UNSIGNED | The admin decided for themselves |  | → `approval_covers` | Temporary cover used, shown as "covering for" (Giving and taking areas) |
| `created_at` | DATETIME | No | now |  | When decided |

- `chk_approval_decisions_reason`: `decision <> 'reject' OR reason IS NOT NULL`
- `uq_approval_decisions_request_admin`: unique `(approval_request_id, decided_by_user_id)`

#### `admin_changes`

One request to add or remove an admin, take an area, or change the email address of an admin who lost access.

- **From:** foundation.md: Admins
- **Lifecycle:** Kept. Only the deadline can move later
- **Daily login may:** Read, add, change `deadline_at` and `new_email`

| Column | Type | May be empty | Default | Key | Meaning |
|---|---|---|---|---|---|
| `id` | BIGINT UNSIGNED | No | automatic | Primary | Key |
| `approval_request_id` | BIGINT UNSIGNED | No |  | Unique, → `approval_requests` | Its request. The request type says which of the four changes it is |
| `target_user_id` | BIGINT UNSIGNED | No |  | → `users` | Admin concerned, or the person to add |
| `approval_area_id` | BIGINT UNSIGNED | Only when taking an area |  | → `approval_areas` | Area to take (Giving and taking areas) |
| `takes_over_user_id` | BIGINT UNSIGNED | Nothing to take over |  | → `users` | Admin who takes over the area, or every area that a removal would leave empty (Giving and taking areas) |
| `new_email` | VARCHAR(254) | Only for an email change. Blanked once it is finished |  |  | Requested address (Changing an email address) |
| `deadline_at` | DATETIME | Adding an admin has no deadline |  |  | End of the 7 to 30 days, or of the 7-day wait |
| `created_at` | DATETIME | No | now |  | When requested |
| `updated_at` | DATETIME | No | now |  | Last change |

- `chk_admin_changes_takes_over`: `takes_over_user_id <> target_user_id`
- `chk_admin_changes_area`: `approval_area_id IS NULL OR takes_over_user_id IS NOT NULL`
- `chk_admin_changes_deadline`: `deadline_at >= created_at + INTERVAL 7 DAY`

### Notifications

#### `notification_types`

One kind of notice, with its level and email rule.

- **From:** foundation.md: How they are sent; Who gets what
- **Lifecycle:** Fixed list, added by a migration
- **Daily login may:** Read

| Column | Type | May be empty | Default | Key | Meaning |
|---|---|---|---|---|---|
| `id` | BIGINT UNSIGNED | No | automatic | Primary | Key |
| `code` | VARCHAR(50) | No |  | Unique | Name used in the code, such as bill_issued |
| `name` | VARCHAR(100) | No |  | Unique | Text shown on screen |
| `level` | ENUM: urgent, normal, daily_list | No |  |  | How quickly it is sent |
| `email_rule` | ENUM: none, optional, always | No |  |  | No email, an email the person may turn off, or an email that is always sent |
| `created_at` | DATETIME | No | now |  | When added |

- `chk_notification_types_urgent`: `level <> 'urgent' OR email_rule = 'always'`

#### `notifications`

One notice to one person.

- **From:** foundation.md: How they are sent
- **Lifecycle:** Kept. The bell shows the last 90 days
- **Daily login may:** Read, add, change `opened_at`, `email_status` and `email_sent_at`

| Column | Type | May be empty | Default | Key | Meaning |
|---|---|---|---|---|---|
| `id` | BIGINT UNSIGNED | No | automatic | Primary | Key |
| `notification_type_id` | BIGINT UNSIGNED | No |  | → `notification_types` | Kind of notice |
| `person_id` | BIGINT UNSIGNED | No |  | → `people` | Who it is for. A guardian or a tenant without an account can also get one |
| `message` | VARCHAR(500) | No |  |  | Snapshot: the text the person was given. It must stay as sent |
| `link_path` | VARCHAR(255) | Nothing to open |  |  | Page to open, such as /bills/15 |
| `once_key` | VARCHAR(100) | Not an automatic notice |  | Unique | Stops an automatic notice being created twice when DAMS catches up after being off (When a notice does not arrive) |
| `opened_at` | DATETIME | Not opened |  |  | When opened in DAMS |
| `email_status` | ENUM: not_needed, waiting, sent, not_sent | No | not_needed |  | Not sent means that DAMS stopped trying after 24 hours (When a notice does not arrive) |
| `email_sent_at` | DATETIME | Not sent |  |  | When the email was sent |
| `created_at` | DATETIME | No | now |  | When created. The 24 hours of trying count from here |

- `chk_notifications_sent`: `(email_status = 'sent') = (email_sent_at IS NOT NULL)`
- `idx_notifications_email_status_created`: search index `(email_status, created_at)`
- `idx_notifications_person_created`: search index `(person_id, created_at)`

#### `in_person_notices`

One notice that staff told someone face to face, by call or on paper.

- **From:** foundation.md: When a notice does not arrive
- **Lifecycle:** Kept. The signed copy is erased after 10 years
- **Daily login may:** Read, add, change `signed_file_id` and `witness_name`

| Column | Type | May be empty | Default | Key | Meaning |
|---|---|---|---|---|---|
| `id` | BIGINT UNSIGNED | No | automatic | Primary | Key |
| `notification_id` | BIGINT UNSIGNED | No |  | Unique, → `notifications` | Notice that was told |
| `told_by_user_id` | BIGINT UNSIGNED | No |  | → `users` | Who told the person. For a reversal, it cannot be the person who requested it |
| `method` | ENUM: face_to_face, call, printed_copy | No |  |  | How they were told |
| `told_on` | DATE | No |  |  | Date they were told |
| `signed_file_id` | BIGINT UNSIGNED | Not needed, or not uploaded yet. If needed, the notice does not count until it is uploaded |  | → `files` | Photo of the signed copy |
| `witness_name` | VARCHAR(150) | The tenant signed, or no signature is needed |  |  | Second person who signed because the tenant refused |
| `created_at` | DATETIME | No | now |  | When recorded |

#### `announcements`

One announcement on the portal's Home page.

- **From:** foundation.md: Announcements
- **Lifecycle:** Corrected or taken down, never deleted. The log keeps the old text
- **Daily login may:** Read, add, change

| Column | Type | May be empty | Default | Key | Meaning |
|---|---|---|---|---|---|
| `id` | BIGINT UNSIGNED | No | automatic | Primary | Key |
| `title` | VARCHAR(150) | No |  |  | Title |
| `body` | TEXT | No |  |  | Text |
| `property_id` | BIGINT UNSIGNED | Everyone, or one building |  | → `properties` | Shown only in this property |
| `building_id` | BIGINT UNSIGNED | Everyone, or a whole property |  | → `buildings` | Shown only in this building |
| `ends_on` | DATE | No |  |  | Last day on the Home page |
| `is_emailed` | TINYINT(1) | No | 0 |  | Also sent by email |
| `edited_at` | DATETIME | Never corrected |  |  | When corrected. Shows "Edited" |
| `taken_down_at` | DATETIME | Not taken down |  |  | When taken down |
| `created_at` | DATETIME | No | now |  | When posted |

- `chk_announcements_audience`: `property_id IS NULL OR building_id IS NULL`
- `chk_announcements_ends_on`: `ends_on >= DATE(created_at)`
- `idx_announcements_ends_on`: search index `(ends_on)`

### Activity log and settings

#### `activity_types`

One kind of action that the log records.

- **From:** foundation.md: Who can see it
- **Lifecycle:** Fixed list, added by a migration
- **Daily login may:** Read

| Column | Type | May be empty | Default | Key | Meaning |
|---|---|---|---|---|---|
| `id` | BIGINT UNSIGNED | No | automatic | Primary | Key |
| `code` | VARCHAR(60) | No |  | Unique | Name used in the code, such as tenant_phone_changed |
| `name` | VARCHAR(150) | No |  | Unique | Text shown in the log (What an entry shows) |
| `module` | ENUM: authentication, users_roles, approvals, notifications, activity_log, settings, properties_rooms, tenants, room_assignments, tenant_portal, billing, utilities, payments, expenses, maintenance, dashboard, reports | No |  |  | Module, for searching |
| `is_admin_only` | TINYINT(1) | No | 0 |  | Hidden from staff, such as salaries and logins |
| `needs_review` | TINYINT(1) | No | 0 |  | Always listed in Admin Review (overview.md: Admin Review) |
| `created_at` | DATETIME | No | now |  | When added |

#### `activity_log`

One action. This is the Actions tab.

- **From:** foundation.md: What an entry shows
- **Lifecycle:** Kept, never changed. The removal login may blank `before_values` and `after_values`
- **Daily login may:** Read, add

| Column | Type | May be empty | Default | Key | Meaning |
|---|---|---|---|---|---|
| `id` | BIGINT UNSIGNED | No | automatic | Primary | Key |
| `activity_type_id` | BIGINT UNSIGNED | No |  | → `activity_types` | What was done |
| `user_id` | BIGINT UNSIGNED | DAMS did it by itself, or a stranger typed an unknown email address |  | → `users` | Who did it |
| `acted_as` | ENUM: admin, staff, tenant | Nobody was logged in |  |  | Snapshot: side of the account used. A person can be staff and tenant |
| `person_id` | BIGINT UNSIGNED | Not about a person |  | → `people` | Whose details the entry contains, so they can be found and blanked (Protection) |
| `building_id` | BIGINT UNSIGNED | Not about a building |  | → `buildings` | Snapshot: building of the record at that moment, for searching and for staff limits (Who can see it) |
| `record_type` | VARCHAR(50) | Not about a record, such as a login |  |  | Table of the record |
| `record_id` | BIGINT UNSIGNED | Same as the record type |  |  | Its id in that table. No foreign key, because it can point to any table |
| `before_values` | JSON | Nothing changed, or blanked |  |  | Changed values before |
| `after_values` | JSON | Nothing changed, or blanked |  |  | Changed values after |
| `reason` | VARCHAR(1000) | Only when a reason is required |  |  | Why |
| `is_self_approved` | TINYINT(1) | No | 0 |  | Label "Self-approved" |
| `is_same_person` | TINYINT(1) | No | 0 |  | Label "Same person" |
| `covering_for_user_id` | BIGINT UNSIGNED | Not covering |  | → `users` | Label "Covering for" this admin |
| `device` | VARCHAR(255) | DAMS did it by itself |  |  | Browser and system |
| `ip_address` | VARCHAR(45) | DAMS did it by itself |  |  | Network address |
| `created_at` | DATETIME | No | now |  | When |

- `chk_activity_log_record`: `(record_type IS NULL) = (record_id IS NULL)`
- `chk_activity_log_actor`: `acted_as IS NULL OR user_id IS NOT NULL`
- `idx_activity_log_building_created`: search index `(building_id, created_at)`
- `idx_activity_log_created`: search index `(created_at)`
- `idx_activity_log_record`: search index `(record_type, record_id)`
- `idx_activity_log_type_created`: search index `(activity_type_id, created_at)`
- `idx_activity_log_user_created`: search index `(user_id, created_at)`

#### `page_views`

One page or record opened, or one search. This is the Pages opened tab.

- **From:** foundation.md: What is recorded
- **Lifecycle:** Removed after 1 year, only by the removal login
- **Daily login may:** Read, add

| Column | Type | May be empty | Default | Key | Meaning |
|---|---|---|---|---|---|
| `id` | BIGINT UNSIGNED | No | automatic | Primary | Key |
| `user_id` | BIGINT UNSIGNED | No |  | → `users` | Who opened it |
| `path` | VARCHAR(255) | No |  |  | Page or record, such as /tenants/12. The first part shows the module |
| `search_text` | VARCHAR(255) | Not a search |  |  | What was searched |
| `building_id` | BIGINT UNSIGNED | Not about a building |  | → `buildings` | Snapshot: building of the record at that moment, for searching (Who can see it) |
| `device` | VARCHAR(255) | No |  |  | Browser and system |
| `ip_address` | VARCHAR(45) | No |  |  | Network address |
| `created_at` | DATETIME | No | now |  | When |

- `idx_page_views_building_created`: search index `(building_id, created_at)`
- `idx_page_views_created`: search index `(created_at)`
- `idx_page_views_user_created`: search index `(user_id, created_at)`

#### `settings`

The business settings. There is exactly one row, with one column for each setting.

- **From:** foundation.md: Settings list
- **Lifecycle:** One row, changed but never added or deleted
- **Daily login may:** Read, change

| Column | Type | May be empty | Default | Lowest to highest | Meaning |
|---|---|---|---|---|---|
| `id` | TINYINT UNSIGNED | No | 1 |  | Always 1, so there can be only one row |
| `business_name` | VARCHAR(150) | Listed under Finish setup until an admin fills it in |  |  | Business name |
| `business_address` | VARCHAR(255) | Listed under Finish setup until an admin fills it in |  |  | Address |
| `business_phone` | VARCHAR(20) | Listed under Finish setup until an admin fills it in |  |  | Phone number |
| `business_email` | VARCHAR(254) | Listed under Finish setup until an admin fills it in |  |  | Email address |
| `privacy_contact_name` | VARCHAR(150) | Listed under Finish setup until an admin fills it in |  |  | Person responsible for privacy |
| `privacy_contact_phone` | VARCHAR(20) | Listed under Finish setup until an admin fills it in |  |  | Their phone number |
| `privacy_contact_email` | VARCHAR(254) | Listed under Finish setup until an admin fills it in |  |  | Their email address |
| `check_in_time` | TIME | Listed under Finish setup until an admin fills it in |  |  | Check-in time |
| `check_out_time` | TIME | Listed under Finish setup until an admin fills it in |  |  | Check-out time |
| `daily_list_time` | TIME | No | 08:00:00 |  | Time the daily list is sent |
| `reservation_pay_hours` | SMALLINT UNSIGNED | No | 24 | 1 to 72 | Hours to pay for a reservation |
| `no_show_follow_up_days` | SMALLINT UNSIGNED | No | 3 | 1 to 30 | Days before staff follow up a monthly guest who did not arrive |
| `no_show_cancel_days` | SMALLINT UNSIGNED | No | 7 | 1 to 30 | Days without contact before staff may cancel |
| `contract_default_months` | SMALLINT UNSIGNED | No | 6 | 1 to 24 | Default contract length |
| `contract_min_months` | SMALLINT UNSIGNED | No | 1 | 1 to 12 | Shortest contract |
| `contract_reminder_days` | SMALLINT UNSIGNED | No | 30 | 7 to 90 | Reminder before a contract ends |
| `short_contract_reminder_days` | SMALLINT UNSIGNED | No | 7 | 1 to 15 | The same, for a 1-month contract |
| `move_out_notice_days` | SMALLINT UNSIGNED | No | 30 | 30 to 60 | Notice to move out |
| `deposit_settlement_days` | SMALLINT UNSIGNED | No | 30 | 1 to 30 | Limit for the final deposit settlement |
| `portal_open_days` | SMALLINT UNSIGNED | No | 30 | 7 to 90 | Portal stays open after the tenant becomes Former |
| `id_photo_keep_months` | SMALLINT UNSIGNED | No | 1 | 1 to 6 | ID photo kept after the tenant becomes Former |
| `uncollectible_wait_days` | SMALLINT UNSIGNED | No | 90 | 30 to 365 | Wait after move-out before Uncollectible |
| `abandoned_no_contact_days` | SMALLINT UNSIGNED | No | 30 | 30 to 90 | No contact before Abandoned |
| `rent_bill_lead_days` | SMALLINT UNSIGNED | No | 5 | 1 to 15 | Rent bill issued before the month starts |
| `rent_overdue_after_days` | SMALLINT UNSIGNED | No | 5 | 5 to 15 | Days of the month before a rent bill is Overdue |
| `utility_due_days` | SMALLINT UNSIGNED | No | 7 | 3 to 30 | Days to pay a utility bill |
| `damage_due_days` | SMALLINT UNSIGNED | No | 7 | 3 to 30 | Days to pay a damage bill |
| `deposit_default_months` | DECIMAL(3,2) | No | 1.00 | 0 to 2 | Default deposit, in months of rent |
| `unpaid_rent_alert_count` | SMALLINT UNSIGNED | No | 2 | 1 to 3 | Unpaid rent bills before the stronger alert |
| `rent_increase_cap_percent` | DECIMAL(5,2) | Listed under Finish setup until an admin fills it in |  | 0 to 100 | Rent increase cap for the same tenant |
| `proof_reminder_days` | SMALLINT UNSIGNED | No | 1 | 1 to 7 | Days before an unchecked proof causes a reminder |
| `weekly_check_weekday` | TINYINT UNSIGNED | Listed under Finish setup until an admin fills it in |  | 1 to 7 | Day of the weekly account check, 1 is Monday |
| `emergency_expense_hours` | SMALLINT UNSIGNED | No | 24 | 1 to 72 | Hours to record an emergency expense |
| `former_tenant_keep_years` | SMALLINT UNSIGNED | No | 5 | 5 to 10 | Personal details of former tenants |
| `never_moved_in_keep_years` | SMALLINT UNSIGNED | No | 1 | 1 to 5 | Details of people who never moved in |
| `signed_papers_keep_years` | SMALLINT UNSIGNED | No | 10 | 10 to 15 | Signed papers, eviction and death documents |
| `page_view_keep_years` | SMALLINT UNSIGNED | No | 1 | 1 to 2 | Pages opened |
| `normal_task_days` | SMALLINT UNSIGNED | No | 3 | 1 to 14 | Target for a Normal task |
| `emergency_task_days` | SMALLINT UNSIGNED | No | 1 | 1 to 3 | Target for an Emergency |
| `emergency_second_alert_hours` | SMALLINT UNSIGNED | No | 1 | 1 to 12 | Second alert for an Emergency nobody has taken |
| `max_hold_days` | SMALLINT UNSIGNED | No | 7 | 1 to 30 | Longest hold a worker can set |
| `fixed_answer_days` | SMALLINT UNSIGNED | No | 3 | 1 to 14 | Time to answer Fixed or Not fixed |
| `visit_notice_hours` | SMALLINT UNSIGNED | No | 24 | 24 to 72 | Notice for a visit the owner needs |
| `setup_completed_at` | DATETIME | First setup not done |  |  | When the first setup was finished. The setup screen is then locked |
| `opening_records_closed_at` | DATETIME | Still open, or not used |  |  | When the opening records step was closed |
| `created_at` | DATETIME | No | now |  | When DAMS was installed |
| `updated_at` | DATETIME | No | now |  | Last change |

- `chk_settings_single_row`: `id = 1`
- `chk_settings_contract_order`: `contract_default_months >= contract_min_months`
- `chk_settings_no_show_order`: `no_show_cancel_days >= no_show_follow_up_days`
- `chk_settings_task_order`: `normal_task_days >= emergency_task_days`
- One CHECK per limit, named `chk_settings_` and the column, such as `chk_settings_utility_due_days`

## Normalization audit

A table is in 3NF when every column depends on the key, the whole key, and nothing else. `id` is a candidate key of every table except `role_permissions`.

| Table | Other candidate keys | What the columns depend on | Result |
|---|---|---|---|
| `people` | None. Relatives may share a name or phone number | The person | 3NF |
| `id_types` | `name` | The ID type | BCNF |
| `files` | None while erased, because `storage_path` is then empty | The file | 3NF |
| `users` | `person_id` | The account. Name, phone and photo are in `people` | BCNF |
| `user_tokens` | `token_hash` | The link or code | BCNF |
| `user_devices` | `token_hash` | The device of one account | BCNF |
| `consents` | None. A person may agree to the same version again after returning | The agreement | 3NF |
| `roles` | `name` | The role | BCNF |
| `permissions` | `code`, `name` | The permission | BCNF |
| `role_permissions` | Key is `role_id` + `permission_id` | Both columns need the whole key: a permission is allowed for one role | BCNF |
| `user_roles`, `user_buildings`, `admin_areas` | None. The same pair can return later | The period in which it was held | 3NF |
| `approval_areas` | `code`, `name` | The area | BCNF |
| `approval_covers` | None | The cover | 3NF |
| `approval_types` | `code`, `name` | The kind of action | BCNF |
| `approval_requests` | None | The request. The area is not here, because the type decides it | 3NF |
| `approval_decisions` | `approval_request_id` + `decided_by_user_id` | One admin's decision | BCNF |
| `admin_changes` | `approval_request_id` | The change. Its kind is not here, because the request already has it | BCNF |
| `notification_types` | `code`, `name` | The kind of notice | BCNF |
| `notifications` | None | One notice to one person. The level is not here, because the type decides it | 3NF |
| `in_person_notices` | `notification_id` | How that notice was told | BCNF |
| `announcements` | None | The announcement | 3NF |
| `activity_types` | `code`, `name` | The kind of action | BCNF |
| `activity_log`, `page_views` | None | One event. The module of an action is not here, because the type decides it | 3NF |
| `settings` | Only one row | The business | BCNF |

**Problems the splits prevent**

| Split | Without it |
|---|---|
| `people` from `users` and `tenants` | A cashier who is also a tenant has two phone numbers, and changing one leaves the other wrong |
| `role_permissions` from `roles` | A new permission would need a new column in `roles` |
| `user_roles` from `users` | A person could hold only one role, and taking it away would lose the history |
| `approval_types` from `approval_requests` | Moving an action to another area would mean changing every old request |
| `approval_decisions` from `approval_requests` | Adding an admin needs a decision from several admins, and one request has room for only one |
| `notification_types` from `notifications` | Two notices of the same kind could have different levels |
| `activity_types` from `activity_log` | The name and module of an action would be repeated in about a million rows a year |
| `in_person_notices` from `notifications` | Most notices would carry five columns that are always empty |

**Columns that look like repeats, but are not**

| Column | Reason |
|---|---|
| `approval_requests.summary`, `notifications.message` | Snapshots of what a person read |
| `activity_log.acted_as`, `building_id` and the three labels, `page_views.building_id` | Snapshots. A log entry must show what was true at that moment |
| `approval_requests.outcome` | Not always the same as a decision. DAMS itself ends a request when a deadline passes, and an added admin needs several decisions |
| `live_purpose`, `live_role_id`, `live_building_id`, `live_area_id` | Filled in by MySQL. They allow only one open row |
| `files.erased_at` and `storage_path`, `notifications.email_status` and `email_sent_at` | They change together, and a CHECK keeps them in agreement |

## Rule map

How each rule in [foundation.md](foundation.md) is kept:

- **MySQL:** a constraint, named here
- **Lock:** a transaction that locks a row first, so two people cannot act at once
- **Login:** a right that the daily database login does not have
- **Code:** checked by the server
- **No table:** not about stored data

| Heading | Rule | Kept by |
|---|---|---|
| **Summary**, **Background**, **Users**, **Terms**, **Using this document**, **Not included** | Explanations and limits | No table |
| **Rules for the whole system** | Nothing is deleted | Login: no delete right |
| | Access is checked on every request, using current roles | Code, reading `user_roles`, `user_buildings` and `role_permissions` |
| **First setup** | Setup code; screen locks permanently | Code; `settings.setup_completed_at` |
| | The first admin gets all three areas | Code, in one transaction |
| **Invitations** | Works once; a new one cancels the old one | MySQL: `uq_user_tokens_live_user`, `chk_user_tokens_one_end` |
| | Expires after 3 days | Code sets `expires_at`; MySQL: `chk_user_tokens_expiry` |
| | Accepted terms, with date and version | `consents` |
| | Who may send or correct an invitation; address printed on the contract | Code; the contract is in Tenancy |
| | An address of a staff or admin account is refused | MySQL: `uq_users_email` |
| **Passwords** | Length, characters, common passwords | Code. The password itself is never saved |
| | Reset link: once, 30 minutes, logs out every device | `user_tokens`; `users.logged_out_all_at` |
| **Logging in** | 5 wrong passwords: 15-minute wait | Code; `failed_login_count` and `login_blocked_until` |
| | One device trying many accounts is slowed down | No table: the login limiter |
| | 6-digit code: once, 10 minutes, 5 tries | `user_tokens.wrong_tries`; MySQL: `uq_user_tokens_live_user` |
| | Device remembered for 30 days | `user_devices` |
| | Logged out after no activity | Code; `sessions` |
| | Log out of all devices; list of recent logins | `users.logged_out_all_at`; `activity_log` |
| **Password asked again** | Unless typed in the last 10 minutes | Code; `sessions` |
| **Changing an email address** | Nothing changes until the new address is confirmed | `user_tokens.new_email`; MySQL: `chk_user_tokens_new_email` |
| | An admin who lost access: 7 days, never shorter | MySQL: `chk_admin_changes_deadline`; Code |
| | The admin concerned can cancel it | `approval_decisions`, as "object" |
| | Recovery command on the server | Code; `activity_log` |
| **Accounts** | One person, one account, one email address | MySQL: `uq_users_person_id`, `uq_users_email` |
| | Only staff and tenant can be combined | MySQL: `chk_users_sides` |
| | Each side is switched separately | `users.is_staff`, `users.is_tenant` |
| | Staff never act on their own tenant record | Code, comparing `person_id` |
| | Access changes take effect at once | Code reads the tables on every request |
| **Roles and buildings** | Several roles and buildings, none given twice | MySQL: `uq_user_roles_live_role_user`, `uq_user_buildings_live_building_user` |
| | Role names are not repeated | MySQL: `uq_roles_name` |
| | A role is deactivated only when no active staff hold it | Lock: the `roles` row; Code |
| | The six sensitive permissions, reports, work and announcements | `permissions` |
| **Starter roles** | Restore default | `role_permissions.is_starter_default` |
| **Staff leaving and returning** | Open tasks, cash and requests are listed | Code; tables of other groups |
| | Returning: new invitation, roles given again | Code ends the old rows and sends a new `user_tokens` row |
| **Admins** | Adding: every other active admin approves | Lock: the `approval_requests` row; MySQL: `uq_approval_decisions_request_admin` |
| | Removing: 7 to 30 days, later but never sooner | MySQL: at least 7 days, `chk_admin_changes_deadline`. Code: the 30 days, and never sooner |
| | Never approves their own removal | Code |
| | Always at least one active admin | Lock: the `settings` row; Code |
| **Who approves** | Areas and what they cover | `approval_areas`, `approval_types` |
| | Staff never approve | Code; `users.is_admin` |
| **Sensitive money needs a second admin** | The requester cannot approve; a lone admin can | `approval_types.needs_second_admin`; Code |
| | An expense or repayment paid to the requester | Code, with the Money tables |
| **Giving and taking areas** | Never to yourself; an area is never empty | Lock: the `settings` row; Code |
| | An area is not given twice | MySQL: `uq_admin_areas_live_area_user` |
| | Temporary cover: two people, two dates | MySQL: `chk_approval_covers_two_people`, `chk_approval_covers_dates` |
| | The cover cannot approve their own requests | Code |
| | Taking an area names who takes over | MySQL: `chk_admin_changes_area`, `chk_admin_changes_takes_over` |
| **The life of a request** | A sent request cannot be edited | Login: only `outcome` and `closed_at` can change |
| | The first decision counts | Lock: the `approval_requests` row |
| | Conditions are checked again at approval | Code, in the same transaction |
| | A rejection needs a reason | MySQL: `chk_approval_decisions_reason` |
| | A corrected copy is linked; an approved change can be cancelled | `previous_request_id`, `cancels_request_id` |
| | Date passed | Code, from the date in the module's own table |
| | Reminders after 2 and 5 days, then weekly | Code; `notifications.once_key` |
| | Staff see only their own requests | Code; `requested_by_user_id` |
| **What needs approval** | The list of actions | `approval_types`; MySQL: `chk_approval_types_area` |
| **How they are sent** | Three levels; which emails can be turned off | `notification_types`; MySQL: `chk_notification_types_urgent` |
| | People turn off emails | `users.wants_normal_emails`, `users.wants_daily_emails` |
| | Sent to people by permission and building | Code |
| | Time sent and opened | `notifications`; MySQL: `chk_notifications_sent` |
| **Who gets what** | The list of notices | `notification_types`; Code |
| **What an email may contain** | Never passwords, IDs or account numbers | Code |
| **When a notice does not arrive** | Tried for 24 hours, then Not sent | `notifications.email_status`; Code |
| | Missed notices are sent once when DAMS starts again | MySQL: `uq_notifications_once_key` |
| | Told in person: date, how, by whom | `in_person_notices` |
| | A reversal is told by someone else | Code; `told_by_user_id` |
| | Signed copy or witness; not given until uploaded | `signed_file_id`, `witness_name`; Code |
| **Announcements** | Everyone, a property or a building | MySQL: `chk_announcements_audience` |
| | Until the end date; corrected or taken down | `ends_on`, `edited_at`, `taken_down_at` |
| **What is recorded** | Actions and Pages opened | `activity_log`, `page_views` |
| **What an entry shows** | Who, what, record, before and after, reason, labels, device | `activity_log`; MySQL: `chk_activity_log_record`, `chk_activity_log_actor` |
| | The role shown beside the name | Calculated from `user_roles` on that day |
| **Protection** | Nobody edits or deletes an entry | Login: may only read and add |
| | An action and its entry are saved together | One transaction |
| | Blanking uses a separate login | Login: the removal login can change only `before_values` and `after_values` in the log |
| **Who can see it** | Admin-only entries; staff see their buildings | `activity_types.is_admin_only`; `building_id` |
| | Search by person, date, building, module and action | The five search indexes of `activity_log` |
| **Rules** (Settings) | Only admins; every change is told | Code; `activity_log`; `notifications` |
| | Lowest and highest values | MySQL: the `chk_settings_` checks |
| | Changes apply only to new things | The other groups: records keep their own values |
| **Settings list** | Values marked **[F]** | Their own tables in Properties & Rooms and Money, linked to a request |
| | Finish setup | Empty columns in `settings` |
| **Opening records** | Used once, then closed | `settings.opening_records_closed_at`; the entries are in Tenancy and Money |
| **Keeping and removing personal data** | Each removal is recorded | The removal login; `activity_log` |
| | ID photo and signed copies | `files.erased_at` |
| | Details of people | `people` and `users.email` can be emptied |
| | Former staff, 1 year | `users.work_ended_at` |
| | Pages opened, 1 year | The removal login is the only one that can delete them |
| | An admin pauses a removal | `tenants.removal_paused_at`, in Tenancy |
| **Backups** | Nightly, encrypted, restored on the server | No table; results in `activity_log` |
| **A new staff member**, **An expense request**, **An admin loses their email address**, **A cashier leaves suddenly** | Examples of the rules above | The same tables |

The constraints that are not named here only protect the data itself, such as a code or name that must not repeat, or an end date that cannot be before the start. They are listed under each table in the data dictionary.

## Design audit

| Question | Answer |
|---|---|
| **One fact, one place** | |
| Does every column depend on the whole key and nothing else? | Yes. See the normalization audit |
| Is anything stored that could be calculated? | Only the snapshots listed there |
| Does any table store a parent's parent? | Only the building in `activity_log` and `page_views`, as a snapshot |
| Do two tables describe the same thing? | No. `tenants` points to `people` and does not repeat the name, phone number or ID |
| Are there lists inside a column, or numbered columns? | No numbered columns. `before_values` and `after_values` are JSON, because each kind of action changes different fields. They are only shown, never used in calculations |
| **Keys and rules** | |
| Does every table have a primary key, and every natural key a `UNIQUE`? | Yes, all 27 |
| Do foreign keys have matching types, their own names and a stated rule? | Yes, all 45. MySQL refuses types that do not match |
| Is every `UNIQUE` with an empty column safe? | Yes. The four live columns come first in their index. The other order let MySQL 9.7.4 save a row for a user who does not exist |
| Does every number and date range have a CHECK? | The settings, covers, deadlines and expiry dates do. `ended_at` in the three access tables does not, because the server fills it in and nobody types it. The server also refuses a future `told_on` or `agreed_on`, because a CHECK cannot use today's date |
| Do foreign keys form a circle? | No. `files`, `id_types`, `roles`, `permissions` and `approval_areas` point to nothing, and the rest point back to them. A request may point to an older request |
| **DAMS** | |
| Is every rule in the map, and does every constraint named there exist? | Yes. A script compared both with foundation.md and the tested tables |
| Does everything come from the documents? | Yes, except the lowest and highest values in `settings`. Those are proposals, apart from the 0 to 2 months of deposit |
| Can everything in the removal list be emptied? | Yes for this group, tested with the removal login. Home addresses, emergency contacts, contracts and screenshots are in the other groups |
| Does every "only one" rule have a lock or a `UNIQUE`? | Yes. See "Lock" and "MySQL" in the rule map |
| Do the names match the terms in the documents? | Yes |
