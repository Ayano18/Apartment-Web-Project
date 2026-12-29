# Audit

Answer each line with the table or constraint that proves it. "Yes" alone is not an answer. Fix failures before showing the user, and report any that cannot be fixed.

## Part 1. Design

**One fact, one place**
- [ ] Every non-key column depends on the whole key and on nothing else
- [ ] No column can be calculated from other rows, except snapshots, each marked with its reason
- [ ] No table stores a parent's parent, such as a building on a row that already has a bed
- [ ] No two tables describe the same thing, including tables of other groups in `docs/database.md`
- [ ] No lists inside a column and no numbered columns

**Keys and rules**
- [ ] Every table has a primary key, and every natural key has a UNIQUE
- [ ] Every foreign key has a matching type, its own CONSTRAINT line, and stated `ON DELETE` and `ON UPDATE`
- [ ] Every UNIQUE with a nullable column was checked against the live-key pattern
- [ ] Every amount, percentage and date range has a CHECK, or a reason it cannot
- [ ] Foreign keys form no circle

**DAMS**
- [ ] Every rule in the group's doc is in the rule map, and each constraint named there exists
- [ ] Every table and column traces to a doc heading. Extras are removed or approved by the user
- [ ] Every item in the retention table of `docs/foundation.md` can be blanked without breaking a constraint
- [ ] Every "all or nothing" or "only one" rule names its transaction, lock or UNIQUE
- [ ] The names match the terms used in the docs

## Part 2. Test on a throwaway server

Use a temporary MySQL server with its own folder and port, never the user's own MySQL service or the `dams` database. Set `W` to a new folder inside the session scratchpad, as a `C:/...` path. Git Bash:

```bash
W="C:/.../scratchpad/dams-db-test"; B="/c/Program Files/MySQL/MySQL Server 9.7/bin"; mkdir -p "$W"
"$B/mysqld.exe" --no-defaults --initialize-insecure --datadir="$W/data"
"$B/mysqld.exe" --no-defaults --datadir="$W/data" --port=3399 --bind-address=127.0.0.1 --mysqlx=0 --skip-log-bin > "$W/server.log" 2>&1 &
DB() { "$B/mysql.exe" --no-defaults -h127.0.0.1 -P3399 -uroot "$@"; }
for i in $(seq 30); do DB -e "SELECT 1" >/dev/null 2>&1 && break; sleep 1; done   # wait for it to start
DB -e "CREATE DATABASE dams_test CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci"
for f in database/migrations/*.sql; do echo "$f"; DB dams_test < "$f" || break; done
# when finished
"$B/mysqladmin.exe" --no-defaults -h127.0.0.1 -P3399 -uroot shutdown
```

If the installed server folder has another version number, use that. If port 3399 is taken, choose a free one.

1. **Foreign keys exist:** count them in `information_schema.referential_constraints` and compare with the design. This catches ignored inline references. Then run this query, which must return nothing. A row means that a foreign key uses an index with a column that can be empty, so MySQL may skip its check:
   ```sql
   SELECT k.table_name, s.index_name, s2.column_name
   FROM information_schema.key_column_usage k
   JOIN information_schema.statistics s ON s.table_schema = k.table_schema AND s.table_name = k.table_name
     AND s.column_name = k.column_name AND s.seq_in_index = 1
   JOIN information_schema.statistics s2 ON s2.table_schema = s.table_schema AND s2.table_name = s.table_name
     AND s2.index_name = s.index_name AND s2.seq_in_index > 1 AND s2.nullable = 'YES'
   WHERE k.table_schema = 'dams_test' AND k.referenced_table_name IS NOT NULL;
   ```
2. **Good rows are accepted:** normal cases plus the edge cases in the doc's "Worked examples".
3. **Bad rows are rejected:** at least one per constraint in the rule map. Run each statement alone and compare the error: 1062 duplicate, 1452 missing parent, 1451 parent in use, 3819 CHECK, 1048 missing value. A bad row that is accepted is a design failure.
4. **Lock patterns:** run the same booking from several connections at once and confirm that only one is saved.
5. **Core questions:** write the three queries the group needs most, such as a tenant's balance, and check the answers by hand.

`node database/tests/run.js` runs these checks on the throwaway server, starting from the migration files. After a change, add the new good rows to `database/tests/examples.js` and the new rejected rows to `modules.js` or `foundation.js`, then run it again.
