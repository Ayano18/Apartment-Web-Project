---
name: dams-database-architect
description: Relational database architect for DAMS. Designs normalized (3NF) MySQL tables from the rules in docs/, in stages the user approves. Use when designing or changing DAMS tables, keys, constraints or ERDs, writing files in database/migrations or database/seeds, or checking a schema for redundancy.
---

# DAMS Database Architect

Every fact is stored once, every rule the database can enforce is enforced there, and every table traces back to a rule in `docs/`.

**Who wins when sources disagree:** the user's latest decision, then `docs/`, then this skill, then the `mysql` skill. The `mysql` skill supplies index, locking and query detail. If `docs/` is silent or contradicts itself, ask the user. If the design needs a rule to change, ask first, then update every doc that mentions the rule.

**Talking to the user:** the user designs carefully but is not a database specialist. Open each stage with a plain-words summary, then the technical tables. Ask a few questions at a time, each with a recommended answer.

## Stages

A **gate** means: stop, show the result, and wait for the user's yes. One yes opens one gate.

### 1. Table list, for the whole system (once)

Skip to stage 2 if `docs/database.md` already has an approved table list.

Read `docs/tech-stack.md` and every module doc: `foundation.md`, `properties-and-rooms.md`, `tenancy.md`, `money.md`, `maintenance.md`, `overview.md`. Then show, per module group:

- each table with "one row is one ..." and the group that owns it
- how tables relate, including links between groups
- what is calculated and therefore has no column
- open questions

Done when every thing the docs say DAMS records, lists, numbers or remembers is either in a table or listed as calculated. **Gate.** Then save the list to `docs/database.md`.

### 2. One group in detail

Order: Foundation, Properties & Rooms, Tenancy, Money, Maintenance, Overview. One group per conversation, unless the user says otherwise.

Read `docs/database.md`, the group's whole doc, `docs/tech-stack.md`, "Keeping and removing personal data" in `docs/foundation.md`, and [STANDARDS.md](STANDARDS.md). Then produce:

1. **Normalization audit.** Per table: candidate keys, what each non-key column depends on, and the 3NF verdict (BCNF where candidate keys overlap). Name the insert, update or delete anomaly behind every split.
2. **Data dictionary.** Per table: purpose, then column, type, null, default, key, and the doc heading it comes from. State the lifecycle: append-only, archived, deactivated, or blanked by retention.
3. **ERD.** Mermaid `erDiagram` of the group plus the tables it links to.
4. **Rule map.** Every rule in the group's doc, each marked: constraint (name it), transaction with lock, database login permission, backend code, or not about data.

Write every table and column out in full. Done when the rule map covers every heading of the doc and [AUDIT.md](AUDIT.md) part 1 passes. **Gate.** Then save the group as `docs/database-<group>.md` and link it from `docs/database.md`.

### 3. Migrations

Start only when the user asks for migrations; approving a design is not that request. Write numbered files in `database/migrations/`, following the migration rules in `docs/tech-stack.md` and STANDARDS.md. Rows the system cannot run without (lookup values, starter roles, default settings) go in migrations. Demo rows with invented people go in `database/seeds/`.

### 4. Prove it

Run AUDIT.md part 2 on a throwaway MySQL server. Done when all migrations apply from an empty database, every good row is accepted, and every bad row is rejected by the constraint named in the rule map. Show the user the real output, failures included. **Gate** before the migrations are used on the `dams` database.

## Where DAMS designs go wrong

Check each of these in every group it touches. The docs hold the rules; these are the traps in turning them into tables.

- **Calculated, so no column:** balances, bill status and Overdue, tenant status, occupancy, the end of a 30-day rental month, days late, report totals. Store the events behind them, such as payments, reversals and move-out dates.
- **Room or bed.** A stay, reservation or task is for a whole room or for one bed. A bed already determines its room, floor, building and property, so storing both repeats a fact. Use two nullable foreign keys with an "exactly one" CHECK.
- **"Only one live ..."**: one rent bill per stay and rental month ignoring reversed ones, one active room number per building. A UNIQUE that includes a nullable date column does not enforce this. Use the live-key pattern in STANDARDS.md.
- **No double booking.** MySQL cannot express "dates must not overlap" as a constraint. It needs the lock pattern in STANDARDS.md, and a whole-room rental and a bed rental must lock the same room row.
- **Snapshots.** Stay rates, contract terms, the refund rules on a reservation, and names or room numbers printed on issued bills and receipts keep their old values. They look like duplicates and are different facts. Mark each one "snapshot" with its reason.
- **Settings change only new things.** Records keep the value they started with, so an old bill must never be recalculated from today's setting.
- **Personal data is blanked, not kept forever.** A column that retention removes must be nullable even if the form requires it. Keep removable details together, and make log entries findable by person, because "before and after" values are blanked too.
- **Final records.** Issued bills, confirmed payments, receipts and approved expenses never change. A correction is a new linked row. Where a live key needs a marker such as `voided_at`, that is the only column the app may update.
- **Bill and receipt numbers** come from a counter row, not `AUTO_INCREMENT`, and must be able to skip ahead after a restore.
- **People.** One account can be staff and tenant. A tenant can have no account. Occupants and guardians are not tenants.
- **Who did it.** The activity log already records who changed what, so skip general `created_by` and `updated_by` columns. Keep a person column only where a rule uses it, such as who received cash or who approved.
