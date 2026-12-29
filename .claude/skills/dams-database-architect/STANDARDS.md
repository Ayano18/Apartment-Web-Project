# Table standards

DAMS uses MySQL 9.7 LTS. Patterns marked **tested** were run on 9.7.4 on December 29, 2026.

## Keys and foreign keys

- Every table has a primary key: `id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT`. Pure junction tables use a composite primary key of their two foreign keys. Use `BIGINT UNSIGNED` for every id, so foreign key types always match.
- Natural keys (email, room number in a building, bill number) get a UNIQUE as well.
- Write each foreign key as its own `CONSTRAINT ... FOREIGN KEY` line. An inline `column ... REFERENCES table(id)` gets an automatic name on 9.7 and is silently ignored on 8.0 (**tested** on both).
- State `ON DELETE` and `ON UPDATE` on every foreign key. The DAMS default is `RESTRICT` for both, because nothing is deleted. Any other choice needs a written reason.
- A column used in a CHECK cannot have a foreign key with `SET NULL` or `ON UPDATE CASCADE` (**tested**: error 3823).
- Foreign keys point one way. Break a circle by dropping the side that can be found with a query.

## Columns

| Data | Type |
|---|---|
| Money | `DECIMAL(12,2)`. MySQL rounds extra decimals without an error (**tested**), so round once in the calculation |
| Percentages | `DECIMAL(5,2)`. Utility rates and meter readings need more decimals: choose per column and say why |
| Calendar dates | `DATE` |
| Moments | `DATETIME`, in Asia/Manila time |
| Yes or no | `TINYINT(1) NOT NULL DEFAULT 0`, named `is_...` or `has_...` |
| Short text | `VARCHAR(n)` sized to the real data. `TEXT` only when there is no sensible limit |
| Password hash | `VARCHAR(255)` |
| Invitation, reset and device tokens | Store only a hash |
| Uploaded files | The private path and file details, never the file itself |

- `NOT NULL` by default. Give the reason for every nullable column: optional, not yet happened, or blanked by retention.
- Fixed and admin-managed lists are lookup tables. If code depends on a value, add a stable `code` column. An `ENUM` needs a written reason.
- One value per column. No comma lists, no `phone1, phone2`, and no JSON for data with a known shape. The log's "before and after" may be JSON.
- `created_at` on every table. `updated_at` only on tables whose rows may change.
- A CHECK passes when its result is NULL, and cannot use today's date (**tested**: error 3814). Rules about "today" belong in backend code.

**Time zone:** each database connection runs `SET time_zone = '+08:00'`. The name `'Asia/Manila'` fails on a default Windows install (**tested**: error 1298). The Philippines has no daylight saving time, so the offset is safe.

## Names

- lowercase `snake_case`; plural table names; `id`; foreign keys as `<singular>_id`, or a role such as `approved_by_user_id`
- `pk_<table>`, `fk_<child>_<parent>` (add the role if there are two), `uq_<table>_<columns>`, `chk_<table>_<rule>`, `idx_<table>_<columns>`
- `ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci`

## Indexes

InnoDB indexes every foreign key by itself. Add another index only for a query named in the docs, such as searching the activity log by person, date, building, module or action. Drop an index that is the left part of a longer one. For column order, read the `mysql` skill's `composite-indexes` reference.

## Patterns

**Live key: only one live row (tested).** The generated column is NULL for closed rows, and UNIQUE ignores NULLs.

```sql
active_room_number VARCHAR(20) GENERATED ALWAYS AS
  (IF(archived_at IS NULL, room_number, NULL)) VIRTUAL,
CONSTRAINT uq_rooms_active_number_building UNIQUE (active_room_number, building_id)
```

**The live column comes first (tested).** MySQL 9.7.4 skips the parent check on insert when the index a foreign key uses also holds an empty column. With `(building_id, active_room_number)`, an archived row whose building does not exist can be saved. A second index on the foreign key column did not help. Live column first makes MySQL give the foreign key its own index. The same applies to any index that starts with a foreign key column: every other column in it must be `NOT NULL`. AUDIT.md part 2 has a query that finds this.

`UNIQUE (room_number, archived_at)` looks right but allowed two active copies. Restoring a row whose number is taken is also blocked, so the backend must handle error 1062.

**Exactly one of two (tested).**

```sql
CONSTRAINT chk_stays_room_or_bed CHECK ((room_id IS NULL) <> (bed_id IS NULL))
```

**No overlap: lock, check, insert (tested).** Without the lock, three simultaneous bookings of one bed were all saved. With it, one was.

```sql
START TRANSACTION;
SELECT id FROM rooms WHERE id = ? FOR UPDATE;          -- first statement; always the room row
SELECT id FROM stays WHERE ... dates overlap ... FOR UPDATE;
-- no rows: INSERT, then COMMIT. Otherwise ROLLBACK.
```

The overlap check needs its own `FOR UPDATE`. A plain `SELECT` can read an old snapshot and miss a booking that was just saved (**tested**).

**Numbers in order (tested).** One row per series and year in a counter table. Increase it in the same transaction as the bill or receipt, so a rollback leaves no gap.

**Double click (tested).** The page sends one `request_key` per form. A UNIQUE on it rejects the second save.

**Permissions protect final records (tested).** Grant per table. A `dams.*` grant cannot be narrowed later for one table (error 1147).

```sql
GRANT SELECT, INSERT, UPDATE (voided_at) ON bills TO 'dams_app';   -- the only column it may change
```

`SELECT ... FOR UPDATE` fails on a table where the login has only SELECT and INSERT, so lock a parent row it may update. The retention job uses its own login.

## Migrations

- Each statement such as `CREATE TABLE` commits by itself (**tested**), so a failed file stays half applied. Keep files small, one purpose each, parents before children.
- Files contain no `CREATE DATABASE` or `USE`. The migrate command chooses the database, which lets the same files run on a test server.
- `sessions` (from `express-mysql-session`) and `migrations` are tool tables. Create them in migrations and keep the column layout the library expects.
- A migration that adds a table also gives `dams_app` its rights to it, and `docs/database-<group>.md` lists the same rights. `node database/tests/run.js` compares the two.
- A file with starting rows begins with `-- Starting rows`.
