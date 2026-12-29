# Properties & Rooms Tables in Detail

The 13 tables of the Properties & Rooms module. The rules come from [properties-and-rooms.md](properties-and-rooms.md). The table list, the design rules and how to read this document are in [database.md](database.md).

## Choices to know about

1. **A new place waits in its own table.** A requested room is saved in `rooms` with the status "requested". It becomes "active" when the request is approved, so nothing has to be typed twice.
2. **The status is saved, although the requests also show it.** Without it, MySQL could not stop two active rooms from having the same number. The status changes in the same transaction as the approval.
3. **A room keeps its building as well as its floor.** Room numbers are unique in a building, and MySQL can check that only if the building is in the same table. MySQL also refuses a room whose building is not the building of its floor, so the two can never disagree.
4. **A bed's special price is a row in `rates` with a bed.** Without one, the bed follows its room's price.
5. **The number of people in an owner's or staff room belongs to the period** in which the room is not for rent. It ends when the period ends.
6. **Two bookings cannot overlap,** but MySQL has no constraint for dates that overlap. DAMS locks the room's row first, then checks, then saves. Four people booking one bed at the same moment were tested, and one got it.

## Relationships

The label is the column that makes the link. A line with a circle on the first side means "may have none". Links to `approval_requests` and `files`, and links to `users` that only show who did something, are left out here. They are in the dictionary.

**Places**

```mermaid
erDiagram
  properties ||--o{ buildings : "property"
  buildings ||--o{ floors : "building"
  floors ||--o{ rooms : "floor"
  room_types ||--o{ rooms : "room type"
  rooms ||--o{ beds : "room"
  rooms ||--o{ room_changes : "room"
  room_types |o--o{ room_changes : "new room type"
  properties |o--o{ archive_request_items : "property"
  buildings |o--o{ archive_request_items : "building"
  floors |o--o{ archive_request_items : "floor"
  rooms |o--o{ archive_request_items : "room"
  beds |o--o{ archive_request_items : "bed"
```

**Prices, availability and reservations**

```mermaid
erDiagram
  rooms |o--o{ rates : "room"
  beds |o--o{ rates : "bed"
  rooms |o--o{ unavailable_periods : "room"
  beds |o--o{ unavailable_periods : "bed"
  unavailable_periods ||--o{ nonpaying_headcounts : "unavailable period"
  tenants ||--o{ reservations : "tenant"
  rooms |o--o{ reservations : "room"
  beds |o--o{ reservations : "bed"
  refund_rules ||--o{ reservations : "refund rule"
```

## Data dictionary

### Places

#### `properties`

One property, such as Sunrise Dormitory.

- **From:** properties-and-rooms.md: Structure
- **Lifecycle:** Archived, never deleted
- **Daily login may:** Read, add, change

| Column | Type | May be empty | Default | Key | Meaning |
|---|---|---|---|---|---|
| `id` | BIGINT UNSIGNED | No | automatic | Primary | Key |
| `name` | VARCHAR(150) | No |  |  | Name, printed on bills and receipts |
| `address` | VARCHAR(255) | No |  |  | Address, printed on bills and receipts |
| `status` | ENUM: requested, active, archived, not_added | No | requested |  | Waiting for approval, in use, archived, or not approved (Functions) |
| `approval_request_id` | BIGINT UNSIGNED | No |  | → `approval_requests` | Request that added it (Functions) |
| `live_name` | VARCHAR(150) | Not in use | by MySQL | Unique | Filled in by MySQL. Two properties in use cannot have the same name |
| `created_at` | DATETIME | No | now |  | When requested |
| `updated_at` | DATETIME | No | now |  | Last change |

#### `buildings`

One building of a property.

- **From:** properties-and-rooms.md: Structure
- **Lifecycle:** Archived, never deleted
- **Daily login may:** Read, add, change

| Column | Type | May be empty | Default | Key | Meaning |
|---|---|---|---|---|---|
| `id` | BIGINT UNSIGNED | No | automatic | Primary | Key |
| `property_id` | BIGINT UNSIGNED | No |  | → `properties` | Property it belongs to |
| `name` | VARCHAR(100) | No |  |  | Name, such as Building A |
| `address` | VARCHAR(255) | Same as the property's address |  |  | Its own address (Functions) |
| `meter_reading_day` | TINYINT UNSIGNED | Listed under Finish setup until an admin fills it in |  |  | Day of the month on which the meters are read (foundation.md: Settings list) |
| `status` | ENUM: requested, active, archived, not_added | No | requested |  | Waiting for approval, in use, archived, or not approved (Functions) |
| `approval_request_id` | BIGINT UNSIGNED | No |  | → `approval_requests` | Request that added it (Functions) |
| `live_name` | VARCHAR(100) | Not in use | by MySQL |  | Filled in by MySQL. Two buildings in use in one property cannot have the same name |
| `created_at` | DATETIME | No | now |  | When requested |
| `updated_at` | DATETIME | No | now |  | Last change |

- `chk_buildings_reading_day`: `meter_reading_day BETWEEN 1 AND 28`
- `uq_buildings_live_name_property`: unique `(live_name, property_id)`

#### `floors`

One floor of a building.

- **From:** properties-and-rooms.md: Structure
- **Lifecycle:** Archived, never deleted
- **Daily login may:** Read, add, change

| Column | Type | May be empty | Default | Key | Meaning |
|---|---|---|---|---|---|
| `id` | BIGINT UNSIGNED | No | automatic | Primary | Key |
| `building_id` | BIGINT UNSIGNED | No |  | → `buildings` | Building it belongs to |
| `name` | VARCHAR(60) | No |  |  | Name, such as Ground floor |
| `status` | ENUM: requested, active, archived, not_added | No | requested |  | Waiting for approval, in use, archived, or not approved (Functions) |
| `approval_request_id` | BIGINT UNSIGNED | No |  | → `approval_requests` | Request that added it. The first floor uses its building's request (Functions) |
| `live_name` | VARCHAR(60) | Not in use | by MySQL |  | Filled in by MySQL. Two floors in use in one building cannot have the same name |
| `created_at` | DATETIME | No | now |  | When requested |
| `updated_at` | DATETIME | No | now |  | Last change |

- `uq_floors_building_floor`: unique `(building_id, id)`
- `uq_floors_live_name_building`: unique `(live_name, building_id)`

#### `room_types`

One room type, such as Studio or Bed space.

- **From:** properties-and-rooms.md: Room types
- **Lifecycle:** Deactivated, never deleted
- **Daily login may:** Read, add, change `name`, `default_capacity` and `deactivated_at`

| Column | Type | May be empty | Default | Key | Meaning |
|---|---|---|---|---|---|
| `id` | BIGINT UNSIGNED | No | automatic | Primary | Key |
| `name` | VARCHAR(60) | No |  | Unique | Name |
| `rental_mode` | ENUM: room, bed | No |  |  | Rent by room or rent by bed. It never changes, because existing rooms depend on it (Rental modes) |
| `default_capacity` | SMALLINT UNSIGNED | No |  |  | Capacity filled in for a new room |
| `deactivated_at` | DATETIME | Still offered |  |  | When an admin stopped offering it |
| `created_at` | DATETIME | No | now |  | When added |

- `chk_room_types_capacity`: `default_capacity >= 1`

#### `rooms`

One room.

- **From:** properties-and-rooms.md: Room information
- **Lifecycle:** Archived, never deleted
- **Daily login may:** Read, add, change

| Column | Type | May be empty | Default | Key | Meaning |
|---|---|---|---|---|---|
| `id` | BIGINT UNSIGNED | No | automatic | Primary | Key |
| `building_id` | BIGINT UNSIGNED | No |  | → `floors` | Building it is in. Always the same as its floor's building |
| `floor_id` | BIGINT UNSIGNED | No |  | → `floors` | Floor it is on |
| `room_number` | VARCHAR(20) | No |  |  | Room number or name, such as 201 |
| `room_type_id` | BIGINT UNSIGNED | No |  | → `room_types` | Room type, which decides the rental mode |
| `capacity` | SMALLINT UNSIGNED | Rented by bed, so its capacity is its number of beds |  |  | Most people allowed in a whole room |
| `sex_setting` | ENUM: male_only, female_only, mixed | No |  |  | Who may stay |
| `stay_setting` | ENUM: monthly, daily, both | Rented by room, which is always monthly |  |  | Kind of stays a bed room allows |
| `is_rent_controlled` | TINYINT(1) | No | 0 |  | Covered by the Rent Control Act |
| `status` | ENUM: requested, active, archived, not_added | No | requested |  | Waiting for approval, in use, archived, or not approved (Functions) |
| `approval_request_id` | BIGINT UNSIGNED | No |  | → `approval_requests` | Request that added it (Adding a room) |
| `live_room_number` | VARCHAR(20) | Not in use | by MySQL |  | Filled in by MySQL. A number is used once among the active rooms of a building (Structure) |
| `created_at` | DATETIME | No | now |  | When requested |
| `updated_at` | DATETIME | No | now |  | Last change |

- `chk_rooms_capacity`: `capacity >= 1`
- `chk_rooms_rental_mode`: `(capacity IS NULL) = (stay_setting IS NOT NULL)`
- `chk_rooms_bed_room_not_mixed`: `stay_setting IS NULL OR sex_setting <> 'mixed'`
- `uq_rooms_live_number_building`: unique `(live_room_number, building_id)`
- `fk_rooms_floors`: `(building_id, floor_id)` together must exist in `floors`

#### `beds`

One bed in a room that is rented by bed.

- **From:** properties-and-rooms.md: Structure
- **Lifecycle:** Archived, never deleted
- **Daily login may:** Read, add, change

| Column | Type | May be empty | Default | Key | Meaning |
|---|---|---|---|---|---|
| `id` | BIGINT UNSIGNED | No | automatic | Primary | Key |
| `room_id` | BIGINT UNSIGNED | No |  | → `rooms` | Room it is in |
| `label` | VARCHAR(20) | No |  |  | Label, such as Bed A |
| `status` | ENUM: requested, active, archived, not_added | No | requested |  | Waiting for approval, in use, archived, or not approved (Functions) |
| `approval_request_id` | BIGINT UNSIGNED | No |  | → `approval_requests` | Request that added it (Adding a room) |
| `live_label` | VARCHAR(20) | Not in use | by MySQL |  | Filled in by MySQL. A label is used once among the active beds of a room |
| `created_at` | DATETIME | No | now |  | When requested |
| `updated_at` | DATETIME | No | now |  | Last change |

- `uq_beds_live_label_room`: unique `(live_label, room_id)`

#### `room_changes`

One requested change to a room's type, capacity, sex setting or Rent Control answer. After approval, DAMS changes the room.

- **From:** properties-and-rooms.md: Functions
- **Lifecycle:** Never changed
- **Daily login may:** Read, add

| Column | Type | May be empty | Default | Key | Meaning |
|---|---|---|---|---|---|
| `id` | BIGINT UNSIGNED | No | automatic | Primary | Key |
| `approval_request_id` | BIGINT UNSIGNED | No |  | Unique, → `approval_requests` | Request, with its reason and result |
| `room_id` | BIGINT UNSIGNED | No |  | → `rooms` | Room to change |
| `new_room_type_id` | BIGINT UNSIGNED | This does not change |  | → `room_types` | New room type |
| `new_capacity` | SMALLINT UNSIGNED | This does not change |  |  | New capacity of a whole room |
| `new_stay_setting` | ENUM: monthly, daily, both | The room does not become a bed room |  |  | Stay setting, when the room changes to rent by bed |
| `new_sex_setting` | ENUM: male_only, female_only, mixed | This does not change |  |  | New answer to who may stay |
| `new_is_rent_controlled` | TINYINT(1) | This does not change |  |  | New Rent Control answer |
| `created_at` | DATETIME | No | now |  | When requested |

- `chk_room_changes_something`: `COALESCE(new_room_type_id, new_capacity, new_stay_setting, new_sex_setting, new_is_rent_controlled) IS NOT NULL`
- `chk_room_changes_capacity`: `new_capacity >= 1`

#### `archive_request_items`

One property, building, floor, room or bed in one request to archive or restore.

- **From:** properties-and-rooms.md: Archiving and restoring
- **Lifecycle:** Never changed
- **Daily login may:** Read, add

| Column | Type | May be empty | Default | Key | Meaning |
|---|---|---|---|---|---|
| `id` | BIGINT UNSIGNED | No | automatic | Primary | Key |
| `approval_request_id` | BIGINT UNSIGNED | No |  | → `approval_requests` | Request to archive or restore |
| `property_id` | BIGINT UNSIGNED | The row is about something else |  | → `properties` | Property |
| `building_id` | BIGINT UNSIGNED | The row is about something else |  | → `buildings` | Building |
| `floor_id` | BIGINT UNSIGNED | The row is about something else |  | → `floors` | Floor |
| `room_id` | BIGINT UNSIGNED | The row is about something else |  | → `rooms` | Room |
| `bed_id` | BIGINT UNSIGNED | The row is about something else |  | → `beds` | Bed |
| `created_at` | DATETIME | No | now |  | When requested |

- `chk_archive_request_items_one_thing`: `(property_id IS NOT NULL) + (building_id IS NOT NULL) + (floor_id IS NOT NULL) + (room_id IS NOT NULL) + (bed_id IS NOT NULL) = 1`

### Prices, availability and reservations

#### `rates`

One price of a room or a bed, from a date. The newest approved price that has started is the current one.

- **From:** properties-and-rooms.md: Changing a rate
- **Lifecycle:** Never changed. A new price is a new row
- **Daily login may:** Read, add

| Column | Type | May be empty | Default | Key | Meaning |
|---|---|---|---|---|---|
| `id` | BIGINT UNSIGNED | No | automatic | Primary | Key |
| `room_id` | BIGINT UNSIGNED | A special price of one bed |  | → `rooms` | Room, or every bed in a bed room |
| `bed_id` | BIGINT UNSIGNED | The price of the whole room, or of every bed in it |  | → `beds` | Bed with its own special price (Rental modes) |
| `rate_type` | ENUM: monthly, nightly | No |  |  | Per month or per night |
| `amount` | DECIMAL(12,2) | No |  |  | Price |
| `starts_on` | DATE | No |  |  | First day of the new price |
| `applies_to` | ENUM: new_tenants, everyone | No |  |  | New tenants only, or everyone from that date |
| `approval_request_id` | BIGINT UNSIGNED | No |  | → `approval_requests` | Request. One request can change several prices |
| `created_at` | DATETIME | No | now |  | When requested |

- `chk_rates_room_or_bed`: `(room_id IS NULL) <> (bed_id IS NULL)`
- `chk_rates_amount`: `amount > 0`

#### `unavailable_periods`

One period in which a room or bed is Under maintenance or Not available for rent.

- **From:** properties-and-rooms.md: Room status
- **Lifecycle:** Kept. Only its end can change
- **Daily login may:** Read, add, change `expected_end_on`, `ended_on` and `end_approval_request_id`

| Column | Type | May be empty | Default | Key | Meaning |
|---|---|---|---|---|---|
| `id` | BIGINT UNSIGNED | No | automatic | Primary | Key |
| `room_id` | BIGINT UNSIGNED | Only one bed is unavailable |  | → `rooms` | Whole room |
| `bed_id` | BIGINT UNSIGNED | The whole room is unavailable |  | → `beds` | One bed |
| `kind` | ENUM: under_maintenance, not_for_rent | No |  |  | Under maintenance, or Not available for rent |
| `purpose` | ENUM: owner_use, renovation, storage, staff_housing, other | Under maintenance |  |  | Why it is not for rent |
| `reason` | VARCHAR(1000) | The purpose already says it |  |  | Reason. Required for maintenance and for Other |
| `starts_on` | DATE | No |  |  | First day |
| `expected_end_on` | DATE | Not available for rent has no end date |  |  | Date the repair should be finished. It can be extended |
| `ended_on` | DATE | Still unavailable |  |  | Day an admin made it available again. DAMS never does this by itself |
| `approval_request_id` | BIGINT UNSIGNED | Under maintenance needs no approval |  | Unique, → `approval_requests` | Property approval to start |
| `end_approval_request_id` | BIGINT UNSIGNED | Still unavailable, or under maintenance |  | Unique, → `approval_requests` | Property approval to make it available again |
| `created_at` | DATETIME | No | now |  | When entered |

- `chk_unavailable_periods_room_or_bed`: `(room_id IS NULL) <> (bed_id IS NULL)`
- `chk_unavailable_periods_purpose`: `(kind = 'not_for_rent') = (purpose IS NOT NULL)`
- `chk_unavailable_periods_reason`: `(purpose IS NOT NULL AND purpose <> 'other') OR reason IS NOT NULL`
- `chk_unavailable_periods_approval`: `(kind = 'not_for_rent') = (approval_request_id IS NOT NULL)`
- `chk_unavailable_periods_end_date`: `(kind = 'under_maintenance') = (expected_end_on IS NOT NULL)`
- `chk_unavailable_periods_end_approval`: `end_approval_request_id IS NULL OR kind = 'not_for_rent'`
- `chk_unavailable_periods_dates`: `expected_end_on >= starts_on AND ended_on >= starts_on`

#### `nonpaying_headcounts`

The number of owner's family or live-in staff in a room or bed that is not for rent, from a date.

- **From:** properties-and-rooms.md: Room status
- **Lifecycle:** Never changed. A new number is a new row
- **Daily login may:** Read, add

| Column | Type | May be empty | Default | Key | Meaning |
|---|---|---|---|---|---|
| `id` | BIGINT UNSIGNED | No | automatic | Primary | Key |
| `unavailable_period_id` | BIGINT UNSIGNED | No |  | → `unavailable_periods` | Period of owner's use or staff housing |
| `starts_on` | DATE | No |  |  | First day with this number |
| `people_count` | SMALLINT UNSIGNED | No |  |  | People living there. Utilities counts their days, and the owner pays |
| `created_at` | DATETIME | No | now |  | When entered |

- `uq_nonpaying_headcounts_period_date`: unique `(unavailable_period_id, starts_on)`

#### `refund_rules`

One version of the refund rules. The newest approved version is the current one.

- **From:** properties-and-rooms.md: Cancellations and no-shows
- **Lifecycle:** Never changed. A change is a new version
- **Daily login may:** Read, add

| Column | Type | May be empty | Default | Key | Meaning |
|---|---|---|---|---|---|
| `id` | BIGINT UNSIGNED | No | automatic | Primary | Key |
| `daily_free_cancel_days` | SMALLINT UNSIGNED | No |  |  | Daily: days before check-in with a full refund |
| `daily_kept_nights` | SMALLINT UNSIGNED | No |  |  | Daily: nights the owner keeps after a late cancellation |
| `monthly_free_cancel_days` | SMALLINT UNSIGNED | No |  |  | Monthly: days before check-in with a full refund |
| `monthly_late_refund_percent` | DECIMAL(5,2) | No |  |  | Monthly: part of the first month's rent returned after a late cancellation |
| `approval_request_id` | BIGINT UNSIGNED | The rules that come with DAMS |  | Unique, → `approval_requests` | Financial approval |
| `created_at` | DATETIME | No | now |  | When entered |

- `chk_refund_rules_percent`: `monthly_late_refund_percent BETWEEN 0 AND 100`

#### `reservations`

One reservation of one room or bed.

- **From:** properties-and-rooms.md: Reservations
- **Lifecycle:** Changed until it starts or is cancelled, then kept
- **Daily login may:** Read, add, change

| Column | Type | May be empty | Default | Key | Meaning |
|---|---|---|---|---|---|
| `id` | BIGINT UNSIGNED | No | automatic | Primary | Key |
| `tenant_id` | BIGINT UNSIGNED | No |  | → `tenants` | Guest |
| `room_id` | BIGINT UNSIGNED | One bed is reserved |  | → `rooms` | Whole room |
| `bed_id` | BIGINT UNSIGNED | A whole room is reserved |  | → `beds` | Bed |
| `stay_type` | ENUM: monthly, daily | No |  |  | Monthly or daily stay |
| `starts_on` | DATE | No |  |  | Reserved date. Rent starts on this day (Cancellations and no-shows) |
| `ends_on` | DATE | A monthly stay has no end date here |  |  | Check-out date of a daily stay (Daily stays) |
| `rate_amount` | DECIMAL(12,2) | No |  |  | Snapshot: booked price per month or night. A later rate change does not affect it (Changing a rate) |
| `check_in_time` | TIME | No |  |  | Snapshot: check-in time when it was made. The cancellation days count back from it (Cancellations and no-shows) |
| `refund_rule_id` | BIGINT UNSIGNED | No |  | → `refund_rules` | Refund rules on that day (Making a reservation) |
| `pay_by` | DATETIME | No |  |  | End of the 24 hours, or check-in time if sooner (Making a reservation) |
| `cancelled_at` | DATETIME | Not cancelled |  |  | When it was cancelled (Cancellations and no-shows) |
| `cancel_reason` | ENUM: guest_cancelled, did_not_arrive, not_paid, lost_to_other_guest, owner_at_fault, dates_changed_late, entered_wrongly | Not cancelled |  |  | Why. It decides the refund (Cancellations and no-shows) |
| `cancel_note` | VARCHAR(1000) | Optional |  |  | Details |
| `created_at` | DATETIME | No | now |  | When reserved |
| `updated_at` | DATETIME | No | now |  | Last change |

- `chk_reservations_room_or_bed`: `(room_id IS NULL) <> (bed_id IS NULL)`
- `chk_reservations_daily_bed`: `stay_type = 'monthly' OR bed_id IS NOT NULL`
- `chk_reservations_end_date`: `(stay_type = 'daily') = (ends_on IS NOT NULL)`
- `chk_reservations_dates`: `ends_on > starts_on`
- `chk_reservations_rate`: `rate_amount > 0`
- `chk_reservations_cancelled`: `(cancelled_at IS NULL) = (cancel_reason IS NULL)`

## Normalization audit

| Table | Other candidate keys | What the columns depend on | Result |
|---|---|---|---|
| `properties`, `buildings` | None. Names repeat among archived ones | The place | 3NF |
| `floors` | `building_id` + `id`, only for the link from `rooms` | The floor | 3NF |
| `room_types` | `name` | The type | BCNF |
| `rooms` | None. Numbers repeat among archived rooms | The room, except `building_id`, which the floor also decides | 3NF without `building_id`. Kept on purpose, and a foreign key prevents disagreement |
| `beds` | None | The bed. Its floor and building are not here | 3NF |
| `room_changes` | `approval_request_id` | The request | BCNF |
| `rates` | None. A corrected request may use the same date | The price | 3NF |
| `unavailable_periods` | None | The period | 3NF |
| `nonpaying_headcounts` | `unavailable_period_id` + `starts_on` | The number from that date | BCNF |
| `archive_request_items` | None | The place in the request | 3NF |
| `refund_rules` | None. The first version has no request | The version | 3NF |
| `reservations` | None | The reservation | 3NF |

**Problems the splits prevent**

| Split | Without it |
|---|---|
| `room_types` from `rooms` | Two Studio rooms could have different rental modes |
| `beds` from `rooms` | A room would need columns such as bed 1, bed 2 and bed 3 |
| `rates` from `rooms` | A new price would erase the old one, and a future price would have no place |
| `refund_rules` from `reservations` | The same four numbers would be repeated on every reservation |
| `unavailable_periods` from `rooms` | Only the current period would be known, so the Occupancy report could not explain past empty nights |

**Columns that look like repeats, but are not**

| Column | Reason |
|---|---|
| `reservations.rate_amount` and `check_in_time` | Snapshots. A booked price and its cancellation deadline do not change |
| `room_changes.new_...` | What was asked. The room changes only after approval |
| `live_name`, `live_room_number`, `live_label` | Filled in by MySQL, to allow one active row |

## Rule map

| Heading | Rule | Kept by |
|---|---|---|
| **Background**, **Users**, **Terms**, **Using this document**, **Purpose**, **Scope** | Explanations and limits | No table |
| **Approval areas** | Who approves what | Foundation: `approval_types` |
| **Rules for the whole system** | Nothing is deleted | Login: no delete right |
| **Structure** | Property, building, floor, room, bed | Five tables linked by foreign keys |
| | Every building gets a "Ground floor"; levels are hidden while there is only one | Code |
| | Room number unique among active rooms of a building | MySQL: `uq_rooms_live_number_building` |
| | A room's building is its floor's building | MySQL: `fk_rooms_floors` |
| **Room information** | Rent Control answer for each room | `rooms.is_rent_controlled` |
| | Check the answer when the rate changes | Code |
| **Room types** | One rental mode; never deleted | `room_types`; Login: `rental_mode` cannot change |
| **Rental modes** | By room or by bed, never both | MySQL: `chk_rooms_rental_mode`; Code compares it with the type |
| | Whole rooms are monthly only | MySQL: `chk_reservations_daily_bed`, `chk_stays_daily_bed` |
| | Bed rooms are never mixed | MySQL: `chk_rooms_bed_room_not_mixed` |
| | A bed may have a special rate | MySQL: `chk_rates_room_or_bed` |
| **Room status** | Occupancy is worked out | Calculated from `stays` and `temporary_moves` |
| | Reason, end date and approval for each kind | MySQL: the `chk_unavailable_periods_` checks |
| | The room must be empty before Not available for rent | Lock: the `rooms` row; Code |
| | Affected reservations are handled first | Lock: the `rooms` row; Code |
| | A room held during a temporary move is not rented | Code; the stay stays open |
| | Number of people in owner's and staff rooms | `nonpaying_headcounts` |
| | DAMS never makes a room available by itself | Code; only an admin fills in `ended_on` |
| **Functions** | Who may do what | Code |
| | Move a room to another building only if never used | Lock: the `rooms` row; Code |
| | Room empty and no future reservations before a change | Lock: the `rooms` row; Code, checked again at approval |
| | Lower capacity not below the people living there | Lock: the `rooms` row; Code, counting `occupants` |
| **Main flows**, **Adding a room** | One request for the room, its beds and its prices | The same `approval_request_id` in `rooms`, `beds` and `rates` |
| **Changing a rate** | New tenants only, or everyone from a future date | `rates.applies_to` and `starts_on`; Code refuses past dates |
| | Special rates stay when the room's rate changes | Separate rows in `rates` |
| | Warning above the cap, or twice in a year | Code, reading `stay_rates` and `settings` |
| | When each tenant's new rent starts | Code adds a `stay_rates` row for each stay |
| **A broken bed** | Unsafe reports block new rentals | `unsafe_reports`, in Maintenance |
| **Renting a room again after owner's use** | Warning within one year | Code, reading `unavailable_periods.purpose` and `move_outs.legal_ground` |
| **Archiving and restoring** | One request covers everything inside | `archive_request_items` |
| | Blocked while something is open | Lock: the `rooms` rows; Code |
| | Restores only what the same request archived | `archive_request_items`; MySQL: `chk_archive_request_items_one_thing` |
| **Reservations**, **Making a reservation** | An exact bed or room | MySQL: `chk_reservations_room_or_bed` |
| | Free on those dates | Lock: the `rooms` row |
| | 24 hours to pay | `reservations.pay_by` |
| | The first cash or proof gets the bed; after a rejection, a new proof does not | Lock: the `rooms` row; Code, reading `payments` and `payment_proofs` |
| | Keeps the refund rules of that day | `reservations.refund_rule_id`; Login: `refund_rules` cannot change |
| **Cancellations and no-shows** | The owner can change the rules | `refund_rules`; MySQL: `chk_refund_rules_percent` |
| | Counted back from check-in time | `reservations.check_in_time` |
| | Every cancellation has a cause | MySQL: `chk_reservations_cancelled` |
| | Extra refunds need Financial approval | `credits`, in Money |
| | Late date change counts as a new reservation | `cancel_reason`; Code |
| **Daily stays** | Counted in nights | MySQL: `chk_reservations_end_date`, `chk_reservations_dates` |
| **Worked examples**, **Why these rules were chosen**, **Connections with other modules** | Examples and reasons | The same tables |
