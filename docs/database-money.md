# Money Tables in Detail

The 37 tables of the Billing, Utilities, Payments and Expenses modules. The rules come from [money.md](money.md). The table list, the design rules and how to read this document are in [database.md](database.md).

## Choices to know about

1. **Money moves through one table, `allocations`.** Each row moves an amount from a payment, credit or deposit to a bill, deposit, reservation or refund. Moving money back is a new row with a negative amount, dated the day it happens. That is why past reports never change.
2. **No balance is saved anywhere.** Bill balances, credit, deposits and expected cash are calculated from permanent rows.
3. **A bill belongs to a stay.** After a transfer, the tenant gets one bill for each room, and "one rent bill for each stay and rental month" still holds.
4. **Electricity and water are two lines on one utility bill** for each stay and monthly cycle.
5. **Money from before DAMS** is a credit of the kind "opening record". The deposit part is then moved to the deposit. No receipt is made and it is not income.
6. **Unidentified money** is the part of an incoming transfer that no payment uses and that was not returned to its sender.
7. **A reference number is used once in all accounts,** as the rule says. Banks sometimes repeat short reference numbers. If that happens, the admin adds the date to the number.
8. **An expense is paid from** petty cash, the owner's account, or a person's own money. There is no choice for cash that came from tenants, because the rules do not allow it. An admin moves that cash to the bank or petty cash first.

**Lock order.** Every action that moves a tenant's money locks that tenant's row in `tenants` first. Confirming a transfer, or returning unidentified money, also locks its row in `incoming_transfers`. This was tested: a credit of ₱800 was used four times at once for ₱500, and only one use was saved.

### How the reports use these tables

| Number | Calculated from |
|---|---|
| Balance of a bill | Its lines, minus its allocations |
| Income | Allocations to bills from payments, deposits, repair credits and opening credits, on the day of the allocation. Plus what stays on a reservation on the day it is cancelled |
| Lower income | Refunds paid from the other kinds of credit, on the day of the refund |
| Collections | Payments on their official date, minus reversed payments on the day of the reversal |
| Money Held | Deposits with interest, unused payments and credits, reservations that have not started, and unidentified transfers |
| Days late | From `overdue_on`, unless a review is open or a waiting proof would pay the bill in full |
| Final cost of an expense | Its amount and its approved adjustments |

## Relationships

The label is the column that makes the link. A line with a circle on the first side means "may have none". Links to `approval_requests` and `files`, and links to `users` that only show who did something, are left out here. They are in the dictionary.

**Billing**

```mermaid
erDiagram
  stays ||--o{ bills : "stay"
  utility_periods |o--o{ bills : "utility period"
  bills ||--o{ bill_lines : "bill"
  damage_charges |o--o| bill_lines : "damage charge"
  bills ||--o{ bill_reversals : "bill"
  price_list_items |o--o{ price_list_items : "replaces item"
  stays ||--o{ damage_charges : "stay"
  price_list_items |o--o{ damage_charges : "price list item"
  tasks |o--o{ damage_charges : "task"
  stays |o--o{ credits : "stay"
  reservations |o--o{ credits : "reservation"
  expenses |o--o| credits : "expense"
  tenancies ||--o| deposits : "tenancy"
  payment_accounts |o--o{ deposits : "held account"
  payment_accounts ||--o{ deposit_interest : "payment account"
  deposit_interest ||--o{ deposit_interest_shares : "deposit interest"
  deposits ||--o{ deposit_interest_shares : "deposit"
  tenancies ||--o{ uncollectible_marks : "tenancy"
  bills |o--o{ review_requests : "bill"
  payment_proofs |o--o{ review_requests : "payment proof"
```

**Utilities**

```mermaid
erDiagram
  buildings |o--o{ utility_charge_rules : "building"
  rooms |o--o{ utility_charge_rules : "room"
  buildings ||--o{ utility_periods : "building"
  utility_periods ||--o{ company_bills : "utility period"
  expenses ||--o| company_bills : "expense"
  rooms ||--o{ meters : "room"
  meters ||--o{ meter_readings : "meter"
  bill_lines ||--o| utility_shares : "bill line"
  utility_charge_rules ||--o{ utility_shares : "utility charge rule"
  temporary_moves |o--o{ utility_shares : "temporary move"
  utility_shares |o--o{ utility_shares : "corrects share"
```

**Payments**

```mermaid
erDiagram
  payment_accounts |o--o{ payment_accounts : "replaces account"
  tenants ||--o{ payment_proofs : "tenant"
  payment_accounts ||--o{ payment_proofs : "payment account"
  bills |o--o{ payment_proofs : "bill"
  reservations |o--o{ payment_proofs : "reservation"
  payment_accounts ||--o{ incoming_transfers : "payment account"
  account_checks |o--o{ incoming_transfers : "account check"
  incoming_transfers ||--o{ transfer_returns : "incoming transfer"
  tenants ||--o{ payments : "tenant"
  incoming_transfers |o--o{ payments : "incoming transfer"
  payment_proofs |o--o{ payments : "payment proof"
  payments ||--o{ payment_reversals : "payment"
  payments |o--o{ allocations : "payment"
  credits |o--o{ allocations : "credit"
  deposits |o--o{ allocations : "from deposit"
  bills |o--o{ allocations : "bill"
  deposits |o--o{ allocations : "to deposit"
  reservations |o--o{ allocations : "reservation"
  refunds |o--o{ allocations : "refund"
  people ||--o{ refunds : "received by person"
  payment_accounts |o--o{ refunds : "payment account"
  users ||--o{ cash_counts : "user"
  users |o--o{ cash_moves : "from user"
  petty_cash_funds |o--o{ cash_moves : "from petty cash fund"
  payment_accounts |o--o{ cash_moves : "from payment account"
  users |o--o{ cash_moves : "to user"
  petty_cash_funds |o--o{ cash_moves : "to petty cash fund"
  payment_accounts |o--o{ cash_moves : "to payment account"
```

**Expenses**

```mermaid
erDiagram
  expense_categories ||--o{ expenses : "expense category"
  buildings |o--o{ expenses : "building"
  properties |o--o{ expenses : "property"
  tasks |o--o{ expenses : "task"
  recurring_expenses |o--o{ expenses : "recurring expense"
  petty_cash_funds |o--o{ expenses : "petty cash fund"
  payment_accounts |o--o{ expenses : "payment account"
  people |o--o{ expenses : "paid by person"
  expenses ||--o{ expense_adjustments : "expense"
  expenses ||--o| expense_repayments : "expense"
  petty_cash_funds |o--o{ expense_repayments : "petty cash fund"
  payment_accounts |o--o{ expense_repayments : "payment account"
  expense_categories ||--o{ recurring_expenses : "expense category"
  buildings |o--o{ recurring_expenses : "building"
  properties |o--o{ recurring_expenses : "property"
  users ||--o{ petty_cash_funds : "holder user"
  petty_cash_funds ||--o{ petty_cash_amounts : "petty cash fund"
  payment_accounts |o--o{ owner_transactions : "payment account"
  users |o--o{ owner_transactions : "cash user"
```

## Data dictionary

### Billing

#### `number_counters`

The last number used in one series in one year.

- **From:** money.md: Bill types, statuses and numbers; Receipts
- **Lifecycle:** Kept. After a restore, it skips ahead
- **Daily login may:** Read, add, change `last_number`

| Column | Type | May be empty | Default | Key | Meaning |
|---|---|---|---|---|---|
| `series` | ENUM: bill, receipt | No |  | Primary | Bill numbers or receipt numbers |
| `counter_year` | SMALLINT UNSIGNED | No |  | Primary | Year in the number, such as 2027 |
| `last_number` | INT UNSIGNED | No | 0 |  | Last number given out |
| `created_at` | DATETIME | No | now |  | When added |
| `updated_at` | DATETIME | No | now |  | Last change |

#### `bills`

One issued bill. Its amount is the total of its lines.

- **From:** money.md: Bill types, statuses and numbers
- **Lifecycle:** Final. Only `voided_at` can change
- **Daily login may:** Read, add, change `voided_at`

| Column | Type | May be empty | Default | Key | Meaning |
|---|---|---|---|---|---|
| `id` | BIGINT UNSIGNED | No | automatic | Primary | Key |
| `bill_number` | VARCHAR(20) | No |  | Unique | Number, such as B-2027-00015. Never reused |
| `stay_id` | BIGINT UNSIGNED | No |  | → `stays` | Stay it is for. This also shows the tenant and the room |
| `bill_type` | ENUM: rent, utility, daily_stay, damage | No |  |  | Type |
| `period_starts_on` | DATE | A damage or utility bill, or an old balance |  |  | First day of the rental month, or first night (Rental month) |
| `period_ends_on` | DATE | A damage or utility bill, or an old balance |  |  | Last day of the rental month, or check-out date (Rental month) |
| `utility_period_id` | BIGINT UNSIGNED | Not a utility bill, or an old balance |  | → `utility_periods` | Building's monthly cycle (Utilities) |
| `due_on` | DATE | No |  |  | Last day the tenant is asked to pay (Billing dates) |
| `overdue_on` | DATE | No |  |  | Day it is marked Overdue if still unpaid (Billing dates) |
| `is_opening_record` | TINYINT(1) | No | 0 |  | An unpaid balance from before DAMS was installed (foundation.md: Opening records) |
| `voided_at` | DATETIME | Not reversed or cancelled |  |  | When it was reversed or cancelled |
| `live_rent_month` | DATE | Not a rent bill, or voided | by MySQL |  | Filled in by MySQL. One rent bill for each stay and rental month (Rules for all four modules) |
| `live_utility_period_id` | BIGINT UNSIGNED | Not a utility bill, or voided | by MySQL |  | Filled in by MySQL. One utility bill for each stay and monthly cycle (Rules for all four modules) |
| `created_at` | DATETIME | No | now |  | When issued. This is its official date |

- `chk_bills_rent_month`: `bill_type <> 'rent' OR is_opening_record = 1 OR period_starts_on IS NOT NULL`
- `chk_bills_utility_period`: `(bill_type = 'utility' AND is_opening_record = 0) = (utility_period_id IS NOT NULL)`
- `chk_bills_period`: `(period_starts_on IS NULL) = (period_ends_on IS NULL)`
- `chk_bills_period_dates`: `period_ends_on >= period_starts_on`
- `chk_bills_overdue`: `overdue_on > due_on`
- `uq_bills_live_rent_month_stay`: unique `(live_rent_month, stay_id)`
- `uq_bills_live_utility_period_stay`: unique `(live_utility_period_id, stay_id)`

#### `bill_lines`

One amount on a bill.

- **From:** money.md: Billing functions; What tenants see
- **Lifecycle:** Final
- **Daily login may:** Read, add

| Column | Type | May be empty | Default | Key | Meaning |
|---|---|---|---|---|---|
| `id` | BIGINT UNSIGNED | No | automatic | Primary | Key |
| `bill_id` | BIGINT UNSIGNED | No |  | → `bills` | Bill |
| `description` | VARCHAR(255) | No |  |  | Snapshot: the text on the bill, such as "Rent, January 21 to February 19" |
| `amount` | DECIMAL(12,2) | No |  |  | Amount. It can be negative when a company bill was corrected (Problems) |
| `damage_charge_id` | BIGINT UNSIGNED | Not a damage charge |  | Unique, → `damage_charges` | Damage charge being billed (Damage and lost items) |
| `created_at` | DATETIME | No | now |  | When issued |

- `chk_bill_lines_amount`: `amount <> 0`

#### `bill_reversals`

One request to reverse a wrong bill, or one bill that DAMS cancelled.

- **From:** money.md: Correcting a wrong bill; Rent already paid
- **Lifecycle:** Never changed
- **Daily login may:** Read, add

| Column | Type | May be empty | Default | Key | Meaning |
|---|---|---|---|---|---|
| `id` | BIGINT UNSIGNED | No | automatic | Primary | Key |
| `bill_id` | BIGINT UNSIGNED | No |  | → `bills` | Bill |
| `kind` | ENUM: reversed, cancelled | No |  |  | Reversed because it was wrong, or cancelled because the rental month never started |
| `approval_request_id` | BIGINT UNSIGNED | DAMS cancelled it by itself |  | Unique, → `approval_requests` | Financial approval, with the reason |
| `created_at` | DATETIME | No | now |  | When requested or cancelled |

- `chk_bill_reversals_approval`: `(kind = 'reversed') = (approval_request_id IS NOT NULL)`

#### `price_list_items`

One item on the price list at one price, such as a lost key.

- **From:** money.md: Damage and lost items
- **Lifecycle:** Never changed. A new price is a new row
- **Daily login may:** Read, add

| Column | Type | May be empty | Default | Key | Meaning |
|---|---|---|---|---|---|
| `id` | BIGINT UNSIGNED | No | automatic | Primary | Key |
| `name` | VARCHAR(100) | No |  |  | Name |
| `price` | DECIMAL(12,2) | This row takes the item off the list |  |  | Fixed price |
| `replaces_item_id` | BIGINT UNSIGNED | A new item |  | → `price_list_items` | Row with the older price |
| `approval_request_id` | BIGINT UNSIGNED | No |  | → `approval_requests` | Financial approval |
| `created_at` | DATETIME | No | now |  | When requested |

- `chk_price_list_items_price`: `price > 0`
- `chk_price_list_items_removal`: `price IS NOT NULL OR replaces_item_id IS NOT NULL`

#### `damage_charges`

One charge for new damage or a lost item.

- **From:** money.md: Damage and lost items
- **Lifecycle:** Never changed
- **Daily login may:** Read, add

| Column | Type | May be empty | Default | Key | Meaning |
|---|---|---|---|---|---|
| `id` | BIGINT UNSIGNED | No | automatic | Primary | Key |
| `stay_id` | BIGINT UNSIGNED | No |  | → `stays` | Stay of the person who is charged |
| `price_list_item_id` | BIGINT UNSIGNED | The item is not on the price list |  | → `price_list_items` | Item, which has the price |
| `description` | VARCHAR(500) | No |  |  | What was damaged or lost, and why it is charged |
| `amount` | DECIMAL(12,2) | The price list has it |  |  | Real cost |
| `photo_file_id` | BIGINT UNSIGNED | Not needed for an item on the price list |  | Unique, → `files` | Photo of the damage |
| `approval_request_id` | BIGINT UNSIGNED | Not needed for an item on the price list |  | Unique, → `approval_requests` | Financial approval |
| `task_id` | BIGINT UNSIGNED | Not found during a repair |  | → `tasks` | Repair task (maintenance.md: Damage caused by a tenant) |
| `created_at` | DATETIME | No | now |  | When added |

- `chk_damage_charges_amount`: `amount > 0`
- `chk_damage_charges_price_or_approval`: `(price_list_item_id IS NULL) = (amount IS NOT NULL) AND (price_list_item_id IS NULL) = (approval_request_id IS NOT NULL)`
- `chk_damage_charges_photo`: `price_list_item_id IS NOT NULL OR photo_file_id IS NOT NULL`

#### `credits`

One amount in the tenant's favor that is not simply extra money they paid.

- **From:** money.md: When the owner is at fault
- **Lifecycle:** Never changed. It counts only after approval, if it needs one
- **Daily login may:** Read, add

| Column | Type | May be empty | Default | Key | Meaning |
|---|---|---|---|---|---|
| `id` | BIGINT UNSIGNED | No | automatic | Primary | Key |
| `stay_id` | BIGINT UNSIGNED | It is about a cancelled reservation |  | → `stays` | Stay |
| `reservation_id` | BIGINT UNSIGNED | It is about a stay |  | → `reservations` | Cancelled reservation |
| `kind` | ENUM: unusable_room, unused_days, cheaper_room, unused_nights, tenant_paid_repair, special, opening_record | No |  |  | Why. It also decides whether using it counts as income (overview.md: Credit) |
| `amount` | DECIMAL(12,2) | No |  |  | Amount |
| `explanation` | VARCHAR(500) | No |  |  | Snapshot: calculation the tenant sees, such as "₱3,000 × 4 ÷ 30" |
| `expense_id` | BIGINT UNSIGNED | Not a repair the tenant paid for |  | Unique, → `expenses` | Approved expense behind it (An emergency repair at night) |
| `approval_request_id` | BIGINT UNSIGNED | It follows the set rules, or its expense was approved |  | Unique, → `approval_requests` | Financial approval |
| `created_at` | DATETIME | No | now |  | When added |

- `chk_credits_stay_or_reservation`: `(stay_id IS NULL) <> (reservation_id IS NULL)`
- `chk_credits_amount`: `amount > 0`
- `chk_credits_expense`: `(kind = 'tenant_paid_repair') = (expense_id IS NOT NULL)`
- `chk_credits_approval`: `kind IN ('unused_nights', 'tenant_paid_repair', 'opening_record') OR approval_request_id IS NOT NULL`

#### `deposits`

One deposit. What it holds is calculated from `allocations` and interest.

- **From:** money.md: Deposits
- **Lifecycle:** Kept
- **Daily login may:** Read, add, change

| Column | Type | May be empty | Default | Key | Meaning |
|---|---|---|---|---|---|
| `id` | BIGINT UNSIGNED | No | automatic | Primary | Key |
| `tenancy_id` | BIGINT UNSIGNED | No |  | Unique, → `tenancies` | Tenancy |
| `held_account_id` | BIGINT UNSIGNED | Not put in the bank yet |  | → `payment_accounts` | Bank account that holds it |
| `utility_hold_amount` | DECIMAL(12,2) | Not moved out yet, or nothing is unknown |  |  | Amount held on move-out day for the last utility bills |
| `utility_hold_reason` | VARCHAR(500) | DAMS calculated the amount |  |  | Why an admin set the amount |
| `created_at` | DATETIME | No | now |  | When the move-in was started |
| `updated_at` | DATETIME | No | now |  | Last change |

- `chk_deposits_hold`: `utility_hold_amount >= 0`
- `chk_deposits_hold_reason`: `utility_hold_reason IS NULL OR utility_hold_amount IS NOT NULL`

#### `deposit_interest`

One amount of interest from a bank statement.

- **From:** money.md: Deposits
- **Lifecycle:** Never changed
- **Daily login may:** Read, add

| Column | Type | May be empty | Default | Key | Meaning |
|---|---|---|---|---|---|
| `id` | BIGINT UNSIGNED | No | automatic | Primary | Key |
| `payment_account_id` | BIGINT UNSIGNED | No |  | → `payment_accounts` | Bank account |
| `amount` | DECIMAL(12,2) | No |  |  | Interest |
| `starts_on` | DATE | No |  |  | First day it covers |
| `ends_on` | DATE | No |  |  | Last day it covers |
| `created_at` | DATETIME | No | now |  | When entered |

- `chk_deposit_interest_amount`: `amount > 0`
- `chk_deposit_interest_dates`: `ends_on >= starts_on`

#### `deposit_interest_shares`

The share of one deposit in one interest amount.

- **From:** money.md: Deposits
- **Lifecycle:** Never changed
- **Daily login may:** Read, add

| Column | Type | May be empty | Default | Key | Meaning |
|---|---|---|---|---|---|
| `deposit_interest_id` | BIGINT UNSIGNED | No |  | Primary, → `deposit_interest` | Interest |
| `deposit_id` | BIGINT UNSIGNED | No |  | Primary, → `deposits` | Deposit |
| `amount` | DECIMAL(12,2) | No |  |  | Snapshot: share, by amount and days held |
| `created_at` | DATETIME | No | now |  | When entered |

- `chk_deposit_interest_shares_amount`: `amount >= 0`

#### `uncollectible_marks`

One request to mark a former tenant's balance as uncollectible.

- **From:** money.md: Special endings
- **Lifecycle:** Kept
- **Daily login may:** Read, add, change `removed_at`

| Column | Type | May be empty | Default | Key | Meaning |
|---|---|---|---|---|---|
| `id` | BIGINT UNSIGNED | No | automatic | Primary | Key |
| `tenancy_id` | BIGINT UNSIGNED | No |  | → `tenancies` | Tenancy with the unpaid balance |
| `approval_request_id` | BIGINT UNSIGNED | No |  | Unique, → `approval_requests` | Financial approval, with the reason |
| `removed_at` | DATETIME | The mark still applies |  |  | When the person paid later (tenancy.md: Balances that are never paid) |
| `created_at` | DATETIME | No | now |  | When requested |

#### `review_requests`

One request by a tenant to check a bill or a rejected proof.

- **From:** money.md: What tenants see; Confirming GCash and bank payments
- **Lifecycle:** Kept
- **Daily login may:** Read, add, change `decision`, `answer`, `decided_by_user_id` and `closed_at`

| Column | Type | May be empty | Default | Key | Meaning |
|---|---|---|---|---|---|
| `id` | BIGINT UNSIGNED | No | automatic | Primary | Key |
| `bill_id` | BIGINT UNSIGNED | It is about a proof |  | → `bills` | Bill |
| `payment_proof_id` | BIGINT UNSIGNED | It is about a bill |  | → `payment_proofs` | Rejected proof |
| `message` | VARCHAR(1000) | No |  |  | What the tenant wrote |
| `decision` | ENUM: kept, corrected | Still open |  |  | What was decided |
| `answer` | VARCHAR(1000) | Still open |  |  | Reason told to the tenant |
| `decided_by_user_id` | BIGINT UNSIGNED | Still open |  | → `users` | Person who decided |
| `closed_at` | DATETIME | Still open. The bill is not marked Overdue meanwhile |  |  | When it was decided |
| `created_at` | DATETIME | No | now |  | When sent |

- `chk_review_requests_bill_or_proof`: `(bill_id IS NULL) <> (payment_proof_id IS NULL)`
- `chk_review_requests_closed`: `(closed_at IS NULL) = (decision IS NULL) AND (closed_at IS NULL) = (answer IS NULL) AND (closed_at IS NULL) = (decided_by_user_id IS NULL)`

### Utilities

#### `utility_charge_rules`

One way of charging electricity or water in a building or a room, from a date.

- **From:** money.md: Ways to charge
- **Lifecycle:** Never changed. A new way is a new row
- **Daily login may:** Read, add

| Column | Type | May be empty | Default | Key | Meaning |
|---|---|---|---|---|---|
| `id` | BIGINT UNSIGNED | No | automatic | Primary | Key |
| `building_id` | BIGINT UNSIGNED | It is for one room |  | → `buildings` | Building |
| `room_id` | BIGINT UNSIGNED | It is for the whole building |  | → `rooms` | Room that is charged differently |
| `utility` | ENUM: electricity, water | No |  |  | Electricity or water |
| `way` | ENUM: room_meter, shared, fixed, included, tenant_pays_company, same_as_building | No |  |  | Way to charge. "Same as building" ends a room's own way |
| `fixed_amount` | DECIMAL(12,2) | Not a fixed amount |  |  | Amount per person for 30 days |
| `starts_on` | DATE | No |  |  | First day of the monthly cycle in which it starts |
| `approval_request_id` | BIGINT UNSIGNED | No |  | → `approval_requests` | Financial approval |
| `created_at` | DATETIME | No | now |  | When requested |

- `chk_utility_charge_rules_building_or_room`: `(building_id IS NULL) <> (room_id IS NULL)`
- `chk_utility_charge_rules_fixed`: `(way = 'fixed') = (fixed_amount IS NOT NULL)`
- `chk_utility_charge_rules_fixed_amount`: `fixed_amount > 0`
- `chk_utility_charge_rules_whole_building`: `way <> 'shared' OR building_id IS NOT NULL`
- `chk_utility_charge_rules_one_room`: `way <> 'same_as_building' OR room_id IS NOT NULL`

#### `utility_periods`

One monthly cycle of a building.

- **From:** money.md: Utilities
- **Lifecycle:** Kept
- **Daily login may:** Read, add, change `issued_at`

| Column | Type | May be empty | Default | Key | Meaning |
|---|---|---|---|---|---|
| `id` | BIGINT UNSIGNED | No | automatic | Primary | Key |
| `building_id` | BIGINT UNSIGNED | No |  | → `buildings` | Building |
| `starts_on` | DATE | No |  |  | First day |
| `ends_on` | DATE | No |  |  | Last day |
| `issued_at` | DATETIME | Not issued yet |  |  | When the tenants' bills were issued (Monthly steps) |
| `created_at` | DATETIME | No | now |  | When added |

- `chk_utility_periods_dates`: `ends_on > starts_on`
- `uq_utility_periods_building_start`: unique `(building_id, starts_on)`

#### `company_bills`

One bill from the electric or water company. Its amount, photo and approval are in `expenses`.

- **From:** money.md: Monthly steps
- **Lifecycle:** Kept. A wrong one is replaced by a corrected copy
- **Daily login may:** Read, add, change `withdrawn_at`, `readings_confirmed_by_user_id` and `readings_confirmed_reason`

| Column | Type | May be empty | Default | Key | Meaning |
|---|---|---|---|---|---|
| `id` | BIGINT UNSIGNED | No | automatic | Primary | Key |
| `utility_period_id` | BIGINT UNSIGNED | No |  | → `utility_periods` | Building and monthly cycle |
| `utility` | ENUM: electricity, water | No |  |  | Electricity or water |
| `expense_id` | BIGINT UNSIGNED | No |  | Unique, → `expenses` | Expense with the amount |
| `usage_amount` | DECIMAL(12,3) | The building has no room meters |  |  | Total kWh or cubic meters. The rate is the amount divided by this |
| `readings_confirmed_by_user_id` | BIGINT UNSIGNED | The room meters are not above this bill, or not confirmed yet |  | → `users` | Admin who confirmed room meters that total more than this bill (Checks on readings) |
| `readings_confirmed_reason` | VARCHAR(1000) | Same as the admin |  |  | Why the readings are correct (Checks on readings) |
| `withdrawn_at` | DATETIME | Still used |  |  | Withdrawn, rejected or reversed (Corrections) |
| `live_utility` | VARCHAR(20) | Withdrawn | by MySQL |  | Filled in by MySQL. One bill per utility and monthly cycle |
| `created_at` | DATETIME | No | now |  | When entered |

- `chk_company_bills_usage`: `usage_amount > 0`
- `chk_company_bills_confirmed`: `(readings_confirmed_by_user_id IS NULL) = (readings_confirmed_reason IS NULL)`
- `uq_company_bills_live_utility_period`: unique `(live_utility, utility_period_id)`

#### `meters`

One electric or water meter of a room.

- **From:** money.md: Checks on readings
- **Lifecycle:** Kept. A replaced meter gets an end date
- **Daily login may:** Read, add, change `meter_number` and `removed_on`

| Column | Type | May be empty | Default | Key | Meaning |
|---|---|---|---|---|---|
| `id` | BIGINT UNSIGNED | No | automatic | Primary | Key |
| `room_id` | BIGINT UNSIGNED | No |  | → `rooms` | Room |
| `utility` | ENUM: electricity, water | No |  |  | Electricity or water |
| `meter_number` | VARCHAR(40) | Not written on the meter |  |  | Number on the meter |
| `installed_on` | DATE | No |  |  | First day in use |
| `removed_on` | DATE | Still in use |  |  | Day it was replaced |
| `live_utility` | VARCHAR(20) | Replaced | by MySQL |  | Filled in by MySQL. A room has one working meter per utility |
| `created_at` | DATETIME | No | now |  | When added |

- `chk_meters_dates`: `removed_on >= installed_on`
- `uq_meters_live_utility_room`: unique `(live_utility, room_id)`

#### `meter_readings`

One reading of a meter.

- **From:** money.md: Checks on readings
- **Lifecycle:** Kept. The bill keeps its own copy of the calculation
- **Daily login may:** Read, add, change

| Column | Type | May be empty | Default | Key | Meaning |
|---|---|---|---|---|---|
| `id` | BIGINT UNSIGNED | No | automatic | Primary | Key |
| `meter_id` | BIGINT UNSIGNED | No |  | → `meters` | Meter |
| `read_on` | DATE | No |  |  | Date |
| `reading` | DECIMAL(12,3) | No |  |  | Number on the meter, or the estimate |
| `kind` | ENUM: monthly, moving, starting | No |  |  | Monthly, on a move-in or move-out day, or the first one of a meter (Who pays) |
| `estimate_reason` | ENUM: missed, broken | A real reading |  |  | Why it is an estimate. A missed reading is corrected by the next one (Problems) |
| `photo_file_id` | BIGINT UNSIGNED | An estimate or a starting reading |  | Unique, → `files` | Photo of the meter |
| `created_at` | DATETIME | No | now |  | When entered |
| `updated_at` | DATETIME | No | now |  | Last change |

- `chk_meter_readings_reading`: `reading >= 0`
- `chk_meter_readings_photo`: `photo_file_id IS NOT NULL OR estimate_reason IS NOT NULL OR kind = 'starting'`
- `uq_meter_readings_meter_date`: unique `(meter_id, read_on)`

#### `utility_shares`

The calculation behind one utility line on a bill. The amount is on that line.

- **From:** money.md: What tenants see
- **Lifecycle:** Final
- **Daily login may:** Read, add

| Column | Type | May be empty | Default | Key | Meaning |
|---|---|---|---|---|---|
| `id` | BIGINT UNSIGNED | No | automatic | Primary | Key |
| `bill_line_id` | BIGINT UNSIGNED | No |  | Unique, → `bill_lines` | Line on the bill |
| `utility` | ENUM: electricity, water | No |  |  | Electricity or water |
| `utility_charge_rule_id` | BIGINT UNSIGNED | No |  | → `utility_charge_rules` | Way to charge that was used |
| `temporary_move_id` | BIGINT UNSIGNED | The tenant's own room |  | → `temporary_moves` | Days in a temporary room (Who pays) |
| `own_days` | SMALLINT UNSIGNED | No |  |  | Snapshot: days of the tenant and occupants |
| `total_days` | SMALLINT UNSIGNED | A fixed amount |  |  | Snapshot: days of everyone who shared the cost |
| `usage_amount` | DECIMAL(12,3) | No room meter |  |  | Snapshot: use of the room |
| `unit_rate` | DECIMAL(12,6) | No room meter |  |  | Snapshot: company's rate. Six decimals, because it is a division |
| `lowered_to` | DECIMAL(9,8) | Not lowered |  |  | Snapshot: part that was charged after lowering every share, such as 0.96153846 (Checks on readings) |
| `is_estimated` | TINYINT(1) | No | 0 |  | A reading was missed or the meter was broken (Problems) |
| `corrects_share_id` | BIGINT UNSIGNED | A normal share |  | → `utility_shares` | Earlier share that this difference corrects (Problems) |
| `created_at` | DATETIME | No | now |  | When issued |

- `chk_utility_shares_days`: `total_days IS NULL OR own_days <= total_days`
- `chk_utility_shares_lowered`: `lowered_to > 0 AND lowered_to < 1`
- `chk_utility_shares_rate`: `(usage_amount IS NULL) = (unit_rate IS NULL)`

### Payments

#### `payment_accounts`

One GCash or bank account of the owner.

- **From:** money.md: The owner's payment accounts
- **Lifecycle:** Never deleted. A new name or number is a new row
- **Daily login may:** Read, add, change `is_on`

| Column | Type | May be empty | Default | Key | Meaning |
|---|---|---|---|---|---|
| `id` | BIGINT UNSIGNED | No | automatic | Primary | Key |
| `kind` | ENUM: gcash, bank | No |  |  | GCash or bank |
| `bank_name` | VARCHAR(100) | GCash |  |  | Bank |
| `account_name` | VARCHAR(150) | No |  |  | Name on the account |
| `account_number` | VARCHAR(40) | No |  |  | Account number. It is never put in an email |
| `is_on` | TINYINT(1) | No | 0 |  | Shown to tenants. Off until an admin switches it on |
| `replaces_account_id` | BIGINT UNSIGNED | A new account |  | → `payment_accounts` | Row with the older name or number |
| `approval_request_id` | BIGINT UNSIGNED | No |  | Unique, → `approval_requests` | Financial approval by another admin |
| `created_at` | DATETIME | No | now |  | When requested |
| `updated_at` | DATETIME | No | now |  | Last change |

- `chk_payment_accounts_bank`: `(kind = 'bank') = (bank_name IS NOT NULL)`

#### `payment_proofs`

One proof of a GCash or bank payment. It is Confirmed when a payment points to it, Rejected when it has a rejection, and Waiting otherwise.

- **From:** money.md: Confirming GCash and bank payments
- **Lifecycle:** Kept. The screenshot is erased with the tenant's details
- **Daily login may:** Read, add, change `rejected_at`, `rejected_by_user_id` and `reject_reason`

| Column | Type | May be empty | Default | Key | Meaning |
|---|---|---|---|---|---|
| `id` | BIGINT UNSIGNED | No | automatic | Primary | Key |
| `tenant_id` | BIGINT UNSIGNED | No |  | → `tenants` | Tenant who pays |
| `uploaded_by_user_id` | BIGINT UNSIGNED | No |  | → `users` | Tenant or staff member who uploaded it (Payments functions) |
| `payment_account_id` | BIGINT UNSIGNED | No |  | → `payment_accounts` | Account the money was sent to |
| `bill_id` | BIGINT UNSIGNED | Oldest bill first, or not for a bill |  | → `bills` | Bill the tenant named (Applying money) |
| `reservation_id` | BIGINT UNSIGNED | Not for a reservation |  | → `reservations` | Reservation it pays for. The first proof holds the bed (Applying money) |
| `amount` | DECIMAL(12,2) | No |  |  | Amount the tenant typed |
| `reference_number` | VARCHAR(40) | No |  |  | Reference number the tenant typed |
| `sent_on` | DATE | No |  |  | Date the tenant typed |
| `sender_name` | VARCHAR(150) | No |  |  | Sender the tenant typed |
| `screenshot_file_id` | BIGINT UNSIGNED | No |  | Unique, → `files` | Screenshot |
| `rejected_at` | DATETIME | Not rejected |  |  | When it was rejected |
| `rejected_by_user_id` | BIGINT UNSIGNED | Not rejected |  | → `users` | Who rejected it |
| `reject_reason` | VARCHAR(1000) | Not rejected |  |  | Why |
| `created_at` | DATETIME | No | now |  | When received |

- `chk_payment_proofs_amount`: `amount > 0`
- `chk_payment_proofs_one_target`: `bill_id IS NULL OR reservation_id IS NULL`
- `chk_payment_proofs_rejected`: `(rejected_at IS NULL) = (reject_reason IS NULL) AND (rejected_at IS NULL) = (rejected_by_user_id IS NULL)`
- `uq_payment_proofs_proof_tenant`: unique `(id, tenant_id)`

#### `incoming_transfers`

One transfer that someone saw in the owner's real account. The part that was not used for a payment or returned is unidentified money.

- **From:** money.md: Confirming GCash and bank payments
- **Lifecycle:** Kept. A wrong one is marked Voided
- **Daily login may:** Read, add, change `account_check_id` and `voided_at`

| Column | Type | May be empty | Default | Key | Meaning |
|---|---|---|---|---|---|
| `id` | BIGINT UNSIGNED | No | automatic | Primary | Key |
| `payment_account_id` | BIGINT UNSIGNED | No |  | → `payment_accounts` | Account that received it |
| `reference_number` | VARCHAR(40) | No |  |  | Reference number in the real account |
| `amount` | DECIMAL(12,2) | No |  |  | Amount in the real account |
| `sent_on` | DATE | No |  |  | Date sent. This is the payment date |
| `sender_name` | VARCHAR(150) | No |  |  | Sender in the real account |
| `account_check_id` | BIGINT UNSIGNED | Not checked yet |  | → `account_checks` | Weekly check that compared it (Checking the money) |
| `voided_at` | DATETIME | Not voided |  |  | Typed wrongly, so its payments were reversed (Reversing a payment) |
| `live_reference_number` | VARCHAR(40) | Voided | by MySQL | Unique | Filled in by MySQL. A reference number is used only once |
| `created_at` | DATETIME | No | now |  | When entered |

- `chk_incoming_transfers_amount`: `amount > 0`

#### `transfer_returns`

One return of unidentified money to its sender.

- **From:** money.md: Returning money
- **Lifecycle:** Kept. The sending details are added once
- **Daily login may:** Read, add, change `reference_number` and `returned_at`

| Column | Type | May be empty | Default | Key | Meaning |
|---|---|---|---|---|---|
| `id` | BIGINT UNSIGNED | No | automatic | Primary | Key |
| `incoming_transfer_id` | BIGINT UNSIGNED | No |  | → `incoming_transfers` | Transfer it came from. It goes back to the same sender, from the same account |
| `amount` | DECIMAL(12,2) | No |  |  | Amount, never more than the unidentified part |
| `approval_request_id` | BIGINT UNSIGNED | No |  | Unique, → `approval_requests` | Financial approval, with the reason |
| `reference_number` | VARCHAR(40) | Not sent back yet |  |  | Reference number of the return |
| `returned_at` | DATETIME | Not sent back yet |  |  | When it was sent back. This is its official date |
| `created_at` | DATETIME | No | now |  | When requested |

- `chk_transfer_returns_amount`: `amount > 0`
- `chk_transfer_returns_returned`: `(returned_at IS NULL) = (reference_number IS NULL)`

#### `payments`

One payment received, with its receipt.

- **From:** money.md: Payments; Receipts
- **Lifecycle:** Final. Only `voided_at` and `invoice_number` can change
- **Daily login may:** Read, add, change `voided_at` and `invoice_number`

| Column | Type | May be empty | Default | Key | Meaning |
|---|---|---|---|---|---|
| `id` | BIGINT UNSIGNED | No | automatic | Primary | Key |
| `receipt_number` | VARCHAR(20) | No |  | Unique | Number, such as R-2027-00120. Never reused |
| `tenant_id` | BIGINT UNSIGNED | No |  | → `tenants` | Tenant on the receipt |
| `amount` | DECIMAL(12,2) | No |  |  | Amount |
| `incoming_transfer_id` | BIGINT UNSIGNED | Cash |  | → `incoming_transfers` | GCash or bank transfer. One transfer can be divided between tenants |
| `payment_proof_id` | BIGINT UNSIGNED | Cash, or matched without a proof |  | → `payment_proofs` | Proof that was confirmed. It must be of the same tenant |
| `received_by_user_id` | BIGINT UNSIGNED | No |  | → `users` | Who received the cash or confirmed the transfer (Checking the money) |
| `cash_paid_on` | DATE | A transfer has its own date |  |  | Day the cash was really paid |
| `payer_name` | VARCHAR(150) | The tenant paid, or the transfer has the sender |  |  | Person who paid for the tenant (Applying money) |
| `is_bill_chosen` | TINYINT(1) | No | 0 |  | The tenant named the bill to pay. Printed on the receipt (Applying money) |
| `paper_receipt_number` | VARCHAR(20) | Recorded normally |  |  | Number of the paper receipt, or of a DAMS receipt lost in a restore. Marked "Recorded late" (Receipts) |
| `paper_receipt_file_id` | BIGINT UNSIGNED | No paper receipt, or no copy of it |  | Unique, → `files` | Photo of the paper receipt (Receipts) |
| `invoice_number` | VARCHAR(40) | Not given |  |  | Owner's BIR invoice number (Receipts) |
| `request_key` | CHAR(36) | No |  | Unique | Sent once by each form, so a double click cannot save it twice (Rules for all four modules) |
| `voided_at` | DATETIME | Not reversed |  |  | When it was reversed |
| `live_payment_proof_id` | BIGINT UNSIGNED | Reversed, or no proof | by MySQL | Unique | Filled in by MySQL. A proof is confirmed only once |
| `live_paper_receipt_number` | VARCHAR(20) | Reversed, or recorded normally | by MySQL | Unique | Filled in by MySQL. A paper receipt is entered only once |
| `created_at` | DATETIME | No | now |  | When recorded or confirmed. This is its official date |

- `chk_payments_amount`: `amount > 0`
- `chk_payments_cash_date`: `(incoming_transfer_id IS NULL) = (cash_paid_on IS NOT NULL)`
- `chk_payments_proof`: `payment_proof_id IS NULL OR incoming_transfer_id IS NOT NULL`
- `chk_payments_payer`: `payer_name IS NULL OR incoming_transfer_id IS NULL`
- `chk_payments_paper_receipt`: `paper_receipt_file_id IS NULL OR paper_receipt_number IS NOT NULL`
- `fk_payments_payment_proofs`: `(payment_proof_id, tenant_id)` together must exist in `payment_proofs`

#### `payment_reversals`

One request to reverse a payment.

- **From:** money.md: Reversing a payment
- **Lifecycle:** Never changed
- **Daily login may:** Read, add

| Column | Type | May be empty | Default | Key | Meaning |
|---|---|---|---|---|---|
| `id` | BIGINT UNSIGNED | No | automatic | Primary | Key |
| `payment_id` | BIGINT UNSIGNED | No |  | → `payments` | Payment |
| `approval_request_id` | BIGINT UNSIGNED | No |  | Unique, → `approval_requests` | Financial approval, with the reason |
| `created_at` | DATETIME | No | now |  | When requested |

#### `allocations`

One amount moved from a payment, credit or deposit to a bill, deposit, reservation or refund. A negative amount moves it back.

- **From:** money.md: Applying money
- **Lifecycle:** Final. A correction is a new row
- **Daily login may:** Read, add

| Column | Type | May be empty | Default | Key | Meaning |
|---|---|---|---|---|---|
| `id` | BIGINT UNSIGNED | No | automatic | Primary | Key |
| `payment_id` | BIGINT UNSIGNED | The money comes from a credit or deposit |  | → `payments` | Payment it comes from |
| `credit_id` | BIGINT UNSIGNED | The money comes from a payment or deposit |  | → `credits` | Credit it comes from |
| `from_deposit_id` | BIGINT UNSIGNED | The money comes from a payment or credit |  | → `deposits` | Deposit it comes from, at the end of the tenancy |
| `bill_id` | BIGINT UNSIGNED | It goes to something else |  | → `bills` | Bill it pays |
| `to_deposit_id` | BIGINT UNSIGNED | It goes to something else |  | → `deposits` | Deposit it pays |
| `reservation_id` | BIGINT UNSIGNED | It goes to something else |  | → `reservations` | Reservation it pays |
| `refund_id` | BIGINT UNSIGNED | It goes to something else |  | → `refunds` | Refund it is returned with |
| `amount` | DECIMAL(12,2) | No |  |  | Amount. Negative when it moves back, such as after a reversal |
| `created_at` | DATETIME | No | now |  | When moved. This is its official date |

- `chk_allocations_one_source`: `(payment_id IS NOT NULL) + (credit_id IS NOT NULL) + (from_deposit_id IS NOT NULL) = 1`
- `chk_allocations_one_target`: `(bill_id IS NOT NULL) + (to_deposit_id IS NOT NULL) + (reservation_id IS NOT NULL) + (refund_id IS NOT NULL) = 1`
- `chk_allocations_deposit_use`: `from_deposit_id IS NULL OR bill_id IS NOT NULL OR refund_id IS NOT NULL`
- `chk_allocations_amount`: `amount <> 0`

#### `refunds`

One return of money. Its amount is the total of its allocations.

- **From:** money.md: Returning money
- **Lifecycle:** Final
- **Daily login may:** Read, add, change `signed_file_id`

| Column | Type | May be empty | Default | Key | Meaning |
|---|---|---|---|---|---|
| `id` | BIGINT UNSIGNED | No | automatic | Primary | Key |
| `received_by_person_id` | BIGINT UNSIGNED | No |  | → `people` | Tenant, guardian of a minor, or proven heir |
| `given_by_user_id` | BIGINT UNSIGNED | No |  | → `users` | Who gave the cash or sent the money (Checking the money) |
| `payment_account_id` | BIGINT UNSIGNED | Cash |  | → `payment_accounts` | Owner's account it was sent from |
| `reference_number` | VARCHAR(40) | Cash |  |  | Reference number |
| `signed_file_id` | BIGINT UNSIGNED | Not cash, or not uploaded |  | Unique, → `files` | Paper the receiver signed |
| `request_key` | CHAR(36) | No |  | Unique | Sent once by each form, so a double click cannot save it twice (Rules for all four modules) |
| `created_at` | DATETIME | No | now |  | When given |

- `chk_refunds_account`: `(payment_account_id IS NULL) = (reference_number IS NULL)`

#### `cash_counts`

One count of the cash that one person holds.

- **From:** money.md: Checking the money
- **Lifecycle:** Kept. Only the reason is added later
- **Daily login may:** Read, add, change `difference_reason`

| Column | Type | May be empty | Default | Key | Meaning |
|---|---|---|---|---|---|
| `id` | BIGINT UNSIGNED | No | automatic | Primary | Key |
| `user_id` | BIGINT UNSIGNED | No |  | → `users` | Person who counted |
| `counted_amount` | DECIMAL(12,2) | No |  |  | Amount they typed, before DAMS showed the expected total |
| `difference_reason` | VARCHAR(1000) | No difference, or not explained yet |  |  | Reason for a difference |
| `created_at` | DATETIME | No | now |  | When counted |

- `chk_cash_counts_amount`: `counted_amount >= 0`

#### `cash_moves`

One move of the business's own cash or account money. It is not income or an expense.

- **From:** money.md: Checking the money
- **Lifecycle:** Kept
- **Daily login may:** Read, add, change `confirmed_at`

| Column | Type | May be empty | Default | Key | Meaning |
|---|---|---|---|---|---|
| `id` | BIGINT UNSIGNED | No | automatic | Primary | Key |
| `from_user_id` | BIGINT UNSIGNED | It comes from a fund or an account |  | → `users` | Person who gives it |
| `from_petty_cash_fund_id` | BIGINT UNSIGNED | It comes from a person or an account |  | → `petty_cash_funds` | Petty cash fund it leaves |
| `from_payment_account_id` | BIGINT UNSIGNED | It comes from a person or a fund |  | → `payment_accounts` | Account it leaves |
| `to_user_id` | BIGINT UNSIGNED | It goes to a fund or an account |  | → `users` | Person who receives it |
| `to_petty_cash_fund_id` | BIGINT UNSIGNED | It goes to a person or an account |  | → `petty_cash_funds` | Petty cash fund it enters |
| `to_payment_account_id` | BIGINT UNSIGNED | It goes to a person or a fund |  | → `payment_accounts` | Account it enters |
| `amount` | DECIMAL(12,2) | No |  |  | Amount |
| `slip_file_id` | BIGINT UNSIGNED | Not put in a bank |  | Unique, → `files` | Photo of the deposit slip |
| `confirmed_at` | DATETIME | Not confirmed yet, or no person receives it |  |  | When the receiver confirmed the amount |
| `created_at` | DATETIME | No | now |  | When moved |

- `chk_cash_moves_one_source`: `(from_user_id IS NOT NULL) + (from_petty_cash_fund_id IS NOT NULL) + (from_payment_account_id IS NOT NULL) = 1`
- `chk_cash_moves_one_target`: `(to_user_id IS NOT NULL) + (to_petty_cash_fund_id IS NOT NULL) + (to_payment_account_id IS NOT NULL) = 1`
- `chk_cash_moves_two_places`: `NOT (from_user_id <=> to_user_id AND from_petty_cash_fund_id <=> to_petty_cash_fund_id AND from_payment_account_id <=> to_payment_account_id)`
- `chk_cash_moves_amount`: `amount > 0`
- `chk_cash_moves_slip`: `from_user_id IS NULL OR to_payment_account_id IS NULL OR slip_file_id IS NOT NULL`

#### `account_checks`

One weekly check by one admin, comparing transfers with the real accounts.

- **From:** money.md: Checking the money
- **Lifecycle:** Kept
- **Daily login may:** Read, add

| Column | Type | May be empty | Default | Key | Meaning |
|---|---|---|---|---|---|
| `id` | BIGINT UNSIGNED | No | automatic | Primary | Key |
| `checked_by_user_id` | BIGINT UNSIGNED | No |  | → `users` | Admin who checked |
| `week_starts_on` | DATE | No |  |  | Week that was checked |
| `problem_note` | VARCHAR(1000) | No problem was found |  |  | What did not match |
| `created_at` | DATETIME | No | now |  | When checked |

- `uq_account_checks_week_user`: unique `(week_starts_on, checked_by_user_id)`

### Expenses

#### `expense_categories`

One expense category.

- **From:** money.md: Recording an expense
- **Lifecycle:** Deactivated, never deleted
- **Daily login may:** Read, add, change

| Column | Type | May be empty | Default | Key | Meaning |
|---|---|---|---|---|---|
| `id` | BIGINT UNSIGNED | No | automatic | Primary | Key |
| `name` | VARCHAR(60) | No |  | Unique | Name |
| `code` | VARCHAR(40) | The code of DAMS does not depend on it |  | Unique | Name used in the code, such as salaries, which staff cannot see (Expenses functions) |
| `deactivated_at` | DATETIME | Still used |  |  | When an admin stopped using it |
| `created_at` | DATETIME | No | now |  | When added |
| `updated_at` | DATETIME | No | now |  | Last change |

#### `expenses`

One expense. Its final cost is calculated with `expense_adjustments`.

- **From:** money.md: Recording an expense
- **Lifecycle:** The amount never changes after it is sent. Spending details are added once
- **Daily login may:** Read, add, change

| Column | Type | May be empty | Default | Key | Meaning |
|---|---|---|---|---|---|
| `id` | BIGINT UNSIGNED | No | automatic | Primary | Key |
| `expense_category_id` | BIGINT UNSIGNED | No |  | → `expense_categories` | Category |
| `building_id` | BIGINT UNSIGNED | It belongs to a property or the whole business |  | → `buildings` | Building |
| `property_id` | BIGINT UNSIGNED | It belongs to a building or the whole business |  | → `properties` | Property |
| `description` | VARCHAR(500) | No |  |  | What it is for |
| `store_name` | VARCHAR(150) | Not known yet |  |  | Store or company |
| `amount` | DECIMAL(12,2) | No |  |  | Most that may be spent. For an emergency, the amount already paid (The actual cost) |
| `approval_request_id` | BIGINT UNSIGNED | A monthly draft that was not sent yet |  | Unique, → `approval_requests` | Financial approval |
| `is_emergency` | TINYINT(1) | No | 0 |  | Paid first and approved afterwards |
| `task_id` | BIGINT UNSIGNED | Not for a repair |  | → `tasks` | Repair task |
| `recurring_expense_id` | BIGINT UNSIGNED | Not a monthly expense |  | → `recurring_expenses` | Monthly expense it was prepared from |
| `recurring_month` | DATE | Not a monthly expense |  |  | First day of the month it is for |
| `spent_at` | DATETIME | Not spent yet |  |  | When the money was really paid |
| `petty_cash_fund_id` | BIGINT UNSIGNED | Paid another way, or not decided yet |  | → `petty_cash_funds` | Paid from petty cash (Where the money comes from) |
| `payment_account_id` | BIGINT UNSIGNED | Paid another way, or not decided yet |  | → `payment_accounts` | Paid from the owner's GCash or bank account (Where the money comes from) |
| `paid_by_person_id` | BIGINT UNSIGNED | Paid another way, or not decided yet |  | → `people` | Staff member or tenant who used their own money, to be repaid (Where the money comes from) |
| `receipt_file_id` | BIGINT UNSIGNED | Not uploaded yet, or no receipt |  | Unique, → `files` | Photo of the receipt |
| `no_receipt_reason` | VARCHAR(500) | There is a receipt |  |  | Why there is no receipt |
| `completed_at` | DATETIME | "Receipt needed" |  |  | When the actual cost and the receipt were entered (The actual cost) |
| `created_at` | DATETIME | No | now |  | When requested |
| `updated_at` | DATETIME | No | now |  | Last change |

- `chk_expenses_place`: `building_id IS NULL OR property_id IS NULL`
- `chk_expenses_amount`: `amount > 0`
- `chk_expenses_one_payer`: `(petty_cash_fund_id IS NOT NULL) + (payment_account_id IS NOT NULL) + (paid_by_person_id IS NOT NULL) <= 1`
- `chk_expenses_month`: `(recurring_expense_id IS NULL) = (recurring_month IS NULL)`
- `chk_expenses_sent`: `approval_request_id IS NOT NULL OR recurring_expense_id IS NOT NULL`
- `chk_expenses_emergency`: `is_emergency = 0 OR spent_at IS NOT NULL`
- `chk_expenses_receipt`: `receipt_file_id IS NULL OR no_receipt_reason IS NULL`
- `chk_expenses_completed`: `completed_at IS NULL OR (spent_at IS NOT NULL AND (receipt_file_id IS NOT NULL OR no_receipt_reason IS NOT NULL) AND (petty_cash_fund_id IS NOT NULL OR payment_account_id IS NOT NULL OR paid_by_person_id IS NOT NULL))`
- `uq_expenses_month_recurring`: unique `(recurring_month, recurring_expense_id)`

#### `expense_adjustments`

One later change to the cost of an expense.

- **From:** money.md: The actual cost; Corrections
- **Lifecycle:** Never changed
- **Daily login may:** Read, add

| Column | Type | May be empty | Default | Key | Meaning |
|---|---|---|---|---|---|
| `id` | BIGINT UNSIGNED | No | automatic | Primary | Key |
| `expense_id` | BIGINT UNSIGNED | No |  | → `expenses` | Expense |
| `kind` | ENUM: unspent, extra, store_refund, company_refund, reversal | No |  |  | Unspent money, extra cost, money back from the store, a lower company bill, or a reversal |
| `amount` | DECIMAL(12,2) | No |  |  | Amount. Only an extra cost adds to the expense |
| `happened_on` | DATE | No |  |  | Day the money was returned or paid |
| `receipt_file_id` | BIGINT UNSIGNED | No paper, or the first receipt shows it |  | Unique, → `files` | Photo of the receipt |
| `approval_request_id` | BIGINT UNSIGNED | Unspent money and a store refund need no approval |  | Unique, → `approval_requests` | Financial approval |
| `created_at` | DATETIME | No | now |  | When entered. This is its official date |

- `chk_expense_adjustments_amount`: `amount > 0`
- `chk_expense_adjustments_approval`: `(kind IN ('extra', 'company_refund', 'reversal')) = (approval_request_id IS NOT NULL)`

#### `expense_repayments`

One repayment to the person who paid an expense with their own money.

- **From:** money.md: Where the money comes from
- **Lifecycle:** Kept
- **Daily login may:** Read, add, change `signed_file_id`

| Column | Type | May be empty | Default | Key | Meaning |
|---|---|---|---|---|---|
| `id` | BIGINT UNSIGNED | No | automatic | Primary | Key |
| `expense_id` | BIGINT UNSIGNED | No |  | Unique, → `expenses` | Expense, which shows the person and the amount |
| `petty_cash_fund_id` | BIGINT UNSIGNED | Repaid from an account |  | → `petty_cash_funds` | Petty cash fund |
| `payment_account_id` | BIGINT UNSIGNED | Repaid from petty cash |  | → `payment_accounts` | Owner's GCash or bank account |
| `reference_number` | VARCHAR(40) | Repaid in cash |  |  | Reference number |
| `signed_file_id` | BIGINT UNSIGNED | Not cash, or not uploaded yet |  | Unique, → `files` | Paper the person signed |
| `created_at` | DATETIME | No | now |  | When repaid |

- `chk_expense_repayments_source`: `(petty_cash_fund_id IS NULL) <> (payment_account_id IS NULL)`
- `chk_expense_repayments_reference`: `(payment_account_id IS NULL) = (reference_number IS NULL)`

#### `recurring_expenses`

One monthly expense that DAMS prepares, such as internet.

- **From:** money.md: Recording an expense
- **Lifecycle:** Kept
- **Daily login may:** Read, add, change

| Column | Type | May be empty | Default | Key | Meaning |
|---|---|---|---|---|---|
| `id` | BIGINT UNSIGNED | No | automatic | Primary | Key |
| `expense_category_id` | BIGINT UNSIGNED | No |  | → `expense_categories` | Category |
| `building_id` | BIGINT UNSIGNED | It belongs to a property or the whole business |  | → `buildings` | Building |
| `property_id` | BIGINT UNSIGNED | It belongs to a building or the whole business |  | → `properties` | Property |
| `description` | VARCHAR(255) | No |  |  | What it is |
| `store_name` | VARCHAR(150) | Not known |  |  | Store or company |
| `usual_amount` | DECIMAL(12,2) | No |  |  | Amount filled in on the draft |
| `day_of_month` | TINYINT UNSIGNED | No |  |  | Day on which the draft is prepared |
| `ended_at` | DATETIME | Still prepared |  |  | When it was stopped |
| `created_at` | DATETIME | No | now |  | When added |
| `updated_at` | DATETIME | No | now |  | Last change |

- `chk_recurring_expenses_place`: `building_id IS NULL OR property_id IS NULL`
- `chk_recurring_expenses_amount`: `usual_amount > 0`
- `chk_recurring_expenses_day`: `day_of_month BETWEEN 1 AND 28`

#### `petty_cash_funds`

One petty cash fund.

- **From:** money.md: Where the money comes from
- **Lifecycle:** Closed, never deleted
- **Daily login may:** Read, add, change

| Column | Type | May be empty | Default | Key | Meaning |
|---|---|---|---|---|---|
| `id` | BIGINT UNSIGNED | No | automatic | Primary | Key |
| `name` | VARCHAR(100) | No |  | Unique | Name |
| `holder_user_id` | BIGINT UNSIGNED | No |  | → `users` | Admin or person in Management who holds it |
| `closed_at` | DATETIME | Open |  |  | When it was closed |
| `created_at` | DATETIME | No | now |  | When added |
| `updated_at` | DATETIME | No | now |  | Last change |

#### `petty_cash_amounts`

One fixed amount of a petty cash fund. The newest approved one is the current one.

- **From:** money.md: Where the money comes from
- **Lifecycle:** Never changed. A new amount is a new row
- **Daily login may:** Read, add

| Column | Type | May be empty | Default | Key | Meaning |
|---|---|---|---|---|---|
| `id` | BIGINT UNSIGNED | No | automatic | Primary | Key |
| `petty_cash_fund_id` | BIGINT UNSIGNED | No |  | → `petty_cash_funds` | Fund |
| `amount` | DECIMAL(12,2) | No |  |  | Fixed amount, such as ₱2,000 |
| `approval_request_id` | BIGINT UNSIGNED | No |  | Unique, → `approval_requests` | Financial approval |
| `created_at` | DATETIME | No | now |  | When requested |

- `chk_petty_cash_amounts_amount`: `amount > 0`

#### `owner_transactions`

One amount the owner took out or added, or one balance on the starting day.

- **From:** money.md: Owner's money
- **Lifecycle:** Never changed
- **Daily login may:** Read, add

| Column | Type | May be empty | Default | Key | Meaning |
|---|---|---|---|---|---|
| `id` | BIGINT UNSIGNED | No | automatic | Primary | Key |
| `kind` | ENUM: withdrawal, added, starting_balance | No |  |  | Taken out, added, or already there when DAMS was installed |
| `amount` | DECIMAL(12,2) | No |  |  | Amount |
| `payment_account_id` | BIGINT UNSIGNED | Cash |  | → `payment_accounts` | Account |
| `cash_user_id` | BIGINT UNSIGNED | Not cash |  | → `users` | Person who gave or received the cash (Checking the money) |
| `happened_on` | DATE | No |  |  | Date |
| `approval_request_id` | BIGINT UNSIGNED | Only a withdrawal needs approval |  | Unique, → `approval_requests` | Financial approval by another admin |
| `created_at` | DATETIME | No | now |  | When recorded |

- `chk_owner_transactions_amount`: `amount > 0`
- `chk_owner_transactions_account_or_cash`: `(payment_account_id IS NULL) <> (cash_user_id IS NULL)`
- `chk_owner_transactions_approval`: `(kind = 'withdrawal') = (approval_request_id IS NOT NULL)`

## Normalization audit

| Table | Other candidate keys | What the columns depend on | Result |
|---|---|---|---|
| `number_counters` | Key is `series` + `counter_year` | Both | BCNF |
| `bills` | `bill_number` | The bill. Its tenant, room and total are not here | BCNF |
| `bill_lines` | None that is always filled in | The line | 3NF |
| `bill_reversals` | None. A refused request can be sent again | The request | 3NF |
| `price_list_items` | None. A name repeats when its price changes | The item at that price | 3NF |
| `damage_charges` | None that is always filled in | The charge. A price from the list is not copied here | 3NF |
| `credits` | None that is always filled in | The credit | 3NF |
| `deposits` | `tenancy_id` | The deposit | BCNF |
| `deposit_interest` | None | The amount on the statement | 3NF |
| `deposit_interest_shares` | Key is `deposit_interest_id` + `deposit_id` | Both | BCNF |
| `uncollectible_marks` | `approval_request_id` | The request | BCNF |
| `review_requests` | None | The request | 3NF |
| `utility_charge_rules` | None | The rule | 3NF |
| `utility_periods` | `building_id` + `starts_on` | The cycle | BCNF |
| `company_bills` | `expense_id` | The bill. Its amount is not here, because the expense has it | BCNF |
| `meters` | None. Not every meter has a number | The meter | 3NF |
| `meter_readings` | `meter_id` + `read_on` | The reading | BCNF |
| `utility_shares` | `bill_line_id` | The calculation of that line. Its amount is on the line | BCNF |
| `payment_accounts` | `approval_request_id` | The account | BCNF |
| `payment_proofs` | `screenshot_file_id` | The proof. Waiting and Confirmed are calculated | BCNF |
| `incoming_transfers` | None. A voided number can be entered again | The transfer | 3NF |
| `transfer_returns` | `approval_request_id` | The return. The sender and account come from the transfer | BCNF |
| `payments` | `receipt_number`, `request_key` | The payment. The tenant is also on the proof, and a foreign key keeps them equal | 3NF, except that link |
| `payment_reversals` | `approval_request_id` | The request | BCNF |
| `allocations` | None | The move | 3NF |
| `refunds` | `request_key` | The refund. Its amount is calculated | BCNF |
| `cash_counts` | None | The count. The expected total is calculated | 3NF |
| `cash_moves` | None | The move | 3NF |
| `account_checks` | `week_starts_on` + `checked_by_user_id` | The check | BCNF |
| `expense_categories` | `name` | The category | BCNF |
| `expenses` | None that is always filled in | The expense | 3NF |
| `expense_adjustments` | None that is always filled in | The change | 3NF |
| `expense_repayments` | `expense_id` | The repayment. The person and amount come from the expense | BCNF |
| `recurring_expenses` | None | The schedule | 3NF |
| `petty_cash_funds` | `name` | The fund | BCNF |
| `petty_cash_amounts` | `approval_request_id` | The amount | BCNF |
| `owner_transactions` | None that is always filled in | The transaction | 3NF |

**Problems the splits prevent**

| Split | Without it |
|---|---|
| `allocations` from `payments` | One payment could pay only one bill, and extra money would have no place |
| `bill_lines` from `bills` | A bill with electricity and water would need a group of columns for each |
| `incoming_transfers` from `payments` | A transfer divided between two siblings would repeat its amount, date and sender |
| `company_bills` from `expenses` | Every expense would carry empty columns for the monthly cycle and total use |
| `petty_cash_amounts` from `petty_cash_funds` | A new amount would erase the old one before its approval |
| `expense_adjustments` from `expenses` | Correcting the cost would change what an admin approved |

**Columns that look like repeats, but are not**

| Column | Reason |
|---|---|
| `bills.voided_at`, `payments.voided_at`, `incoming_transfers.voided_at`, `company_bills.withdrawn_at` | Markers. MySQL needs them to allow only one valid row |
| `bills.due_on` and `overdue_on` | Snapshots of the settings on that day. For rent they are several days apart |
| `bill_lines.description`, `credits.explanation` | Snapshots of what the tenant reads |
| The numbers in `utility_shares` | Snapshots of the calculation. A corrected reading must not change an issued bill |
| `payment_proofs` and `incoming_transfers` | What the tenant claims, and what the account really shows. DAMS compares them |
| `deposit_interest_shares.amount` | Snapshot. The deposits can change after the interest is divided |

## Rule map

| Heading | Rule | Kept by |
|---|---|---|
| **Background**, **Users**, **Terms**, **Using this document**, **Purpose**, **Scope** | Explanations and limits | No table |
| **Approval areas** | Financial approval, sometimes by a second admin | Foundation: `approval_types` |
| **Rules for all four modules** | Balances are calculated | No column for them |
| | Final records never change | Login: `bills`, `payments` and `allocations` cannot be edited, except the void marker and invoice number |
| | All or nothing | One transaction |
| | One rent bill per stay and rental month | MySQL: `uq_bills_live_rent_month_stay` |
| | A double click cannot save twice | MySQL: `uq_payments_request_key`, `uq_refunds_request_key` |
| | Marked "same person" | Foundation: `activity_log.is_same_person` |
| | Nobody handles their own money records | Code, comparing `person_id` |
| **Billing**, **Rent**, **Rental month** | 30 days from the billing start | `tenancies.billing_starts_on`; Code |
| **Billing dates** | Issued, asked to pay, Overdue | `bills.due_on`, `overdue_on`; MySQL: `chk_bills_overdue` |
| | Missed bills are issued later, with moved dates | Code; the unique rule stops a second bill |
| **Rent already paid** | A month that never started is cancelled | `bill_reversals` of the kind "cancelled" |
| **Changes during a stay** | Difference after a transfer | Code, from `stay_rates` and `bills`. Staff cannot type it |
| | Unused nights become credit | `credits` of the kind "unused nights" |
| **When the owner is at fault** | Unused days, cheaper room, unusable room | `credits`; MySQL: `chk_credits_approval` |
| | The room must be Under maintenance | Code, reading `unavailable_periods` and `unsafe_reports` |
| **Special endings** | Billing stops or continues | Code, reading `move_outs` |
| | Uncollectible, and removed after a later payment | `uncollectible_marks` |
| **Deposits** | One per tenancy; zero to two months | MySQL: `uq_deposits_tenancy_id`; Code; `admin_exceptions` |
| | Never pays rent during the stay | MySQL: `chk_allocations_deposit_use`; Code allows it only at the end |
| | Bank account that holds it | `deposits.held_account_id` |
| | Held amount, then the rest within 30 days | `deposits.utility_hold_amount`; MySQL: `chk_deposits_hold_reason` |
| | Interest divided by amount and days | `deposit_interest`, `deposit_interest_shares` |
| **Daily stays** | Extra nights are a new bill | `bills` of the type "daily stay" |
| **Damage and lost items** | On the price list, or with a photo and approval | MySQL: `chk_damage_charges_price_or_approval`, `chk_damage_charges_photo` |
| | A new price needs approval | `price_list_items`; Login: cannot be edited |
| **Bill types, statuses and numbers** | Statuses and labels | Calculated |
| | Numbers in order, never reused | Lock: the `number_counters` row; MySQL: `uq_bills_bill_number`, `uq_payments_receipt_number` |
| **Billing functions** | Who may do what | Code |
| | Reversal needs approval | MySQL: `chk_bill_reversals_approval` |
| **Utilities** | One monthly cycle for each building | MySQL: `uq_utility_periods_building_start` |
| **Ways to charge** | By building, or by room except Shared | MySQL: `chk_utility_charge_rules_whole_building`, `chk_utility_charge_rules_building_or_room` |
| | A room returns to its building's way | The way "same as building", needed because a room cannot choose Shared |
| | No profit; every share is lowered equally | Code; `utility_shares.lowered_to` |
| **Monthly steps** | Company bill approved before tenants are billed | Lock: the `utility_periods` row; Code |
| | One company bill per utility and cycle | MySQL: `uq_company_bills_live_utility_period` |
| | One utility bill per stay and cycle | MySQL: `uq_bills_live_utility_period_stay` |
| **Checks on readings** | Lower than the last one: blocked | Lock: the `meters` row; Code |
| | Room meters above the company bill: an admin confirms | `company_bills`; MySQL: `chk_company_bills_confirmed` |
| | Replaced meter | MySQL: `uq_meters_live_utility_room` |
| | Readings have photos | MySQL: `chk_meter_readings_photo` |
| **Who pays** | Days of tenants, occupants, daily guests and owner's rooms | Calculated from `stays`, `occupants`, `temporary_moves` and `nonpaying_headcounts` |
| **Problems** | Estimates | `meter_readings.estimate_reason` |
| | Company corrects its bill | `expense_adjustments`, `utility_shares.corrects_share_id` |
| | Closed accounts are not charged again | `tenancies.closed_at`; Code |
| | Tenants see the calculation; a review stops Overdue | `utility_shares`, `review_requests` |
| **Payments**, **Methods** | Cash, or a confirmed transfer | MySQL: `chk_payments_cash_date`, `chk_payments_proof` |
| **Confirming GCash and bank payments** | Waiting, Confirmed or Rejected | Calculated; MySQL: `chk_payment_proofs_rejected` |
| | A proof is confirmed once, for its own tenant | MySQL: `uq_payments_live_payment_proof_id`, `fk_payments_payment_proofs` |
| | A reference number is used once | MySQL: `uq_incoming_transfers_live_reference_number` |
| | Never more than the amount received | Lock: the `incoming_transfers` row |
| | The first decision counts | Lock: the `payment_proofs` row |
| **The owner's payment accounts** | New name or number needs approval; switching does not | `payment_accounts`; Login: only `is_on` can change |
| **Applying money** | Oldest first, or the bill the tenant named | Code; `payments.is_bill_chosen` |
| | One source and one target | MySQL: `chk_allocations_one_source`, `chk_allocations_one_target` |
| | Someone else pays | `payer_name`, or the sender of the transfer |
| | Unidentified money | Calculated from `incoming_transfers` |
| **Receipts** | Paper receipts, marked "Recorded late" | MySQL: `uq_payments_live_paper_receipt_number` |
| | Skipped paper numbers | Calculated |
| **Reversing a payment** | Approval, and the tenant is told | `payment_reversals`; `notifications` |
| **Returning money** | Signed, or a reference number | MySQL: `chk_refunds_account`; `refunds.signed_file_id` |
| | Special cases need approval | `credits` of the kind "special", then a refund |
| | Unidentified money goes back to its sender, with approval | `transfer_returns`; Lock: the `incoming_transfers` row |
| **Checking the money** | Count first, then see the expected total | `cash_counts`; Login: the counted amount cannot change |
| | Every move is recorded; the receiver confirms | `cash_moves`; MySQL: `chk_cash_moves_slip` |
| | Weekly check, not by the person who confirmed | `account_checks`, `incoming_transfers.account_check_id`; Code |
| **Payments functions** | Who may do what | Code |
| **Expenses**, **Recording an expense** | Every expense needs approval | MySQL: `chk_expenses_sent`; Code |
| | Emergency: paid first | MySQL: `chk_expenses_emergency`; Code checks the 24 hours |
| | Receipt, or a reason | MySQL: `chk_expenses_receipt`, `chk_expenses_completed` |
| | One draft for each month | MySQL: `uq_expenses_month_recurring` |
| | Building, property or whole business | MySQL: `chk_expenses_place` |
| **The actual cost** | Unspent, extra or not bought | `expense_adjustments`; MySQL: `chk_expense_adjustments_approval` |
| **Where the money comes from** | One source | MySQL: `chk_expenses_one_payer` |
| | Petty cash funds with a holder and an amount | `petty_cash_funds`, `petty_cash_amounts` |
| | Repaid once | MySQL: `uq_expense_repayments_expense_id` |
| | A tenant chooses cash or credit, not both | MySQL: `uq_credits_expense_id`; Lock: the `expenses` row |
| **Corrections** | Reversal needs approval | `expense_adjustments` of the kind "reversal" |
| **Owner's money** | A withdrawal needs a second admin | MySQL: `chk_owner_transactions_approval`; Code |
| | Warning below Money Held | Calculated |
| **Expenses functions** | Salaries are hidden from staff | `expense_categories.code`; Code |
| **Main flows**, **A monthly tenant from start to finish**, **Correcting a wrong bill**, **An emergency repair at night** | Examples of the rules above | The same tables |
| **Worked examples** | The numbers in the examples | Income, credit, deposit return, late correction and actual cost were tested |
| **Settings used by these modules** | Values that can be changed | Foundation: `settings`, and the tables above |
| **Why these rules were chosen**, **Connections with other modules**, **Still needs advice** | Reasons and open questions | No table |
