# Tenancy Tables in Detail

The 19 tables of the Tenants, Room Assignments and Tenant Portal modules. The rules come from [tenancy.md](tenancy.md). The table list, the design rules and how to read this document are in [database.md](database.md).

## Choices to know about

1. **A tenancy starts before the first stay.** DAMS creates it when staff start the move-in, so the contract and the deposit already have something to belong to. The stay is added when the move-in checklist is complete.
2. **`tenancies.closed_at` is the moment the tenant becomes Former.** The portal, ID photo and 5-year periods count from it. The status itself is still calculated.
3. **MySQL refuses two current tenants in one bed or one whole room,** even if the code has a mistake.
4. **A contract belongs to the tenancy, not to the room.** That is why it continues after a transfer.
5. **A transfer is a new row in `stays`,** with its reason and signed slip.
6. **An exception is used once.** When an admin allows Ana to renew with overdue bills, staff can continue one time. The next time needs a new decision.
7. **An email address given at registration is saved in `users`,** without a password and with the tenant side off. This keeps one address for one person, and it can receive bills before the portal is used.
8. **Legal reasons for "Ended by owner" in a covered room** are: the owner needs it, repairs with an official order, and an expired contract. They come from Section 9 of the Rent Control Act; see [legal-basis.md](legal-basis.md#ending-a-stay). A question about the third one is on the list for the lawyer.

## Relationships

The label is the column that makes the link. A line with a circle on the first side means "may have none". Links to `approval_requests` and `files`, and links to `users` that only show who did something, are left out here. They are in the dictionary.

**Tenants**

```mermaid
erDiagram
  people ||--o| tenants : "person"
  buildings ||--o{ tenants : "registered building"
  tenants |o--o{ tenants : "duplicate of tenant"
  tenants ||--o{ guardians : "tenant"
  people ||--o{ guardians : "person"
  people ||--o{ admin_exceptions : "person"
  tenancies ||--o{ contact_attempts : "tenancy"
```

**Rentals**

```mermaid
erDiagram
  tenants ||--o{ tenancies : "tenant"
  tenancies ||--o{ stays : "tenancy"
  rooms |o--o{ stays : "room"
  beds |o--o{ stays : "bed"
  reservations |o--o{ stays : "reservation"
  tenancies ||--o{ contracts : "tenancy"
  stays ||--o{ stay_rates : "stay"
  rates |o--o{ stay_rates : "rate"
  contracts |o--o{ stay_rates : "contract"
  stays ||--o{ occupants : "stay"
  people ||--o{ occupants : "person"
  occupants ||--o{ main_tenant_changes : "occupant"
  tenancies |o--o| main_tenant_changes : "new tenancy"
  stays ||--o{ stay_voids : "stay"
  rooms |o--o{ stay_voids : "correct room"
  beds |o--o{ stay_voids : "correct bed"
  stays |o--o| stay_voids : "new stay"
  stays ||--o{ temporary_moves : "stay"
  rooms |o--o{ temporary_moves : "room"
  beds |o--o{ temporary_moves : "bed"
  tasks ||--o{ temporary_moves : "task"
```

**Checklists and moving out**

```mermaid
erDiagram
  rooms |o--o{ checklist_items : "room"
  beds |o--o{ checklist_items : "bed"
  stays |o--o{ checklists : "stay"
  temporary_moves |o--o{ checklists : "temporary move"
  checklists ||--o{ checklist_results : "checklist"
  checklist_items ||--o{ checklist_results : "checklist item"
  tenancies ||--o{ tenant_requests : "tenancy"
  tenancies ||--o{ move_outs : "tenancy"
  move_out_reasons ||--o{ move_outs : "move out reason"
  tenant_requests |o--o| move_outs : "tenant request"
  move_outs ||--o{ move_out_files : "move out"
```

## Data dictionary

### Tenants

#### `tenants`

One tenant record. The name, phone number and ID are in `people`.

- **From:** tenancy.md: Who has a tenant record
- **Lifecycle:** Archived, never deleted. Personal details are blanked
- **Daily login may:** Read, add, change

| Column | Type | May be empty | Default | Key | Meaning |
|---|---|---|---|---|---|
| `id` | BIGINT UNSIGNED | No | automatic | Primary | Key |
| `person_id` | BIGINT UNSIGNED | No |  | Unique, → `people` | Who it is. One person has one permanent record |
| `registered_building_id` | BIGINT UNSIGNED | No |  | → `buildings` | Building where the person was registered (Which staff can see a tenant) |
| `home_address` | VARCHAR(255) | Asked before a monthly move-in. Blanked |  |  | Home address (Information collected) |
| `emergency_contact_name` | VARCHAR(150) | Asked before a monthly move-in. Blanked |  |  | Person to call in an emergency (Information collected) |
| `emergency_contact_number` | VARCHAR(20) | Asked before a monthly move-in. Blanked |  |  | Their phone number (Information collected) |
| `portal_closed_at` | DATETIME | The normal portal rules apply |  |  | When an admin closed the portal early (Functions: Tenant Portal) |
| `removal_paused_at` | DATETIME | Not paused |  |  | When an admin paused the removal of personal data, during a dispute (Valid ID) |
| `removal_pause_reason` | VARCHAR(1000) | Not paused |  |  | Why |
| `archived_at` | DATETIME | Not archived |  |  | When archived (Functions: Tenants) |
| `duplicate_of_tenant_id` | BIGINT UNSIGNED | Not a duplicate |  | → `tenants` | The correct record, when this one is an extra (Registering a tenant) |
| `created_at` | DATETIME | No | now |  | When registered |
| `updated_at` | DATETIME | No | now |  | Last change |

- `chk_tenants_pause`: `(removal_paused_at IS NULL) = (removal_pause_reason IS NULL)`
- `chk_tenants_duplicate`: `duplicate_of_tenant_id IS NULL OR archived_at IS NOT NULL`

#### `guardians`

One parent or guardian of one tenant under 18. The name, phone number and ID are in `people`.

- **From:** tenancy.md: Tenants under 18
- **Lifecycle:** Kept. Personal details are blanked
- **Daily login may:** Read, add, change

| Column | Type | May be empty | Default | Key | Meaning |
|---|---|---|---|---|---|
| `id` | BIGINT UNSIGNED | No | automatic | Primary | Key |
| `tenant_id` | BIGINT UNSIGNED | No |  | → `tenants` | Minor tenant |
| `person_id` | BIGINT UNSIGNED | No |  | → `people` | Parent or guardian |
| `relationship` | VARCHAR(60) | Blanked |  |  | Such as Mother |
| `email` | VARCHAR(254) | Not given. Blanked |  |  | Address for copies of bills and receipts. A guardian has no login |
| `is_emailed` | TINYINT(1) | No | 1 |  | Copies are sent. Switched off when the tenant turns 18, unless the tenant agrees |
| `created_at` | DATETIME | No | now |  | When recorded |
| `updated_at` | DATETIME | No | now |  | Last change |

- `uq_guardians_tenant_person`: unique `(tenant_id, person_id)`

#### `admin_exceptions`

One block that an admin allowed, with the reason. Staff can then continue once.

- **From:** tenancy.md: Warnings about past stays
- **Lifecycle:** Used once, then kept
- **Daily login may:** Read, add, change `used_at`

| Column | Type | May be empty | Default | Key | Meaning |
|---|---|---|---|---|---|
| `id` | BIGINT UNSIGNED | No | automatic | Primary | Key |
| `person_id` | BIGINT UNSIGNED | No |  | → `people` | Tenant or occupant it is about |
| `kind` | ENUM: past_eviction, unpaid_balance, no_id, different_person, overdue_renewal, overdue_transfer, overdue_main_tenant_change, rent_increase, deposit_amount, past_date | No |  |  | What was allowed |
| `allowed_amount` | DECIMAL(12,2) | No amount is involved |  |  | Rent or deposit that was allowed (Contracts) |
| `allowed_by_user_id` | BIGINT UNSIGNED | No |  | → `users` | Admin who allowed it |
| `reason` | VARCHAR(1000) | No |  |  | Why |
| `used_at` | DATETIME | Not used yet |  |  | When staff used it |
| `created_at` | DATETIME | No | now |  | When allowed |

- `chk_admin_exceptions_amount`: `(kind IN ('rent_increase', 'deposit_amount')) = (allowed_amount IS NOT NULL)`

#### `contact_attempts`

One attempt to reach a tenant.

- **From:** tenancy.md: Abandoned
- **Lifecycle:** Never changed
- **Daily login may:** Read, add

| Column | Type | May be empty | Default | Key | Meaning |
|---|---|---|---|---|---|
| `id` | BIGINT UNSIGNED | No | automatic | Primary | Key |
| `tenancy_id` | BIGINT UNSIGNED | No |  | → `tenancies` | Tenancy |
| `attempted_at` | DATETIME | No |  |  | When |
| `contacted` | ENUM: tenant, emergency_contact | No |  |  | Who was contacted |
| `method` | ENUM: call, text, email, visit, letter | No |  |  | How |
| `is_final_notice` | TINYINT(1) | No | 0 |  | This was the written final notice |
| `result` | VARCHAR(500) | No |  |  | What happened |
| `created_at` | DATETIME | No | now |  | When recorded |

### Rentals

#### `tenancies`

One unbroken rental by one tenant, from move-in to move-out. It has one deposit and one set of billing dates.

- **From:** tenancy.md: Terms
- **Lifecycle:** Kept
- **Daily login may:** Read, add, change

| Column | Type | May be empty | Default | Key | Meaning |
|---|---|---|---|---|---|
| `id` | BIGINT UNSIGNED | No | automatic | Primary | Key |
| `tenant_id` | BIGINT UNSIGNED | No |  | → `tenants` | Tenant responsible for the bills |
| `billing_starts_on` | DATE | Only daily stays so far |  |  | First day of the first rental month. Every later month is 30 days after it (money.md: Rental month) |
| `is_opening_record` | TINYINT(1) | No | 0 |  | Already living there when DAMS was installed (foundation.md: Opening records) |
| `cancelled_at` | DATETIME | Not cancelled |  |  | The move-in was started but never finished (Moving in) |
| `closed_at` | DATETIME | Still open |  |  | When everything was settled, or the balance was marked uncollectible. The tenant becomes Former, and nothing more is charged (Statuses) |
| `created_at` | DATETIME | No | now |  | When the move-in was started |
| `updated_at` | DATETIME | No | now |  | Last change |

- `chk_tenancies_one_end`: `cancelled_at IS NULL OR closed_at IS NULL`

#### `stays`

One tenant in one room or bed, with a start and an end.

- **From:** tenancy.md: Module 2: Room Assignments
- **Lifecycle:** Kept. A wrong one is marked Voided
- **Daily login may:** Read, add, change

| Column | Type | May be empty | Default | Key | Meaning |
|---|---|---|---|---|---|
| `id` | BIGINT UNSIGNED | No | automatic | Primary | Key |
| `tenancy_id` | BIGINT UNSIGNED | No |  | → `tenancies` | Tenancy it is part of. A transfer adds a stay to the same tenancy |
| `room_id` | BIGINT UNSIGNED | One bed is rented |  | → `rooms` | Whole room |
| `bed_id` | BIGINT UNSIGNED | A whole room is rented |  | → `beds` | Bed |
| `stay_type` | ENUM: monthly, daily | No |  |  | Monthly or daily |
| `reservation_id` | BIGINT UNSIGNED | A walk-in, transfer or opening record |  | → `reservations` | Reservation it came from |
| `starts_on` | DATE | No |  |  | Move-in, check-in or transfer date |
| `planned_end_on` | DATE | A monthly stay ends by its contract or move-out |  |  | Paid check-out date of a daily stay (Daily guests who overstay) |
| `ended_on` | DATE | Still there |  |  | Day the tenant left this room or bed. It can be rented again from this day (Moving out) |
| `transfer_reason` | VARCHAR(1000) | Not a transfer |  |  | Why the tenant was transferred here (Transfers) |
| `transfer_slip_file_id` | BIGINT UNSIGNED | Not a transfer, or not uploaded yet |  | → `files` | Signed transfer slip (Transfers) |
| `is_owner_caused` | TINYINT(1) | No | 0 |  | The owner caused the transfer, so a higher rent is not charged until the contract ends (Transfers) |
| `voided_at` | DATETIME | Not voided |  |  | When an approved request marked it as wrong (Fixing mistakes) |
| `live_room_id` | BIGINT UNSIGNED | Ended, voided or a bed | by MySQL | Unique | Filled in by MySQL. Only one tenant can live in a whole room |
| `live_bed_id` | BIGINT UNSIGNED | Ended, voided or a whole room | by MySQL | Unique | Filled in by MySQL. Only one tenant can live in a bed |
| `live_reservation_id` | BIGINT UNSIGNED | Voided, or no reservation | by MySQL | Unique | Filled in by MySQL. A reservation becomes a stay only once |
| `created_at` | DATETIME | No | now |  | When recorded |
| `updated_at` | DATETIME | No | now |  | Last change |

- `chk_stays_room_or_bed`: `(room_id IS NULL) <> (bed_id IS NULL)`
- `chk_stays_daily_bed`: `stay_type = 'monthly' OR bed_id IS NOT NULL`
- `chk_stays_planned_end`: `(stay_type = 'daily') = (planned_end_on IS NOT NULL)`
- `chk_stays_dates`: `planned_end_on > starts_on AND ended_on >= starts_on`
- `chk_stays_transfer`: `transfer_reason IS NOT NULL OR (transfer_slip_file_id IS NULL AND is_owner_caused = 0)`

#### `contracts`

One rental contract, printed by DAMS and signed on paper.

- **From:** tenancy.md: Contracts
- **Lifecycle:** Kept. The signed copy is erased after 10 years
- **Daily login may:** Read, add, change `signed_on`, `signed_file_id`, `is_signed_by_guardian` and `cancelled_at`

| Column | Type | May be empty | Default | Key | Meaning |
|---|---|---|---|---|---|
| `id` | BIGINT UNSIGNED | No | automatic | Primary | Key |
| `tenancy_id` | BIGINT UNSIGNED | No |  | → `tenancies` | Tenancy it belongs to. It continues after a transfer |
| `starts_on` | DATE | No |  |  | First day |
| `ends_on` | DATE | No |  |  | Last day, as printed. A 6-month contract is 180 days |
| `rent_amount` | DECIMAL(12,2) | No |  |  | Snapshot: monthly rent, as printed |
| `deposit_amount` | DECIMAL(12,2) | No |  |  | Deposit the tenant agreed to. It does not change until the contract ends (money.md: Deposits) |
| `signed_on` | DATE | Printed, but not signed yet |  |  | Date signed |
| `signed_file_id` | BIGINT UNSIGNED | Not uploaded yet |  | Unique, → `files` | Photo or scan of the signed contract |
| `is_signed_by_guardian` | TINYINT(1) | No | 0 |  | Signed by a guardian, because the tenant was under 18 (Tenants under 18) |
| `cancelled_at` | DATETIME | Not cancelled |  |  | Never signed, or replaced because it was wrong (Fixing mistakes) |
| `created_at` | DATETIME | No | now |  | When printed |

- `chk_contracts_dates`: `ends_on > starts_on`
- `chk_contracts_amounts`: `rent_amount > 0 AND deposit_amount >= 0`

#### `stay_rates`

One saved rate of a stay, from a date. A stay keeps its own rate when the room's price changes.

- **From:** tenancy.md: Contracts
- **Lifecycle:** Kept. A change that has not started can be cancelled
- **Daily login may:** Read, add, change `cancelled_at`

| Column | Type | May be empty | Default | Key | Meaning |
|---|---|---|---|---|---|
| `id` | BIGINT UNSIGNED | No | automatic | Primary | Key |
| `stay_id` | BIGINT UNSIGNED | No |  | → `stays` | Stay |
| `amount` | DECIMAL(12,2) | No |  |  | Snapshot: rent per month, or price per night of a daily stay |
| `starts_on` | DATE | No |  |  | First day of this rate |
| `rate_id` | BIGINT UNSIGNED | A contract, reservation or opening record set it |  | → `rates` | Rate change that caused it (properties-and-rooms.md: Changing a rate) |
| `contract_id` | BIGINT UNSIGNED | A rate change, daily stay or opening record set it |  | → `contracts` | Contract that set it |
| `cancelled_at` | DATETIME | Not cancelled |  |  | Cancelled before it started, such as when a renewal sets another rent (foundation.md: The life of a request) |
| `live_starts_on` | DATE | Cancelled | by MySQL |  | Filled in by MySQL. A stay has only one rate from each date |
| `created_at` | DATETIME | No | now |  | When saved |

- `chk_stay_rates_amount`: `amount > 0`
- `chk_stay_rates_one_source`: `rate_id IS NULL OR contract_id IS NULL`
- `uq_stay_rates_live_date_stay`: unique `(live_starts_on, stay_id)`

#### `occupants`

One other person living in a whole room with the main tenant. The name, phone number and ID are in `people`.

- **From:** tenancy.md: Information collected
- **Lifecycle:** Kept. Personal details are blanked
- **Daily login may:** Read, add, change

| Column | Type | May be empty | Default | Key | Meaning |
|---|---|---|---|---|---|
| `id` | BIGINT UNSIGNED | No | automatic | Primary | Key |
| `stay_id` | BIGINT UNSIGNED | No |  | → `stays` | Stay of the main tenant |
| `person_id` | BIGINT UNSIGNED | No |  | → `people` | Occupant |
| `relationship` | VARCHAR(60) | Blanked |  |  | Relationship to the main tenant |
| `moved_in_on` | DATE | No |  |  | First day (Changing the main tenant) |
| `moved_out_on` | DATE | Still there |  |  | Last day (Changing the main tenant) |
| `created_at` | DATETIME | No | now |  | When recorded |
| `updated_at` | DATETIME | No | now |  | Last change |

- `chk_occupants_dates`: `moved_out_on >= moved_in_on`
- `uq_occupants_stay_person_date`: unique `(stay_id, person_id, moved_in_on)`

#### `main_tenant_changes`

One handover of a whole room to another occupant.

- **From:** tenancy.md: Changing the main tenant
- **Lifecycle:** Kept
- **Daily login may:** Read, add, change `new_tenancy_id`

| Column | Type | May be empty | Default | Key | Meaning |
|---|---|---|---|---|---|
| `id` | BIGINT UNSIGNED | No | automatic | Primary | Key |
| `occupant_id` | BIGINT UNSIGNED | No |  | → `occupants` | Occupant who becomes the main tenant. This also shows the room and the old main tenant |
| `changes_on` | DATE | No |  |  | Date of the change |
| `approval_request_id` | BIGINT UNSIGNED | The contract has already ended |  | Unique, → `approval_requests` | Tenancy approval |
| `new_tenancy_id` | BIGINT UNSIGNED | Not done yet |  | Unique, → `tenancies` | Tenancy of the new main tenant |
| `created_at` | DATETIME | No | now |  | When recorded |

#### `stay_voids`

One request to void a wrong stay, with the correct one if there is one.

- **From:** tenancy.md: Fixing mistakes
- **Lifecycle:** Never changed, except for the link to the new stay
- **Daily login may:** Read, add, change `new_stay_id`

| Column | Type | May be empty | Default | Key | Meaning |
|---|---|---|---|---|---|
| `id` | BIGINT UNSIGNED | No | automatic | Primary | Key |
| `approval_request_id` | BIGINT UNSIGNED | No |  | Unique, → `approval_requests` | Tenancy approval, with the reason |
| `stay_id` | BIGINT UNSIGNED | No |  | → `stays` | Wrong stay |
| `correct_room_id` | BIGINT UNSIGNED | The correct place is a bed, or there is no correct stay |  | → `rooms` | Correct whole room |
| `correct_bed_id` | BIGINT UNSIGNED | The correct place is a room, or there is no correct stay |  | → `beds` | Correct bed |
| `correct_starts_on` | DATE | There is no correct stay |  |  | Correct first day |
| `correct_ended_on` | DATE | Still there, or there is no correct stay |  |  | Correct last day |
| `correct_rate_amount` | DECIMAL(12,2) | There is no correct stay |  |  | Correct rate |
| `new_stay_id` | BIGINT UNSIGNED | Not approved, or there is no correct stay |  | Unique, → `stays` | Stay that DAMS made after approval |
| `created_at` | DATETIME | No | now |  | When requested |

- `chk_stay_voids_complete`: `((correct_room_id IS NULL) <> (correct_bed_id IS NULL)) = (correct_starts_on IS NOT NULL) AND (correct_starts_on IS NULL) = (correct_rate_amount IS NULL) AND (correct_room_id IS NULL OR correct_bed_id IS NULL)`
- `chk_stay_voids_dates`: `correct_ended_on >= correct_starts_on`
- `chk_stay_voids_rate`: `correct_rate_amount > 0`

#### `temporary_moves`

One temporary move to another room or bed during a repair. The stay does not change.

- **From:** tenancy.md: Temporary move
- **Lifecycle:** Kept
- **Daily login may:** Read, add, change `expected_return_on` and `returned_on`

| Column | Type | May be empty | Default | Key | Meaning |
|---|---|---|---|---|---|
| `id` | BIGINT UNSIGNED | No | automatic | Primary | Key |
| `stay_id` | BIGINT UNSIGNED | No |  | → `stays` | Stay of the tenant, who keeps their own room or bed |
| `room_id` | BIGINT UNSIGNED | The temporary place is a bed |  | → `rooms` | Temporary whole room |
| `bed_id` | BIGINT UNSIGNED | The temporary place is a whole room |  | → `beds` | Temporary bed |
| `task_id` | BIGINT UNSIGNED | No |  | → `tasks` | Repair that causes it |
| `starts_on` | DATE | No |  |  | First day in the temporary place |
| `expected_return_on` | DATE | No |  |  | Expected return. It can be extended |
| `returned_on` | DATE | Not back yet |  |  | Day the tenant moved back, or was transferred |
| `live_stay_id` | BIGINT UNSIGNED | Already back | by MySQL | Unique | Filled in by MySQL. A stay has only one open temporary move |
| `live_room_id` | BIGINT UNSIGNED | Already back, or a bed | by MySQL | Unique | Filled in by MySQL. Only one tenant can use a temporary room |
| `live_bed_id` | BIGINT UNSIGNED | Already back, or a whole room | by MySQL | Unique | Filled in by MySQL. Only one tenant can use a temporary bed |
| `created_at` | DATETIME | No | now |  | When recorded |

- `chk_temporary_moves_room_or_bed`: `(room_id IS NULL) <> (bed_id IS NULL)`
- `chk_temporary_moves_dates`: `expected_return_on >= starts_on AND returned_on >= starts_on`

### Checklists and moving out

#### `checklist_items`

One thing that belongs in a room or bed space, such as a fan or key.

- **From:** tenancy.md: Room checklist
- **Lifecycle:** Removed from new checklists, never deleted
- **Daily login may:** Read, add, change

| Column | Type | May be empty | Default | Key | Meaning |
|---|---|---|---|---|---|
| `id` | BIGINT UNSIGNED | No | automatic | Primary | Key |
| `room_id` | BIGINT UNSIGNED | The item belongs to one bed |  | → `rooms` | Room |
| `bed_id` | BIGINT UNSIGNED | The item belongs to the whole room |  | → `beds` | Bed |
| `name` | VARCHAR(100) | No |  |  | Name, such as Cabinet |
| `removed_at` | DATETIME | Still on the list |  |  | When an admin took it off the list |
| `created_at` | DATETIME | No | now |  | When added |
| `updated_at` | DATETIME | No | now |  | Last change |

- `chk_checklist_items_room_or_bed`: `(room_id IS NULL) <> (bed_id IS NULL)`

#### `checklists`

One filled-in room checklist.

- **From:** tenancy.md: Room checklist
- **Lifecycle:** Kept. The signed copy is erased after 10 years
- **Daily login may:** Read, add, change `signed_file_id`

| Column | Type | May be empty | Default | Key | Meaning |
|---|---|---|---|---|---|
| `id` | BIGINT UNSIGNED | No | automatic | Primary | Key |
| `stay_id` | BIGINT UNSIGNED | It is for a temporary move |  | → `stays` | Stay |
| `temporary_move_id` | BIGINT UNSIGNED | It is for the tenant's own room or bed |  | → `temporary_moves` | Temporary move (Temporary move) |
| `kind` | ENUM: move_in, move_out | No |  |  | Filled in when arriving or when leaving |
| `checked_on` | DATE | No |  |  | Date of the check. At move-out, it proves the day the tenant left (Moving out) |
| `signed_file_id` | BIGINT UNSIGNED | A daily guest does not sign, or not uploaded yet |  | Unique, → `files` | Photo of the signed checklist |
| `created_at` | DATETIME | No | now |  | When recorded |

- `chk_checklists_stay_or_move`: `(stay_id IS NULL) <> (temporary_move_id IS NULL)`
- `uq_checklists_kind_move`: unique `(kind, temporary_move_id)`
- `uq_checklists_kind_stay`: unique `(kind, stay_id)`

#### `checklist_results`

The condition of one item on one checklist.

- **From:** tenancy.md: Room checklist
- **Lifecycle:** Never changed
- **Daily login may:** Read, add

| Column | Type | May be empty | Default | Key | Meaning |
|---|---|---|---|---|---|
| `checklist_id` | BIGINT UNSIGNED | No |  | Primary, → `checklists` | Checklist |
| `checklist_item_id` | BIGINT UNSIGNED | No |  | Primary, → `checklist_items` | Item |
| `item_condition` | ENUM: good, damaged, missing | No |  |  | Condition |
| `photo_file_id` | BIGINT UNSIGNED | The item is good |  | Unique, → `files` | Photo of anything that is not good |
| `note` | VARCHAR(255) | Optional |  |  | Details |
| `created_at` | DATETIME | No | now |  | When recorded |

- `chk_checklist_results_photo`: `item_condition = 'good' OR photo_file_id IS NOT NULL`

#### `tenant_requests`

One request from the portal to renew a contract or move out. Repair requests are in `tasks`.

- **From:** tenancy.md: Requests
- **Lifecycle:** Kept
- **Daily login may:** Read, add, change `closed_at`, `result` and `answer`

| Column | Type | May be empty | Default | Key | Meaning |
|---|---|---|---|---|---|
| `id` | BIGINT UNSIGNED | No | automatic | Primary | Key |
| `tenancy_id` | BIGINT UNSIGNED | No |  | → `tenancies` | Tenancy |
| `kind` | ENUM: renewal, move_out | No |  |  | Renew contract or move out |
| `contract_months` | SMALLINT UNSIGNED | A move-out request |  |  | Length the tenant chose |
| `move_out_on` | DATE | A renewal request |  |  | Date the tenant chose |
| `closed_at` | DATETIME | Waiting for staff |  |  | When it was finished |
| `result` | ENUM: done, refused, cancelled_by_tenant | Waiting for staff |  |  | What happened |
| `answer` | VARCHAR(1000) | Optional |  |  | What staff told the tenant |
| `created_at` | DATETIME | No | now |  | When sent. A 30 days' notice counts from this day |

- `chk_tenant_requests_details`: `(kind = 'renewal') = (contract_months IS NOT NULL) AND (kind = 'move_out') = (move_out_on IS NOT NULL)`
- `chk_tenant_requests_months`: `contract_months >= 1`
- `chk_tenant_requests_closed`: `(closed_at IS NULL) = (result IS NULL)`

#### `move_out_reasons`

One reason for moving out, and what it causes.

- **From:** tenancy.md: Moving out
- **Lifecycle:** Fixed list, added by a migration
- **Daily login may:** Read

| Column | Type | May be empty | Default | Key | Meaning |
|---|---|---|---|---|---|
| `id` | BIGINT UNSIGNED | No | automatic | Primary | Key |
| `code` | VARCHAR(40) | No |  | Unique | Name used in the code |
| `name` | VARCHAR(100) | No |  | Unique | Name shown on the screen |
| `needs_approval` | TINYINT(1) | No | 0 |  | Needs Tenancy approval first |
| `is_admin_only` | TINYINT(1) | No | 0 |  | Only an admin can record or request it |
| `is_warned_on_return` | TINYINT(1) | No | 0 |  | DAMS warns staff if the person returns |
| `created_at` | DATETIME | No | now |  | When added |

#### `move_outs`

One planned or finished move-out. The day the tenant really left is in `stays`.

- **From:** tenancy.md: Moving out
- **Lifecycle:** Kept. It can be cancelled before it happens
- **Daily login may:** Read, add, change

| Column | Type | May be empty | Default | Key | Meaning |
|---|---|---|---|---|---|
| `id` | BIGINT UNSIGNED | No | automatic | Primary | Key |
| `tenancy_id` | BIGINT UNSIGNED | No |  | → `tenancies` | Tenancy that ends |
| `move_out_reason_id` | BIGINT UNSIGNED | No |  | → `move_out_reasons` | Reason |
| `tenant_request_id` | BIGINT UNSIGNED | Not asked through the portal |  | Unique, → `tenant_requests` | Portal request, which has the date of the notice |
| `notice_on` | DATE | The portal request has the date, or no notice is needed |  |  | Date of a notice given to or by staff |
| `planned_on` | DATE | No |  |  | Planned move-out date |
| `explanation` | VARCHAR(1000) | The reason is enough |  |  | Details |
| `legal_ground` | ENUM: owner_needs_it, ordered_repairs, contract_expired | Not ended by the owner, or not a covered room |  |  | Legal reason, when the owner ends the stay in a covered room (Ended by owner) |
| `last_contact_on` | DATE | Not abandoned |  |  | Last day anyone saw or reached the tenant (Abandoned) |
| `belongings_witness_name` | VARCHAR(150) | No belongings were listed |  |  | Second person who listed and photographed the belongings (Abandoned) |
| `approval_request_id` | BIGINT UNSIGNED | This reason needs no approval |  | Unique, → `approval_requests` | Tenancy approval |
| `danger_decision` | ENUM: dangerous, not_dangerous | Not a dangerous room, or not reviewed yet |  |  | What an admin decided afterwards (Room is dangerous) |
| `danger_reason` | VARCHAR(1000) | Not reviewed yet |  |  | Why |
| `danger_decided_by_user_id` | BIGINT UNSIGNED | Not reviewed yet |  | → `users` | Admin who decided |
| `cancelled_at` | DATETIME | Not cancelled |  |  | When it was cancelled, or its request was refused |
| `live_tenancy_id` | BIGINT UNSIGNED | Cancelled | by MySQL | Unique | Filled in by MySQL. A tenancy has only one open move-out |
| `created_at` | DATETIME | No | now |  | When recorded |
| `updated_at` | DATETIME | No | now |  | Last change |

- `chk_move_outs_one_notice`: `tenant_request_id IS NULL OR notice_on IS NULL`
- `chk_move_outs_danger`: `(danger_decision IS NULL) = (danger_reason IS NULL) AND (danger_decision IS NULL) = (danger_decided_by_user_id IS NULL)`

#### `move_out_files`

One document or photo of a move-out.

- **From:** tenancy.md: Moving out
- **Lifecycle:** Kept. The file itself is erased after 10 years
- **Daily login may:** Read, add

| Column | Type | May be empty | Default | Key | Meaning |
|---|---|---|---|---|---|
| `id` | BIGINT UNSIGNED | No | automatic | Primary | Key |
| `move_out_id` | BIGINT UNSIGNED | No |  | → `move_outs` | Move-out |
| `file_id` | BIGINT UNSIGNED | No |  | Unique, → `files` | File |
| `kind` | ENUM: court_document, death_document, heir_proof, belongings, danger_photo, signed_paper | No |  |  | What it shows |
| `description` | VARCHAR(255) | The kind is enough |  |  | Such as the belongings in the photo |
| `created_at` | DATETIME | No | now |  | When uploaded |

## Normalization audit

| Table | Other candidate keys | What the columns depend on | Result |
|---|---|---|---|
| `tenants` | `person_id` | The tenant record. Name, phone, sex and ID are in `people` | BCNF |
| `guardians` | `tenant_id` + `person_id` | The relationship between the two | BCNF |
| `tenancies` | None. A person can return, or rent several rooms | The rental | 3NF |
| `stays` | None | The time in one place. The tenant is not here, because the tenancy decides it | 3NF |
| `contracts` | None | The contract | 3NF |
| `stay_rates` | None. A cancelled rate may have the same date | The rate from that date | 3NF |
| `occupants` | `stay_id` + `person_id` + `moved_in_on` | The time that person lived there | BCNF |
| `main_tenant_changes` | None that is always filled in | The handover. The room and old tenant come from the occupant's stay | 3NF |
| `stay_voids` | `approval_request_id` | The request | BCNF |
| `temporary_moves` | None | The move | 3NF |
| `checklist_items` | None | The item | 3NF |
| `checklists` | None that is always filled in | The filled-in checklist | 3NF |
| `checklist_results` | Key is `checklist_id` + `checklist_item_id` | Both: one item on one checklist | BCNF |
| `move_out_reasons` | `code`, `name` | The reason | BCNF |
| `move_outs` | None | The move-out. Whether it needs approval is not here, because the reason decides it | 3NF |
| `move_out_files` | `file_id` | The file | BCNF |
| `contact_attempts` | None | The attempt | 3NF |
| `admin_exceptions` | None | The decision | 3NF |
| `tenant_requests` | None | The request | 3NF |

**Problems the splits prevent**

| Split | Without it |
|---|---|
| `tenancies` from `stays` | A transfer would copy the deposit and billing dates to a second row, and one could be changed alone |
| `stay_rates` from `stays` | A rent increase would erase the old rent, and old bills could not be explained |
| `checklist_results` from `checklists` | Every item would need its own column, and adding a cabinet would change the table |
| `move_out_reasons` from `move_outs` | "Evicted" could warn staff for one tenant and not for another |
| `occupants` from `stays` | A room with three occupants would need three groups of columns |

**Columns that look like repeats, but are not**

| Column | Reason |
|---|---|
| `contracts.rent_amount` and `stay_rates.amount` | The first is what the paper says. The second is what is charged, and it changes after a transfer |
| `contracts.deposit_amount` | What was agreed. What the deposit really holds is calculated in Money |
| `stays.planned_end_on` and `ended_on` | Paid until, and really left |
| `move_outs.planned_on` and `stays.ended_on` | The plan, and what happened |
| `stay_voids.correct_...` | What the admin approved. The new stay may change later |
| The columns that start with `live_` | Filled in by MySQL, to allow one open row |

## Rule map

| Heading | Rule | Kept by |
|---|---|---|
| **Background**, **Users**, **Terms**, **Using this document**, **Scope** | Explanations and limits | No table |
| **Approval areas** | Who approves what | Foundation: `approval_types` |
| **Rules for the whole system** | Nothing is deleted | Login: no delete right |
| | Staff never act on their own tenant record | Code, comparing `person_id` |
| **How the three modules work together**, **A monthly tenant**, **A daily guest** | The steps from registering to closing | `tenants`, `reservations`, `tenancies`, `stays`, `move_outs` |
| **Module 1: Tenants**, **Who has a tenant record** | One permanent record per person | MySQL: `uq_tenants_person_id` |
| | Occupants and guardians are not tenants | Their own tables, pointing to `people` |
| **Information collected** | What is asked, and when | Code; the columns can be empty until then |
| | Privacy consent, with date and version | Foundation: `consents` |
| **Registering a tenant** | Looks for similar people | Code, searching `people` and `users.email` |
| | "Different person" with a warning needs an admin | `admin_exceptions` |
| | An extra record is archived and linked | MySQL: `chk_tenants_duplicate` |
| **Statuses** | Worked out by DAMS | Calculated. Tested with six tenants |
| **Valid ID** | Type and last 4 digits | Foundation: `people`; MySQL: `chk_people_id_complete` |
| | No ID: only an admin can allow it | `admin_exceptions` |
| | The photo is erased; an admin can pause it | The removal login; MySQL: `chk_tenants_pause` |
| **Tenants under 18** | Guardian, their ID and emails | `guardians`; Code |
| | The guardian signs | `contracts.is_signed_by_guardian` |
| | Refunds may go to the guardian | `refunds.received_by_person_id` |
| **Warnings about past stays** | Past eviction, or unpaid balance | Calculated from `move_out_reasons.is_warned_on_return` and the bills |
| | An admin decides, with a reason | `admin_exceptions` |
| **Balances that are never paid** | From 90 days, with attempts and approval | `uncollectible_marks`, `contact_attempts`; Code |
| **Which staff can see a tenant** | Registered, reserved or stayed in their buildings | `tenants.registered_building_id`, `reservations`, `stays`; Code |
| **Functions: Tenants** | Who may do what | Code |
| **Module 2: Room Assignments** | One active stay at a time, except several whole rooms | Lock: the `tenants` row; Code |
| | One current tenant in a bed or whole room | MySQL: `uq_stays_live_bed_id`, `uq_stays_live_room_id` |
| **Moving in** | Every step is complete before the stay starts | One transaction; Lock: the `rooms` row |
| | A reservation becomes a stay once | MySQL: `uq_stays_live_reservation_id` |
| | Entered once as opening records | `tenancies.is_opening_record` |
| **Room checklist** | Good, Damaged or Missing, with a photo | MySQL: `chk_checklist_results_photo` |
| | One checklist in and one out | MySQL: `uq_checklists_kind_stay`, `uq_checklists_kind_move` |
| | Only new damage is charged | Code compares the two checklists |
| **Contracts** | Exact end date; minimum length | MySQL: `chk_contracts_dates`; Code, with `settings` |
| | Continues month-to-month if nobody acts | Calculated: no contract covers today |
| | Overdue bills or a high increase: an admin decides | `admin_exceptions`, with the allowed amount |
| | The tenant adds to the deposit at renewal | `contracts.deposit_amount` compared with what the deposit holds |
| **Transfers** | Reason and signed slip | MySQL: `chk_stays_transfer`; Code |
| | Two tenants swap in one step | One transaction: both stays end, then both start |
| | Difference for the days left | Code, from `stay_rates` and `bills` |
| | Caused by the owner: nothing extra | `stays.is_owner_caused` |
| **Temporary move** | The own place stays theirs | The stay does not change |
| | One tenant per temporary place | MySQL: `uq_temporary_moves_live_room_id`, `uq_temporary_moves_live_bed_id`, `uq_temporary_moves_live_stay_id` |
| | Linked to the repair | `temporary_moves.task_id` |
| **Moving out** | The reason decides approval and warning | `move_out_reasons` |
| | One open move-out for each tenancy | MySQL: `uq_move_outs_live_tenancy_id` |
| | DAMS checks the dates and the notice | Code; `notice_on`, or the date of the portal request; MySQL: `chk_move_outs_one_notice` |
| | Past dates need an admin, a reason and a photo | `admin_exceptions`, `move_out_files` |
| | Can be cancelled until someone pays for the place | Lock: the `rooms` row; Code |
| **Room is dangerous** | An admin decides afterwards | MySQL: `chk_move_outs_danger` |
| **Ended by owner** | Notice; not during a fixed contract | Code, reading `contracts` |
| | Legal reason in a covered room | `move_outs.legal_ground`; Code requires it |
| **Evicted** | Not sent without the court document | Code; `move_out_files` |
| **Abandoned** | 30 days, unpaid rent, 3 attempts, final notice | `last_contact_on`, `contact_attempts.is_final_notice`; Code |
| | Two people list the belongings | `move_out_files`, `belongings_witness_name` |
| **Deceased** | Deposit only to a proven heir | `move_out_files`, `refunds.received_by_person_id`; Code |
| **Changing the main tenant** | Approval before the contract ends | `main_tenant_changes.approval_request_id`; Code |
| | New record, contract, deposit and billing dates | A new row in `tenancies` |
| | Occupants come and go | MySQL: `chk_occupants_dates` |
| **Daily guests who overstay** | Paid until, and extended | `stays.planned_end_on`; MySQL: `chk_stays_planned_end` |
| **Fixing mistakes** | Voided, and replaced at the same moment | `stay_voids`; MySQL: `chk_stay_voids_complete`; one transaction |
| **Functions: Room Assignments** | Who may do what | Code |
| **Module 3: Tenant Portal**, **Pages** | What tenants see | Code; only their own rows |
| **Access by status** | Open, view only or closed | Calculated from the status, `closed_at` and `portal_closed_at` |
| **Requests** | A request changes nothing by itself | `tenant_requests`; Code |
| | Repair requests | `tasks`, in Maintenance |
| | Renewal length, or move-out date | MySQL: `chk_tenant_requests_details` |
| **Paying** | Proofs, confirming, accounts | `payment_proofs`, `payments` and `payment_accounts`, in Money |
| **Profile changes** | What tenants can change; every change is logged | Code; `activity_log` |
| **Functions: Tenant Portal** | Not invited, Invited, Active, View only, Closed | Calculated from `users` and `user_tokens` |
| **Shared information**, **Starter role access** | Starter roles | Foundation: `role_permissions` |
| **Default values** | Values that can be changed | Foundation: `settings` |
| **Worked examples**, **Why these rules were chosen**, **Connections with other modules** | Examples and reasons | The same tables |
