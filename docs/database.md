# DAMS Database: Design and Tutorials

The full guide to the database of DAMS (Dormitory and Apartment Management System), for the project owner and AI assistants. Part 1 explains the design. Part 2 teaches how to use it, step by step. Part 3 shows the test results.

The rules behind the design are in the module documents, starting with [foundation.md](foundation.md). If this document and a module document disagree, ask the project owner.

| Step | Status |
|---|---|
| 1. Table list | **Approved** by the project owner on December 29, 2026 |
| 2. Every table in detail | **Finished and tested** on December 29, 2026 |
| 3. Migration files | **Written, tested and used** on the real `dams` database on December 29, 2026. These 30 files must not be edited anymore. File 031 was added and tested later that day, and waits for `npm.cmd run migrate` |

**Part 1. The design**

- [At a glance](#at-a-glance)
- [Words to know](#words-to-know)
- [How the tables connect](#how-the-tables-connect)
- [One payment, from start to end](#one-payment-from-start-to-end)
- [Why there are so many tables](#why-there-are-so-many-tables)
- [Design rules](#design-rules)
- [Table list](#table-list)
- [Calculated, so no column](#calculated-so-no-column)
- [What is already in the database](#what-is-already-in-the-database)
- [Removing personal data](#removing-personal-data)
- [Database logins](#database-logins)
- [How to read the details](#how-to-read-the-details)

**Part 2. Tutorials**

- [Before you start](#before-you-start)
- [Tutorial 1. Create the tables on a new computer](#tutorial-1-create-the-tables-on-a-new-computer)
- [Tutorial 2. Look at the tables in Workbench](#tutorial-2-look-at-the-tables-in-workbench)
- [Tutorial 3. Look at the tables in the terminal](#tutorial-3-look-at-the-tables-in-the-terminal)
- [Tutorial 4. Read data with SQL](#tutorial-4-read-data-with-sql)
- [Tutorial 5. Practice with example data](#tutorial-5-practice-with-example-data)
- [Tutorial 6. Change the tables](#tutorial-6-change-the-tables)
- [Tutorial 7. Back up and restore](#tutorial-7-back-up-and-restore)
- [Tutorial 8. Start over with an empty database](#tutorial-8-start-over-with-an-empty-database)
- [Tutorial 9. Use the limited login (later)](#tutorial-9-use-the-limited-login-later)
- [When something goes wrong](#when-something-goes-wrong)

**Part 3. Proof**

- [Test results](#test-results)
- [Design audit](#design-audit)

---

# Part 1. The design

## At a glance

DAMS uses **MySQL 9.7 LTS**. The database is called `dams` and has **103 tables**, plus two helper tables: `sessions` (who is logged in) and `migrations` (which files were already used).

| Group | Tables | Details |
|---|---|---|
| Foundation | 27 | [database-foundation.md](database-foundation.md) |
| Properties & Rooms | 13 | [database-properties-and-rooms.md](database-properties-and-rooms.md) |
| Tenancy | 19 | [database-tenancy.md](database-tenancy.md) |
| Money | 37 | [database-money.md](database-money.md) |
| Maintenance and Overview | 7 | [database-maintenance-and-overview.md](database-maintenance-and-overview.md) |

Each of these documents has diagrams, every column, the normalization proof, and a map that shows how each rule is kept.

## Words to know

| Word | Meaning | Example in DAMS |
|---|---|---|
| **Table** | A list of one kind of thing | `rooms` |
| **Row** | One thing in that list | Room 201 |
| **Column** | One detail about it | `room_number` |
| **Primary key** | The number that identifies a row. It never changes | `rooms.id` |
| **Foreign key** | A column that points to a row in another table. MySQL refuses it if that row does not exist | `beds.room_id` points to `rooms.id` |
| **Constraint** | A rule that MySQL itself checks, whatever the code does | A payment must be more than 0 |
| **Transaction** | Several changes that are all saved or all cancelled | A payment and its receipt number |
| **Lock** | Making others wait while one person changes a row | Two people booking the same bed |
| **Migration** | A numbered file that changes the tables | `005_create_places.sql` |
| **Snapshot** | A value copied on purpose, because it must stay as it was | The rent saved on a reservation |

## How the tables connect

These two diagrams show only the main tables. All other tables are in the detail documents. GitHub draws the diagrams automatically.

**From a person to a bed**

```mermaid
erDiagram
  people ||--o| users : "may have an account"
  people ||--o| tenants : "may be a tenant"
  tenants ||--o{ reservations : "makes"
  tenants ||--o{ tenancies : "rents"
  tenancies ||--o{ contracts : "is signed in"
  tenancies ||--o{ stays : "is made of"
  properties ||--o{ buildings : "has"
  buildings ||--o{ floors : "has"
  floors ||--o{ rooms : "has"
  rooms ||--o{ beds : "has"
  rooms |o--o{ stays : "is rented whole"
  beds |o--o{ stays : "is rented"
```

- A **tenancy** is one unbroken rental, from move-in to move-out. It has one deposit.
- A **stay** is the time in one room or one bed. If Ana transfers from Bed A to Bed C, she has one tenancy and two stays.
- A bed already tells its room, floor, building and property, so a stay does not repeat them.

**From a bill to a payment**

```mermaid
erDiagram
  tenancies ||--o| deposits : "has"
  stays ||--o{ bills : "is billed by"
  bills ||--o{ bill_lines : "adds up"
  tenants ||--o{ payments : "pays"
  payments |o--o{ allocations : "is divided into"
  credits |o--o{ allocations : "is used by"
  bills |o--o{ allocations : "is paid by"
  deposits |o--o{ allocations : "is filled or used by"
  reservations |o--o{ allocations : "is paid by"
  refunds |o--o{ allocations : "returns"
```

**Other links**

- `tasks` (repairs and cleaning) ← expenses, damage charges and temporary moves
- Anything that needs approval → `approval_requests`, which knows who asked, who decided and why

## One payment, from start to end

This example is in the practice data of [Tutorial 5](#tutorial-5-practice-with-example-data). Maria has a bill of ₱1,000. She sends ₱1,500 and uploads a screenshot as proof.

| Table | What is saved |
|---|---|
| `bills` | Bill B-2027-3, for her stay, with its due date |
| `bill_lines` | One line of ₱1,000 |
| `payment_proofs` | Her screenshot, waiting to be checked |
| `incoming_transfers` | The ₱1,500 that an admin sees in the real account |
| `payments` | Receipt R-2027-4, ₱1,500, and the admin who confirmed it |
| `allocations` | ₱1,000 of that payment goes to that bill |

Two things are **not** saved, because DAMS calculates them:

- **The bill is paid:** its lines (₱1,000) minus its allocations (₱1,000) is ₱0.
- **Maria has ₱500 credit:** the payment (₱1,500) minus its allocations (₱1,000).

If the balance were also saved in a column, the two numbers could disagree one day, and nobody would know which one is right.

## Why there are so many tables

The tables are in **third normal form (3NF)**. The idea is simple: **save each fact in one place only.** Imagine one big list instead:

| Tenant | Phone | Room | Building | Building address | Bills |
|---|---|---|---|---|---|
| Ana | 0917 111 2222 | 201 | Building A | 12 Mabini St. | B-1: ₱3,000, B-2: ₱320 |
| Ben | 0918 333 4444 | 202 | Building A | 12 Mabini St. | B-3: ₱3,000 |

| Rule | What is wrong in the list | How DAMS solves it |
|---|---|---|
| **1NF:** one value in each cell | Ana's two bills are in one cell, so they cannot be added up | Each bill is its own row in `bills` |
| **2NF:** a column depends on the whole key | In a list of roles and permissions, the permission's name would depend only on the permission and repeat for every role | The name is in `permissions`. `role_permissions` only links the two |
| **3NF:** a column depends only on the key | The address depends on the building, not on Ana | The address is saved once, for the building or its property |

The big list would cause three problems:

- **Changing:** a new address must be corrected in every row, and one is easily forgotten.
- **Adding:** a building without tenants cannot be saved.
- **Deleting:** if Ben's row is removed, his bill is gone too.

The proof for every table is in the "Normalization audit" section of each detail document.

## Design rules

1. **One fact, one place.** Tables are in third normal form (3NF). Anything DAMS can calculate has no column. Some printed or approved values are copied on purpose because they must not change later. Each of those columns is marked "snapshot".
2. **A request waits as its own row.** The thing being requested is saved in its own module's table and linked to one row in `approval_requests`. It counts only after approval.
3. **An approved change adds a new row.** Rates, refund rules, the price list, payment accounts, utility charging and petty cash amounts are never overwritten. Older records keep pointing to the row they used.
4. **Nothing is deleted.** The database login that DAMS uses every day has no delete right, except on `sessions`. Removed access gets an end date. A separate login removes personal data when its time is over; see [foundation.md](foundation.md#keeping-and-removing-personal-data).
5. **Small fixed lists are `ENUM` columns**, such as cash, GCash or bank. They have no details of their own, and adding a value needs new code anyway. A list whose items have details, or that admins manage, is a table.
6. **Money is entered once, then allocated.** If Ana pays ₱3,500 on a ₱3,000 bill, that is one payment and one ₱3,000 allocation. Her ₱500 credit is calculated.
7. **Each person is stored once**, in `people`. An account, a tenant record, an occupant and a guardian all point to that row.
8. **Two people cannot act on the same thing at once.** An action first locks one row, then checks, then saves:

| Action | Row to lock first |
|---|---|
| Rent, reserve, transfer, archive, or mark a room or bed unavailable | The room in `rooms`, also for one bed |
| Move a tenant's money | The tenant in `tenants` |
| Confirm, divide or return a transfer | The transfer in `incoming_transfers`, after the tenant |
| Give out a bill or receipt number | The series in `number_counters` |
| Decide a request | The request in `approval_requests` |
| Give or take an admin area | The single row in `settings` |

## Table list

### Foundation (27)

| Table | One row is one... |
|---|---|
| `people` | person: tenant, staff, admin, occupant, guardian or heir |
| `users` | login account, with its email address |
| `user_tokens` | emailed link or code |
| `user_devices` | remembered device |
| `consents` | agreement by a person to one version of the privacy notice or terms |
| `id_types` | kind of valid ID |
| `files` | uploaded file (its private location, not the file itself) |
| `roles` | role |
| `permissions` | thing a role can allow, including reports, work types and announcements |
| `role_permissions` | permission of one role, with its starter default |
| `user_roles` | role held by a staff member |
| `user_buildings` | building assigned to a staff member |
| `approval_areas` | area: Financial, Property or Tenancy |
| `admin_areas` | area held by an admin |
| `approval_covers` | temporary cover between two dates |
| `approval_types` | kind of action that needs approval, and its area |
| `approval_requests` | request |
| `approval_decisions` | admin's decision or objection |
| `admin_changes` | request to add or remove an admin, take an area, or change an admin's email address |
| `notification_types` | kind of notice, and its level |
| `notifications` | notice to one person, with sent and opened times |
| `in_person_notices` | notice told in person, with the signed copy |
| `announcements` | announcement |
| `activity_types` | kind of logged action, and its module |
| `activity_log` | action (kept) |
| `page_views` | page opened (removed after 1 year) |
| `settings` | the single row of business settings |

### Properties & Rooms (13)

| Table | One row is one... |
|---|---|
| `properties`, `buildings`, `floors`, `rooms`, `beds` | property, building, floor, room or bed (five tables) |
| `room_types` | room type, with its rental mode |
| `room_changes` | requested change to a room's type, capacity, sex setting or Rent Control answer |
| `rates` | monthly or nightly price of a room or bed, from a date |
| `unavailable_periods` | period Under maintenance or Not available for rent |
| `nonpaying_headcounts` | number of owner's family or live-in staff in a room or bed that is not for rent, from a date |
| `archive_request_items` | thing covered by one archive or restore request |
| `refund_rules` | version of the refund rules |
| `reservations` | reservation of one room or bed |

### Tenancy (19)

| Table | One row is one... |
|---|---|
| `tenants` | tenant record |
| `guardians` | guardian of a minor tenant |
| `tenancies` | unbroken rental by one tenant, from move-in to move-out |
| `stays` | tenant in one room or bed, with start and end dates |
| `stay_rates` | saved rate of a stay, from a date |
| `occupants` | person living with a main tenant |
| `contracts` | signed contract |
| `main_tenant_changes` | handover to another occupant |
| `stay_voids` | request to void a wrong stay |
| `temporary_moves` | temporary move |
| `checklist_items` | item in a room or bed |
| `checklists` | filled-in checklist |
| `checklist_results` | item's condition on one checklist |
| `move_out_reasons` | reason, and whether it needs approval or causes a warning |
| `move_outs` | planned or finished move-out |
| `move_out_files` | document or photo, including belongings left behind |
| `contact_attempts` | attempt to reach a tenant |
| `admin_exceptions` | block an admin allowed once, with the reason |
| `tenant_requests` | renewal or move-out request from the portal |

### Money (37)

| Table | One row is one... |
|---|---|
| **Billing** | |
| `number_counters` | bill or receipt number series for a year |
| `bills` | issued bill |
| `bill_lines` | amount on a bill |
| `bill_reversals` | reversed or cancelled bill |
| `price_list_items` | item at one price |
| `damage_charges` | charge for damage or a lost item |
| `credits` | credit not from extra money, such as for an unusable room or an opening record |
| `deposits` | tenant's deposit, from move-in to settlement |
| `deposit_interest` | interest amount from a bank statement |
| `deposit_interest_shares` | deposit's share of that interest |
| `uncollectible_marks` | balance marked uncollectible |
| `review_requests` | tenant's request to check a bill or rejected proof |
| **Utilities** | |
| `utility_charge_rules` | way of charging a building or room, from a date |
| `utility_periods` | monthly cycle of a building |
| `company_bills` | electric or water company bill (its amount is only in `expenses`) |
| `meters` | room meter |
| `meter_readings` | reading |
| `utility_shares` | calculation behind one utility bill line |
| **Payments** | |
| `payment_accounts` | owner's GCash or bank account |
| `payment_proofs` | uploaded proof |
| `incoming_transfers` | transfer seen in the real account |
| `transfer_returns` | return of unidentified money to its sender |
| `payments` | payment received, with its receipt number |
| `payment_reversals` | reversed payment |
| `allocations` | amount moved to a bill, deposit, reservation or refund |
| `refunds` | return of money |
| `cash_counts` | cash count |
| `cash_moves` | handover or move of cash |
| `account_checks` | weekly account check |
| **Expenses** | |
| `expense_categories` | category |
| `expenses` | expense |
| `expense_adjustments` | later change: unspent, extra, store refund or reversal |
| `expense_repayments` | repayment to the person who paid |
| `recurring_expenses` | monthly expense to prepare |
| `petty_cash_funds` | petty cash fund and its holder |
| `petty_cash_amounts` | fixed amount of a fund, from a date |
| `owner_transactions` | owner withdrawal, added money or starting balance |

### Maintenance (6) and Overview (1)

| Table | One row is one... |
|---|---|
| `tasks` | repair or cleaning job |
| `task_updates` | change of stage, with its reason |
| `task_visits` | visit or emergency entry |
| `task_photos` | photo on a task |
| `unsafe_reports` | unsafe room or bed report, and how an admin ended it |
| `repeating_tasks` | repeating schedule |
| `admin_reviews` | log entry marked Reviewed |

## Calculated, so no column

- **Money:** balances, bill status, Overdue, days late, credit from extra money, unidentified money, expected cash, missing counts, skipped paper receipts, an expense's final cost, all report totals
- **Rooms and tenants:** tenant status, portal status, occupancy, a bed room's capacity, a room's rental mode, current rate, rental month dates
- **Work and approvals:** a task's stage, late tasks, a task's total cost, self-approved, same person

The activity log keeps its own "self-approved" and "same person" labels, because an entry must show what was true at that moment.

Backups have no table, because restoring one would overwrite it. Their results go in the activity log.

A few values are saved although they could be calculated, because MySQL needs them to refuse a duplicate: the status of rooms and other places, and the markers `voided_at` and `withdrawn_at`. Each one changes in the same transaction as its request.

## What is already in the database

The migrations also add the rows that DAMS cannot work without. There are no tenants, rooms or accounts yet.

| Table | Rows | Contents |
|---|---|---|
| `roles` | 5 | Front Desk, Cashier, Management, Maintenance, Cleaning |
| `permissions` | 38 | Everything a role can allow |
| `role_permissions` | 63 | What the 5 starter roles may do |
| `approval_areas`, `approval_types` | 3 and 33 | Financial, Property and Tenancy, and every kind of request |
| `notification_types` | 54 | Every kind of notice |
| `activity_types` | 177 | Every kind of action in the activity log |
| `id_types` | 11 | Passport, School ID and others |
| `move_out_reasons` | 8 | Contract ended, Evicted and others |
| `expense_categories` | 6 | Utilities, Repairs, Supplies, Salaries, Taxes and fees, Other |
| `room_types` | 5 | Single, Shared, Studio, Family unit, Bed space |
| `refund_rules` | 1 | The default refund rules |
| `settings` | 1 | The default settings |

## Removing personal data

A separate login runs the nightly removal. Besides the Foundation columns, it can empty only these:

| Table | Columns |
|---|---|
| `tenants` | `home_address`, `emergency_contact_name`, `emergency_contact_number` |
| `guardians` | `relationship`, `email` |
| `occupants` | `relationship` |
| `tasks` | `told_by_name`, `visit_times` |

Signed papers, screenshots and photos are erased through `files`. Names, phone numbers, birth dates and IDs are emptied in `people`. The rows themselves stay, so the accounts and the number of occupants remain complete.

## Database logins

A database login decides what a program may do in MySQL. File `030_create_login_rights.sql` creates two MySQL roles. Each one has only the rights that the detail documents promise.

| Role | Used for |
|---|---|
| `dams_app` | The daily login. It never deletes, except in `sessions`, and changes only the listed columns of final records. It may read every table, also `migrations` (file 031), because it makes the nightly backup |
| `dams_removal` | The nightly removal of personal data |

**Right now, DAMS still uses the main MySQL login (`root`), which may do everything, so these limits are not active yet.** [Tutorial 9](#tutorial-9-use-the-limited-login-later) explains how to switch.

## How to read the details

- **May be empty** says why a column can be empty. "No" means that it is always filled in.
- **Blanked** means that DAMS empties it when the time to keep it is over.
- **Snapshot** marks a value that is copied on purpose, because it must stay as it was.
- **Daily login** is the database login that DAMS uses every day.
- Every foreign key uses `ON DELETE RESTRICT ON UPDATE RESTRICT`. It is named `fk_`, the table, then the table it points to.
- In the rule maps, **MySQL** is a constraint, **Lock** is a transaction that locks a row first, **Login** is a right that the daily login does not have, **Code** is checked by the server, and **No table** is not about stored data.

---

# Part 2. Tutorials

## Before you start

- Type the commands in the **VS Code terminal** (Terminal → New Terminal). It opens in the project folder and uses PowerShell.
- Type **`npm.cmd`** instead of `npm`. PowerShell blocks `npm` on this computer.
- Some tutorials use MySQL's own programs. Type this line first, **once in every new terminal**:

  ```powershell
  $bin = "C:\Program Files\MySQL\MySQL Server 9.7\bin"
  ```
- When a command asks `Enter password:`, type your MySQL root password and press Enter. Nothing appears while you type. That is normal.
- **Looking is always safe.** Never change the tables by hand in Workbench or the terminal. Use a migration ([Tutorial 6](#tutorial-6-change-the-tables)), or the files and the database will no longer match.

## Tutorial 1. Create the tables on a new computer

On the project owner's computer this was done on December 29, 2026.

1. Install Node.js (version 22.2 or later) and MySQL 9.7 LTS.
2. Get the project from GitHub and open its folder in VS Code.
3. Install the libraries:
   ```powershell
   npm.cmd install
   ```
4. Copy `.env.example` to a new file named `.env`. Fill in `SESSION_SECRET` and your MySQL root password, between single quotes:
   ```
   DB_PASSWORD='your password'
   ```
5. Create the database and its tables:
   ```powershell
   npm.cmd run migrate
   ```
   The last line should be `dams: 31 files applied`, or a higher number if there are newer files.
6. Start DAMS and open http://localhost:3000:
   ```powershell
   npm.cmd run dev
   ```
   The terminal should show `Connected to MySQL`. Press **Ctrl + C** to stop.

**After getting new code from GitHub,** run step 5 again. It uses only the files that your database does not have yet. If there is nothing new, it says `dams: already up to date`.

**Never commit the `.env` file.** It holds your password. Git already ignores it.

## Tutorial 2. Look at the tables in Workbench

Workbench is a separate program. Installing MySQL Server does not install it. If it is not in the Start menu, run this in the terminal and click **Yes** when Windows asks:

```powershell
winget install --id Oracle.MySQLWorkbench --exact --source winget
```

These steps are for the new MySQL Workbench 26.10. The old Workbench 8.0 looks different.

**Connect (only the first time):**

1. Open **MySQL Workbench**. On the Home page, click the **+** beside **Database Connections**.
2. Fill in: Caption `DAMS`, User Name `root`, Host Name `localhost`, Port `3306`, Default Schema `dams`. Leave the rest as it is.
3. Click **Test Connection** and type your root password. When it says "Connection test succeeded", click **OK**.

**Look at the tables:**

1. Click **DAMS** under **CONNECTIONS** on the left.
2. Under **SCHEMAS**, open `dams` → **Tables**. If `dams` is missing, click the refresh icon beside **SCHEMAS**.
3. To see the rows of a table, type this in the query area and press **Ctrl + Enter**, or click **Run**:

   ```sql
   SELECT * FROM room_types;
   ```

   The rows appear below, under **Result #1**. You should see 5 room types.

The queries in Tutorial 4 work here too.

**Be careful:** use only `SELECT` here, and do not use the **Edit** buttons below the results. The green **AUTO-COMMIT ON** label means that every change is saved at once, with no undo.

**Turn auto-commit off (optional):**

You do not need this to look at tables. It gives you a chance to undo a change.

1. Type this in the query area and press **Ctrl + Enter**:

   ```sql
   SET autocommit = 0;
   ```

2. Check it. `0` means off, `1` means on:

   ```sql
   SELECT @@autocommit;
   ```

While it is off, a change is not final until you choose:

| Type this | What happens |
|---|---|
| `COMMIT;` | Keeps your changes |
| `ROLLBACK;` | Undoes your changes since the last `COMMIT` |

- Run `ROLLBACK;` before you close Workbench if you were only looking. A forgotten change can make DAMS wait or fail when it saves the same row.
- If a `SELECT` shows old data, run `ROLLBACK;` and then the `SELECT` again.
- `DROP TABLE`, `ALTER TABLE` and `TRUNCATE` are saved at once, even when auto-commit is off.
- The setting is only for this connection. Check it again the next time you connect. To turn it back on, run `SET autocommit = 1;`.

## Tutorial 3. Look at the tables in the terminal

1. Open the database:
   ```powershell
   & "$bin\mysql.exe" --commands -u root -p dams
   ```
   The prompt changes to `mysql>`. From now on, **every line ends with `;`**.
2. List the tables:
   ```sql
   SHOW TABLES;
   ```
3. See the columns of one table:
   ```sql
   DESCRIBE room_types;
   ```
4. See everything about it, including its rules:
   ```sql
   SHOW CREATE TABLE room_types;
   ```
5. Leave:
   ```sql
   exit
   ```

To learn what a column means, search for the table's name in the `docs` folder with **Ctrl + Shift + F**. Each table has its own heading in one of the detail documents.

## Tutorial 4. Read data with SQL

`SELECT` only reads, so you cannot break anything. These queries work on your real `dams` database now.

**Choose columns from a table**

```sql
SELECT name, rental_mode, default_capacity FROM room_types ORDER BY id;
```

| name | rental_mode | default_capacity |
|---|---|---|
| Single | room | 1 |
| Shared | room | 2 |
| Studio | room | 2 |
| Family unit | room | 4 |
| Bed space | bed | 6 |

**Choose rows with `WHERE`**

```sql
SELECT name FROM move_out_reasons WHERE needs_approval = 1;
```

This gives the four reasons that need approval: Tenant leaves early or with short notice, Ended by owner, Evicted and Abandoned.

**Join tables through their foreign keys**

What may a Cashier do? The answer is in three tables:

```sql
SELECT p.name
FROM role_permissions rp
JOIN roles r ON r.id = rp.role_id
JOIN permissions p ON p.id = rp.permission_id
WHERE r.name = 'Cashier' AND rp.is_allowed = 1
ORDER BY p.id;
```

This gives 11 rows, from "Properties & Rooms: View" to "Report: Unpaid Balances".

**Count with `GROUP BY`**

```sql
SELECT a.name AS area, COUNT(*) AS kinds_of_request
FROM approval_types t
JOIN approval_areas a ON a.id = t.approval_area_id
GROUP BY a.id, a.name
ORDER BY a.id;
```

| area | kinds_of_request |
|---|---|
| Financial | 16 |
| Property | 7 |
| Tenancy | 6 |

## Tutorial 5. Practice with example data

This starts a **second, empty MySQL server** on port 3399. It has its own folder and never touches your real database. Here you may change and break anything. The same server is needed to run the tests.

**Start it**

1. Prepare its folder:
   ```powershell
   $bin = "C:\Program Files\MySQL\MySQL Server 9.7\bin"
   & "$bin\mysqld.exe" --no-defaults --initialize-insecure --datadir="$env:TEMP\dams-practice"
   ```
2. Start the server. The terminal stays busy, so leave it open:
   ```powershell
   & "$bin\mysqld.exe" --no-defaults --datadir="$env:TEMP\dams-practice" --port=3399 --bind-address=127.0.0.1 --mysqlx=OFF --console
   ```
   It is ready when a line says `ready for connections`.
3. Open a **second terminal** and run the tests. They take less than a minute and leave the example data behind:
   ```powershell
   node database/tests/run.js
   ```
   Every part should say `failed: 0`.

   The tests of the program itself (`npm.cmd test`) use the same server. Run the two one after the other, not together: the database tests delete and make again the MySQL roles that the other tests are using.
4. Open the example database. This server has no password:
   ```powershell
   $bin = "C:\Program Files\MySQL\MySQL Server 9.7\bin"
   & "$bin\mysql.exe" --no-defaults --commands -h 127.0.0.1 -P 3399 -u root dams_test
   ```

**Who lives where?**

```sql
SELECT p.full_name AS tenant, r.room_number, b.label AS bed, s.starts_on
FROM stays s
JOIN tenancies n ON n.id = s.tenancy_id
JOIN tenants t ON t.id = n.tenant_id
JOIN people p ON p.id = t.person_id
LEFT JOIN beds b ON b.id = s.bed_id
JOIN rooms r ON r.id = COALESCE(s.room_id, b.room_id)
WHERE s.ended_on IS NULL AND s.voided_at IS NULL
ORDER BY s.id;
```

| tenant | room_number | bed | starts_on |
|---|---|---|---|
| maria | 305 | NULL | 2027-01-31 |
| dina | 106 | NULL | 2027-01-31 |
| gina | 201 | Bed D | 2027-03-10 |

`NULL` means empty. Maria and Dina rent a whole room, so they have no bed.

**What does Maria still owe?**

```sql
SELECT b.bill_number, b.bill_type,
  (SELECT SUM(l.amount) FROM bill_lines l WHERE l.bill_id = b.id) AS total,
  (SELECT COALESCE(SUM(a.amount), 0) FROM allocations a WHERE a.bill_id = b.id) AS paid
FROM bills b
JOIN stays s ON s.id = b.stay_id
JOIN tenancies n ON n.id = s.tenancy_id
JOIN tenants t ON t.id = n.tenant_id
JOIN people p ON p.id = t.person_id
WHERE p.full_name = 'maria' AND b.voided_at IS NULL
HAVING paid < total
ORDER BY b.id;
```

| bill_number | bill_type | total | paid |
|---|---|---|---|
| B-2027-5 | damage | 150.00 | 0.00 |
| B-2027-9 | rent | 4500.00 | 0.00 |
| B-2027-10 | utility | 100.00 | 0.00 |

**How much credit is left from one payment?**

```sql
SELECT p.receipt_number, p.amount AS paid, SUM(a.amount) AS used, p.amount - SUM(a.amount) AS credit_left
FROM payments p
JOIN allocations a ON a.payment_id = p.id
WHERE p.receipt_number = 'R-2027-4'
GROUP BY p.id, p.receipt_number, p.amount;
```

| receipt_number | paid | used | credit_left |
|---|---|---|---|
| R-2027-4 | 1500.00 | 1000.00 | 500.00 |

**Try to break a rule.** MySQL refuses each of these:

| Try this | MySQL answers |
|---|---|
| `UPDATE payments SET amount = -5 WHERE receipt_number = 'R-2027-4';` | Error 3819: `chk_payments_amount` is violated |
| `DELETE FROM people WHERE full_name = 'maria';` | Error 1451: other rows still need her |
| `INSERT INTO bill_lines (bill_id, description, amount) VALUES (999, 'Rent', 100);` | Error 1452: bill 999 does not exist |
| `INSERT INTO roles (name) VALUES ('cashier');` | Error 1062: that role already exists |
| `UPDATE settings SET deposit_default_months = 3;` | Error 3819: the deposit is at most 2 months |

**Stop it**

1. Type `exit` to leave the `mysql>` prompt.
2. Stop the practice server. The first terminal is free again:
   ```powershell
   & "$bin\mysqladmin.exe" --no-defaults -h 127.0.0.1 -P 3399 -u root shutdown
   ```
3. Wait a few seconds, then delete its folder:
   ```powershell
   Remove-Item -Recurse -Force "$env:TEMP\dams-practice"
   ```

## Tutorial 6. Change the tables

Every change is a **new numbered file** in `database/migrations/`. Never edit a file that was already used, because databases that used the old version would not get the change.

**The steps**

1. **Decide the rule first.** If the change adds or changes a rule of DAMS, update the module document, such as [money.md](money.md).
2. **Write the new file** with the next number, such as `032_add_note_to_rooms.sql`. One file does one thing. See the three examples below.
3. **Update the documents:** the table in its detail document. For a new table, also the [table list](#table-list).
4. **Test it.** Start the practice server ([Tutorial 5](#tutorial-5-practice-with-example-data)) and run `node database/tests/run.js`.
5. **Back up** your real database ([Tutorial 7](#tutorial-7-back-up-and-restore)).
6. **Use it:** `npm.cmd run migrate`.
7. **Commit** the file, the tests and the documents together.

You can also describe the change to an AI assistant and ask it to follow this tutorial.

The next three files are only examples. They are not part of DAMS.

**Example A. Add a column.** File `032_add_note_to_rooms.sql`:

```sql
-- A short note about a room, such as "near the stairs".
ALTER TABLE rooms ADD COLUMN note VARCHAR(255) NULL AFTER sex_setting;
```

`NULL` lets the column be empty, because older rooms have no note yet. The daily login may change every column of `rooms`, so nothing else is needed. If the detail document lists only some columns after "Daily login may", such as for `bills`, also give the right to change the new one:

```sql
GRANT UPDATE (note) ON bills TO 'dams_app';
```

**Example B. Add a row to a fixed list.** File `033_add_id_type_company_id.sql`. The first line must begin with `-- Starting rows`, because the tests look for it:

```sql
-- Starting rows: one more kind of valid ID.
INSERT INTO id_types (name) VALUES ('Company ID');
```

**Example C. Add a table.** File `034_create_room_photos.sql`:

```sql
-- Details: docs/database-properties-and-rooms.md

-- One photo of a room.
CREATE TABLE room_photos (
  id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  room_id BIGINT UNSIGNED NOT NULL,
  file_id BIGINT UNSIGNED NOT NULL,
  created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  CONSTRAINT pk_room_photos PRIMARY KEY (id),
  CONSTRAINT uq_room_photos_file_id UNIQUE (file_id),
  CONSTRAINT fk_room_photos_rooms FOREIGN KEY (room_id) REFERENCES rooms (id) ON DELETE RESTRICT ON UPDATE RESTRICT,
  CONSTRAINT fk_room_photos_files FOREIGN KEY (file_id) REFERENCES files (id) ON DELETE RESTRICT ON UPDATE RESTRICT
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

GRANT SELECT, INSERT ON room_photos TO 'dams_app';
```

A new table also needs two things, and the tests fail until both are done:

- **A heading in its detail document,** written like the other tables, with the line "Daily login may". The tests compare that line with the `GRANT`.
- **At least two example rows** in `database/tests/examples.js`, so the tests can check its rules:
  ```js
  await ins('room_photos', { room_id: R.r305, file_id: await file() });
  await ins('room_photos', { room_id: R.r105, file_id: await file() });
  ```

**Careful:** removing a column or a table deletes its data forever. Back up first.

## Tutorial 7. Back up and restore

**Back up**

```powershell
$bin = "C:\Program Files\MySQL\MySQL Server 9.7\bin"
New-Item -ItemType Directory -Force "$HOME\dams-backups"
$file = "$HOME\dams-backups\dams-2026-12-29.sql".Replace('\','/')
& "$bin\mysqldump.exe" -u root -p --single-transaction --set-gtid-purged=OFF --result-file="$file" dams
```

Use today's date in the file name. No message after the password means that it worked.

**Restore into a new database,** so the current one stays untouched until you have checked the copy:

```powershell
& "$bin\mysql.exe" -u root -p -e "CREATE DATABASE dams_restored CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci"
& "$bin\mysql.exe" --commands -u root -p dams_restored -e "source $file"
```

To let DAMS use the copy, write `DB_NAME=dams_restored` in `.env` and start DAMS again.

- Keep backups **outside the project folder**, so they never go to GitHub.
- A backup contains everything in the database, including personal details. This simple backup is **not encrypted**, so it is only for development with invented data. The rules for real use are in [foundation.md](foundation.md#backups).
- It does not contain uploaded files or MySQL logins and roles.

**DAMS also makes its own backups.** When `BACKUP_PASSWORD` is filled in in `.env`, DAMS saves the database and the uploaded files every night, encrypted. To go back to one of them, stop DAMS and run this with the date of the backup:

```powershell
npm.cmd run restore -- 2026-12-29
```

It first checks the backup and saves the data of now, and asks before it replaces anything.

## Tutorial 8. Start over with an empty database

**This deletes everything in `dams`.** Do it only during development, while all data is invented.

1. Back up first if you may need anything ([Tutorial 7](#tutorial-7-back-up-and-restore)).
2. Delete the database:
   ```powershell
   $bin = "C:\Program Files\MySQL\MySQL Server 9.7\bin"
   & "$bin\mysql.exe" -u root -p -e "DROP DATABASE dams"
   ```
3. Create it again:
   ```powershell
   npm.cmd run migrate
   ```

## Tutorial 9. Use the limited login (later)

Do this before DAMS has real data. Afterwards, even a mistake in the code cannot delete a payment.

1. Open the database as in [Tutorial 3](#tutorial-3-look-at-the-tables-in-the-terminal) and create the login with a new password:
   ```sql
   CREATE USER 'dams_daily'@'localhost' IDENTIFIED BY 'a new password' DEFAULT ROLE 'dams_app';
   ```
2. In `.env`, write `DB_USER=dams_daily` and the new password. Start DAMS again.
3. **From then on, migrations need the main login,** because the limited one may not change tables:
   ```powershell
   $env:DB_USER = 'root'
   $env:DB_PASSWORD = Read-Host 'MySQL root password'
   npm.cmd run migrate
   Remove-Item Env:DB_USER, Env:DB_PASSWORD
   ```
   The password is visible while you type it here, so make sure nobody is watching.

The nightly removal of old data gets its own login in the same way: `CREATE USER 'dams_night'@'localhost' IDENTIFIED BY 'another new password' DEFAULT ROLE 'dams_removal';`. Write it in `.env` as `DB_REMOVAL_USER` and `DB_REMOVAL_PASSWORD`. Restoring a backup needs the main login too, like migrations.

## When something goes wrong

| Message | Meaning | What to do |
|---|---|---|
| `npm.ps1 cannot be loaded because running scripts is disabled` | PowerShell blocks `npm` | Type `npm.cmd` instead |
| `Access denied for user 'root'@'localhost'` | Wrong or empty password | Check `DB_PASSWORD` in `.env`. Put it between single quotes and save the file |
| `ECONNREFUSED`, or `MySQL is not running` | The MySQL service is stopped | Open **Services** from the Start menu, find **MySQL97** and click **Start** |
| `The term 'mysql' is not recognized` | Windows does not know where MySQL is | Use `& "$bin\mysql.exe"`, and type the `$bin = ...` line first |
| Error 1064 after `exit` or `source` | MySQL 9.7 switches these commands off | Add `--commands` when you open `mysql.exe` |
| The `msstore` source asks you to agree to terms | `winget` also wants to search the Microsoft Store | Type `Y`. Or type `N` and add `--source winget` to the command |
| The shortcut "MySQL Workbench 8.0 CE" does not open | It belongs to the old, removed Workbench | Delete it and use the shortcut "MySQL Workbench" |
| `032_... failed` during migrate | That file has a mistake. The files before it were used | Read the message. The file is not recorded yet, so you may still correct it. First remove what it already created, or [start over](#tutorial-8-start-over-with-an-empty-database) if all data is invented |

**MySQL error numbers**

| Number | Meaning |
|---|---|
| 1062 | This value must be unique, and it already exists |
| 1451 | Other rows still point to this row, so it cannot be deleted |
| 1452 | This row points to something that does not exist |
| 3819 | The value breaks a rule, named in the message |
| 1048 | A required column is empty |
| 1142, 1143 | This login may not do that |
| 1205 | Another connection has an unfinished change on this row. Run `COMMIT;` or `ROLLBACK;` there, such as in Workbench |

---

# Part 3. Proof

## Test results

Tested on December 29, 2026 on a temporary MySQL 9.7.4 server, which was deleted afterwards. The tests start from an empty database and use the migration files. To run them again: `node database/tests/run.js`.

| Test | Result |
|---|---|
| All 31 migration files, in order, on an empty database | Applied. The 103 tables are the same as the tested design |
| Foundation tables: 228 checks | All passed |
| The other 76 tables: 475 checks, with 330 rows from the worked examples | All passed |
| Starting rows, login rights and login library: 1,398 checks | All passed. The rights match the documents column by column |
| Every constraint refused a wrong row | 571 of 573. The other two are helper keys that contain `id`, so they cannot be broken |
| Several people at once: one bed, one credit, one transfer, bill numbers | No double booking, no money used twice, no repeated number |
| Numbers of the worked examples: income, collections, Money Held, deposit return, late correction, final cost | Same as in the documents |
| The migrate command (`npm run migrate`): a new database, a second run, DAMS started first, a wrong file | Passed. A wrong file stops the run and is not recorded |
| Three mistakes made on purpose in the migration files | All three were found |

Not tested: speed with a large amount of data. The program has its own tests (`npm.cmd test`).

## Design audit

| Question | Answer |
|---|---|
| Is every fact stored once? | Yes, except the snapshots and markers listed in each document |
| Does any table store a parent's parent? | `rooms` keeps its building, and a foreign key prevents disagreement. The two logs keep the building as a snapshot |
| Are there lists inside a column, or numbered columns? | No. Only "before and after" in the log is JSON |
| Does every table have a primary key, and every foreign key a stated rule? | Yes: 103 primary keys and 256 foreign keys |
| Is every `UNIQUE` with an empty column safe? | Yes. The column that can be empty comes first, and a query confirmed that no foreign key uses such an index |
| Does every amount and date range have a CHECK? | Yes, except dates compared with today, which a CHECK cannot do |
| Is every rule in a rule map? | Yes. A script compared every heading of the six module documents |
