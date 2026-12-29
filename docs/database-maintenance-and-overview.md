# Maintenance and Overview Tables in Detail

The 6 tables of the Maintenance module and the 1 table of the Overview modules. The rules come from [maintenance.md](maintenance.md) and [overview.md](overview.md). The table list, the design rules and how to read this document are in [database.md](database.md).

## Choices to know about

1. **A task's stage is its newest row in `task_updates`.** The full history stays, and nobody can change an old step.
2. **A longer or second hold is a step called "hold requested".** The task still counts as In progress until Management or an admin allows it.
3. **An unsafe report is separate from its task,** because finishing the task must not end the block.
4. **The Dashboard and the reports have no tables.** Everything they show is calculated. Only the Reviewed mark is saved.
5. **Admin Review reads the activity log.** `activity_types.needs_review` decides which entries appear. For missing cash counts and skipped receipt numbers, DAMS adds an entry by itself.

## Relationships

The label is the column that makes the link. A line with a circle on the first side means "may have none". Links to `approval_requests` and `files`, and links to `users` that only show who did something, are left out here. They are in the dictionary.

**Maintenance and Overview**

```mermaid
erDiagram
  buildings |o--o{ tasks : "building"
  rooms |o--o{ tasks : "room"
  beds |o--o{ tasks : "bed"
  users |o--o{ tasks : "worker user"
  tasks |o--o{ tasks : "earlier task"
  repeating_tasks |o--o{ tasks : "repeating task"
  tasks ||--o{ task_updates : "task"
  tasks |o--o{ task_visits : "task"
  rooms |o--o{ task_visits : "room"
  tasks ||--o{ task_photos : "task"
  tasks ||--o| unsafe_reports : "task"
  unavailable_periods |o--o{ unsafe_reports : "unavailable period"
  buildings |o--o{ repeating_tasks : "building"
  rooms |o--o{ repeating_tasks : "room"
  beds |o--o{ repeating_tasks : "bed"
  users |o--o{ repeating_tasks : "usual worker user"
  activity_log ||--o| admin_reviews : "activity log"
```

## Data dictionary

### Maintenance and Overview

#### `tasks`

One repair or cleaning job. Its stage is the newest row in `task_updates`.

- **From:** maintenance.md: Task information
- **Lifecycle:** Kept. A task that is not needed is cancelled
- **Daily login may:** Read, add, change

| Column | Type | May be empty | Default | Key | Meaning |
|---|---|---|---|---|---|
| `id` | BIGINT UNSIGNED | No | automatic | Primary | Key |
| `task_type` | ENUM: repair, cleaning | No |  |  | Repair or cleaning |
| `building_id` | BIGINT UNSIGNED | The place is a room or a bed |  | → `buildings` | Building, for a shared area |
| `shared_area` | VARCHAR(100) | The place is a room or a bed |  |  | Shared area, such as 2nd floor hallway |
| `room_id` | BIGINT UNSIGNED | The place is a bed or a shared area |  | → `rooms` | Room |
| `bed_id` | BIGINT UNSIGNED | The place is a room or a shared area |  | → `beds` | Bed |
| `description` | VARCHAR(1000) | No |  |  | Problem, or what to do |
| `urgency` | ENUM: normal, emergency | No | normal |  | Urgency (Urgency and target dates) |
| `target_on` | DATE | No |  |  | Target date. It starts again when the task is sent back or its urgency changes (Urgency and target dates) |
| `reported_by_user_id` | BIGINT UNSIGNED | DAMS made it |  | → `users` | Reporter |
| `told_by_name` | VARCHAR(150) | The reporter saw it. Blanked |  |  | Person who told the staff member (A normal repair) |
| `visit_times` | VARCHAR(255) | Not asked. Blanked |  |  | Preferred visit times |
| `may_enter` | TINYINT(1) | Not asked |  |  | Staff may enter while the tenant is out |
| `worker_user_id` | BIGINT UNSIGNED | Nobody has it yet |  | → `users` | Worker, the one person responsible |
| `repairman_name` | VARCHAR(150) | No outside repairman |  |  | Outside repairman (An outside repairman) |
| `repairman_shop` | VARCHAR(150) | No outside repairman, or no shop |  |  | Shop (An outside repairman) |
| `repairman_number` | VARCHAR(20) | No outside repairman |  |  | Contact number (An outside repairman) |
| `is_tenant_damage` | TINYINT(1) | No | 0 |  | Marked "Possible tenant damage" by the worker (Damage caused by a tenant) |
| `fixed_confirmed_at` | DATETIME | No answer, or not a repair |  |  | When the reporter answered Fixed (A normal repair) |
| `earlier_task_id` | BIGINT UNSIGNED | Not linked |  | → `tasks` | Earlier report of the same problem (A normal repair) |
| `cleaning_cause` | ENUM: move_out, check_out, transfer, temporary_move | Not an automatic cleaning |  |  | Why DAMS made it (Cleaning) |
| `repeating_task_id` | BIGINT UNSIGNED | Not a repeating task |  | → `repeating_tasks` | Schedule it came from (Repeating tasks) |
| `repeat_due_on` | DATE | Not a repeating task |  |  | Date on the schedule (Repeating tasks) |
| `created_at` | DATETIME | No | now |  | When reported |
| `updated_at` | DATETIME | No | now |  | Last change |

- `chk_tasks_one_place`: `(building_id IS NOT NULL) + (room_id IS NOT NULL) + (bed_id IS NOT NULL) = 1`
- `chk_tasks_shared_area`: `(building_id IS NULL) = (shared_area IS NULL)`
- `chk_tasks_cleaning_cause`: `cleaning_cause IS NULL OR task_type = 'cleaning'`
- `chk_tasks_repeating`: `(repeating_task_id IS NULL) = (repeat_due_on IS NULL)`
- `uq_tasks_due_repeating`: unique `(repeat_due_on, repeating_task_id)`

#### `task_updates`

One change in the progress of a task.

- **From:** maintenance.md: Stages
- **Lifecycle:** Never changed
- **Daily login may:** Read, add

| Column | Type | May be empty | Default | Key | Meaning |
|---|---|---|---|---|---|
| `id` | BIGINT UNSIGNED | No | automatic | Primary | Key |
| `task_id` | BIGINT UNSIGNED | No |  | → `tasks` | Task |
| `stage` | ENUM: reported, assigned, in_progress, hold_requested, on_hold, done, cancelled | No |  |  | New stage. "Hold requested" still counts as In progress until Management or an admin allows it |
| `changed_by_user_id` | BIGINT UNSIGNED | DAMS did it |  | → `users` | Who changed it. DAMS uses it for the "same person" mark (Functions) |
| `reason` | VARCHAR(1000) | This change needs no reason |  |  | Reason or note, such as why it was not fixed |
| `expected_on` | DATE | Not on hold, or waiting for an expense approval |  |  | Date the work should continue |
| `is_for_approval` | TINYINT(1) | No | 0 |  | On hold because an expense waits for approval. It does not count as the one hold (Urgency and target dates) |
| `created_at` | DATETIME | No | now |  | When changed |

- `chk_task_updates_hold`: `stage NOT IN ('hold_requested', 'on_hold') OR (reason IS NOT NULL AND (expected_on IS NOT NULL OR is_for_approval = 1))`
- `chk_task_updates_cancelled`: `stage <> 'cancelled' OR reason IS NOT NULL`

#### `task_visits`

One visit to an occupied room, planned or in an emergency.

- **From:** maintenance.md: Entering an occupied room
- **Lifecycle:** Kept
- **Daily login may:** Read, add, change

| Column | Type | May be empty | Default | Key | Meaning |
|---|---|---|---|---|---|
| `id` | BIGINT UNSIGNED | No | automatic | Primary | Key |
| `task_id` | BIGINT UNSIGNED | An inspection without a task |  | → `tasks` | Task, which shows the room |
| `room_id` | BIGINT UNSIGNED | The task shows the room |  | → `rooms` | Room to inspect |
| `kind` | ENUM: tenant_asked, owner_needs, emergency | No |  |  | Why staff enter |
| `planned_at` | DATETIME | An emergency |  |  | Planned time. At least 24 hours ahead when the owner needs it |
| `entered_at` | DATETIME | Not entered yet |  |  | When staff entered |
| `entered_by_user_id` | BIGINT UNSIGNED | Not entered yet |  | → `users` | Who entered |
| `reason` | VARCHAR(1000) | The task explains it |  |  | Why |
| `cancelled_at` | DATETIME | Not cancelled |  |  | When it was cancelled |
| `created_at` | DATETIME | No | now |  | When recorded |
| `updated_at` | DATETIME | No | now |  | Last change |

- `chk_task_visits_task_or_room`: `(task_id IS NULL) <> (room_id IS NULL)`
- `chk_task_visits_planned`: `kind = 'emergency' OR planned_at IS NOT NULL`
- `chk_task_visits_emergency`: `kind <> 'emergency' OR (entered_at IS NOT NULL AND reason IS NOT NULL)`
- `chk_task_visits_entered`: `(entered_at IS NULL) = (entered_by_user_id IS NULL)`
- `chk_task_visits_room_reason`: `room_id IS NULL OR reason IS NOT NULL`

#### `task_photos`

One photo of a task.

- **From:** maintenance.md: Task information
- **Lifecycle:** Kept. A photo sent by a tenant is erased with their details
- **Daily login may:** Read, add

| Column | Type | May be empty | Default | Key | Meaning |
|---|---|---|---|---|---|
| `id` | BIGINT UNSIGNED | No | automatic | Primary | Key |
| `task_id` | BIGINT UNSIGNED | No |  | → `tasks` | Task |
| `file_id` | BIGINT UNSIGNED | No |  | Unique, → `files` | Photo |
| `kind` | ENUM: problem, finished, tenant_damage | No |  |  | The problem, the finished work, or possible tenant damage |
| `created_at` | DATETIME | No | now |  | When uploaded |

#### `unsafe_reports`

One report that a room or bed is not safe to use. New rentals are blocked while it is open.

- **From:** maintenance.md: A bed or room that is not safe to use
- **Lifecycle:** Kept. Closed once by an admin
- **Daily login may:** Read, add, change `ended_at`, `ended_by_user_id`, `unavailable_period_id` and `safe_reason`

| Column | Type | May be empty | Default | Key | Meaning |
|---|---|---|---|---|---|
| `id` | BIGINT UNSIGNED | No | automatic | Primary | Key |
| `task_id` | BIGINT UNSIGNED | No |  | Unique, → `tasks` | Task, which shows the room or bed |
| `ended_at` | DATETIME | Still blocked |  |  | When an admin ended the block |
| `ended_by_user_id` | BIGINT UNSIGNED | Still blocked |  | → `users` | Admin who ended it |
| `unavailable_period_id` | BIGINT UNSIGNED | Still blocked, or confirmed safe |  | → `unavailable_periods` | Under maintenance period that replaced the block |
| `safe_reason` | VARCHAR(1000) | Still blocked, or marked Under maintenance |  |  | Why the admin says it is safe |
| `created_at` | DATETIME | No | now |  | When reported. Rent credit counts from this day |

- `chk_unsafe_reports_ended`: `(ended_at IS NULL) = (ended_by_user_id IS NULL) AND (unavailable_period_id IS NOT NULL) + (safe_reason IS NOT NULL) = (ended_at IS NOT NULL)`

#### `repeating_tasks`

One schedule that makes DAMS create the same task regularly.

- **From:** maintenance.md: Repeating tasks
- **Lifecycle:** Paused, never deleted
- **Daily login may:** Read, add, change

| Column | Type | May be empty | Default | Key | Meaning |
|---|---|---|---|---|---|
| `id` | BIGINT UNSIGNED | No | automatic | Primary | Key |
| `task_type` | ENUM: repair, cleaning | No |  |  | Repair or cleaning |
| `building_id` | BIGINT UNSIGNED | The place is a room or a bed |  | → `buildings` | Building, for a shared area |
| `shared_area` | VARCHAR(100) | The place is a room or a bed |  |  | Shared area, such as 2nd floor hallway |
| `room_id` | BIGINT UNSIGNED | The place is a bed or a shared area |  | → `rooms` | Room |
| `bed_id` | BIGINT UNSIGNED | The place is a room or a shared area |  | → `beds` | Bed |
| `description` | VARCHAR(1000) | No |  |  | What to do |
| `usual_worker_user_id` | BIGINT UNSIGNED | No usual worker |  | → `users` | Worker who gets each task |
| `every_count` | SMALLINT UNSIGNED | No |  |  | How often: every 1, 2 or more |
| `every_unit` | ENUM: day, week, month | No |  |  | Days, weeks or months |
| `starts_on` | DATE | No |  |  | Date of the first task. The later dates count from it |
| `paused_at` | DATETIME | Running |  |  | When it was paused |
| `created_at` | DATETIME | No | now |  | When set up |
| `updated_at` | DATETIME | No | now |  | Last change |

- `chk_repeating_tasks_one_place`: `(building_id IS NOT NULL) + (room_id IS NOT NULL) + (bed_id IS NOT NULL) = 1`
- `chk_repeating_tasks_shared_area`: `(building_id IS NULL) = (shared_area IS NULL)`
- `chk_repeating_tasks_every`: `every_count >= 1`

#### `admin_reviews`

One Admin Review item that an admin marked Reviewed.

- **From:** overview.md: Admin Review
- **Lifecycle:** Never changed
- **Daily login may:** Read, add

| Column | Type | May be empty | Default | Key | Meaning |
|---|---|---|---|---|---|
| `id` | BIGINT UNSIGNED | No | automatic | Primary | Key |
| `activity_log_id` | BIGINT UNSIGNED | No |  | Unique, → `activity_log` | Log entry that was reviewed |
| `reviewed_by_user_id` | BIGINT UNSIGNED | No |  | → `users` | Admin who reviewed it |
| `note` | VARCHAR(1000) | Optional |  |  | Note |
| `created_at` | DATETIME | No | now |  | When reviewed |

## Normalization audit

| Table | Other candidate keys | What the columns depend on | Result |
|---|---|---|---|
| `tasks` | None that is always filled in | The job. Stage, Late and total cost are calculated | 3NF |
| `task_updates` | None | The step | 3NF |
| `task_visits` | None | The visit | 3NF |
| `task_photos` | `file_id` | The photo | BCNF |
| `unsafe_reports` | `task_id` | The report. Its place is not here, because the task has it | BCNF |
| `repeating_tasks` | None | The schedule | 3NF |
| `admin_reviews` | `activity_log_id` | The review | BCNF |

**Problems the splits prevent**

| Split | Without it |
|---|---|
| `task_updates` from `tasks` | Only the last stage would be known, so repeated holds could not be counted |
| `unsafe_reports` from `tasks` | Finishing or cancelling a task could end the block by mistake |
| `admin_reviews` from `activity_log` | The log would have to be edited, which the login does not allow |

**Columns that look like repeats, but are not**

| Column | Reason |
|---|---|
| `repeating_tasks` and `tasks` share a place and description | One is the schedule, the other the job. Changing the schedule must not change finished jobs |
| `tasks.worker_user_id` and `task_updates.changed_by_user_id` | Who is responsible, and who made that change |

## Rule map: Maintenance

| Heading | Rule | Kept by |
|---|---|---|
| **Background**, **Users**, **Approval areas**, **Terms**, **Using this document**, **Purpose**, **Scope** | Explanations and limits | No table |
| **Rules for the whole system** | A task is cancelled, never deleted | Login: no delete right |
| | Staff cannot handle their own request | Code, comparing `person_id` |
| **Task information** | A room, a bed or a shared area | MySQL: `chk_tasks_one_place`, `chk_tasks_shared_area` |
| **Stages** | Reported to Done, On hold, Cancelled | `task_updates`; Code checks the order |
| | On hold needs a reason and a date | MySQL: `chk_task_updates_hold` |
| | Cancelled needs a reason | MySQL: `chk_task_updates_cancelled` |
| **Urgency and target dates** | Target date, and Late | `tasks.target_on`; Late is calculated |
| | One hold of up to 7 days | Lock: the `tasks` row; Code, counting `task_updates` |
| | Waiting for an approval does not count | `task_updates.is_for_approval` |
| **Functions** | Who may do what; reasons | Code; `activity_log` |
| | One worker per task; first to take it | One column; Lock: the `tasks` row |
| | "Same person" | Code, from `changed_by_user_id`; `activity_log.is_same_person` |
| **Role access** | Repair work and cleaning work | Foundation: `permissions` |
| **Main flows**, **A normal repair** | Fixed, Not fixed, linked reports | `fixed_confirmed_at`, `task_updates`, `earlier_task_id` |
| | Who told the staff member | `tasks.told_by_name` |
| **A repair that costs money** | The cost is entered once | `expenses.task_id`; the total is calculated |
| **An outside repairman** | Name, shop and number | `tasks` |
| **Entering an occupied room** | Planned, or an emergency with who, when and why | MySQL: `chk_task_visits_planned`, `chk_task_visits_emergency` |
| | 24 hours' notice; tenants are told | Code; `notifications` |
| **A bed or room that is not safe to use** | Blocked until an admin acts | `unsafe_reports`; MySQL: `chk_unsafe_reports_ended` |
| | Rent credit counts from the report | `unsafe_reports.created_at`; `credits` |
| **Damage caused by a tenant** | Marked by the worker, charged by Management | `is_tenant_damage`, `damage_charges.task_id`; Code |
| **An urgent repair paid by the tenant** | Recorded once, then cash or credit | `expenses.paid_by_person_id`, `expense_repayments` or `credits` |
| **Cleaning** | Created after a move-out, check-out, transfer or return | `tasks.cleaning_cause`; MySQL: `chk_tasks_cleaning_cause` |
| **Repeating tasks** | One task for each due date | MySQL: `uq_tasks_due_repeating` |
| | No second copy while one is unfinished | Lock: the `repeating_tasks` row; Code |
| **When people leave** | Tasks stay open and can be given to someone else | `worker_user_id` can change |
| **Default values** | Values that can be changed | Foundation: `settings` |
| **Worked examples**, **Why these rules were chosen**, **Connections with other modules** | Examples and reasons | The same tables |

## Rule map: Overview

| Heading | Rule | Kept by |
|---|---|---|
| **Summary**, **Background**, **Users**, **Approval areas**, **Terms**, **Using this document**, **Purpose**, **Scope** | Explanations and limits | No table |
| **How information reaches Overview**, **Rules for both modules** | View only; nothing is typed in | No table. Calculated from the other groups |
| **When money counts**, **Which date is used** | Official date and real date | `created_at`, or `closed_at` of the approval; `cash_paid_on`, `sent_on` and `spent_at` |
| **What counts as income**, **Credit** | Which money is income | Calculated from `allocations` and `credits.kind`. Tested |
| **What counts as an expense** | Approved, and later differences | Calculated from `expenses` and `expense_adjustments`. Tested |
| **Costs of one building** | Building, property or shared | `expenses.building_id` and `property_id` |
| **Money Held** | Four kinds, on any past date | Calculated. Tested for two dates |
| **Dashboard** | Ten cards, by access | Code; `role_permissions` |
| **Reports**, **Contents**, **Periods and comparison** | Seven reports | Calculated |
| **Days late** | Counted from Overdue | `bills.overdue_on`. Tested |
| **Who can open each report** | By role | Foundation: `permissions` |
| | Own cash total is hidden until counted | Code; `cash_counts` |
| **Which past reports can change** | Money reports never do | Corrections are new, dated rows. Tested |
| **Occupancy** | Nights; temporary moves; not for rent; maintenance | `stays`, `temporary_moves`, `unavailable_periods` |
| **Admin Review** | The list | `activity_types.needs_review` |
| | Reviewed once, with a note | MySQL: `uq_admin_reviews_activity_log_id` |
| | Not one's own item | Code. "Self-reviewed" is calculated |
| **Printing and exporting** | Every copy is recorded | `activity_log` |
| **Functions** | Who may do what | Code |
| **Main flows**, **A GCash payment reaches the reports**, **An expense reaches the reports**, **A wrong payment is corrected**, **A cashier's shift**, **The front desk plans the day**, **An admin starts the day**, **The owner checks the month** | Examples of the rules above | The same tables |
| **Worked examples**, **Why these rules were chosen**, **Connections with other modules**, **Still needs advice** | Examples and reasons | The same tables |
