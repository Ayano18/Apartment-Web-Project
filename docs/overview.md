# Overview Modules: Dashboard and Reports

The complete design of the two Overview modules of DAMS (Dormitory and Apartment Management System), as of December 29, 2026.

**Status:** design final for now, approved by the project owner on December 29, 2026. It may be revised later. Nothing in these modules has been built yet. One tax question still needs an accountant; see [Still needs advice](#still-needs-advice). This document includes every fix from the [design review](design-review.md).

## Summary

- **Overview has two modules.** The **Dashboard** shows what is happening now and what needs attention. **Reports** show what happened during a period.
- **Both only display information.** Other modules record it, and Overview calculates every number from those records.
- **The Dashboard is one page of ten cards.** Each person sees only the cards their access allows.
- **There are seven fixed reports:** Income and Expenses, Collections, Unpaid Balances, Money Held, Occupancy, Maintenance and Admin Review.
- **Income is money received and earned.** Money held for others, such as deposits, is always shown separately.
- **Past money reports never change.** Corrections appear on the day they are made.
- **The only action is marking an Admin Review item as Reviewed.** It never changes the original record.

## Background

Read this section first if you are new to the project, whether you are a person or an AI assistant.

DAMS is a web system for owners of dormitories and apartments in the Philippines. It is a student capstone project. Each owner has their own installation. The technology and coding rules are in [tech-stack.md](tech-stack.md).

Overview only shows information that other modules record:

| Information | Document |
|---|---|
| Bills, payments, deposits, credits and expenses | [money.md](money.md) |
| Tenants, stays and contracts | [tenancy.md](tenancy.md) |
| Rooms, beds and reservations | [properties-and-rooms.md](properties-and-rooms.md) |
| Repair and cleaning tasks | [maintenance.md](maintenance.md) |

### Users

| User | What they can do |
|---|---|
| **Admin** | The owner or a business partner. Every admin can open every module |
| **Staff** | Access comes from the roles an admin gives them, and only for their assigned buildings. A person can hold several roles. The starter roles are Front Desk, Cashier, Management, Maintenance and Cleaning |
| **Tenant** | Has no access to Overview. Monthly tenants may have a portal account with its own Home page |

Management is a staff supervisor, such as a caretaker. It is not an admin.

### Approval areas

Major changes are approved by an admin who covers the matching area: **Financial**, **Property** or **Tenancy**. An admin who covers an area may approve their own request, and it is marked "self-approved". Some money requests always need a second admin; see [foundation.md](foundation.md#sensitive-money-needs-a-second-admin).

### Terms

| Term | Meaning |
|---|---|
| **Card** | One box on the Dashboard, showing a number, a short list or a chart |
| **Official date** | The day money becomes final in DAMS: a payment is recorded or confirmed, or an expense is approved |
| **Real date** | The day the money was actually paid. It decides whether a bill is Overdue |
| **Income** | Money the owner has received and earned. See [When money counts](#when-money-counts) |
| **Money Held** | Money the owner is holding that is not theirs, or not theirs yet |
| **Shared cost** | An expense that belongs to the whole business, not to one building or property |
| **Reversal** | A separate entry that cancels a wrong bill or payment. The original stays visible |
| **Credit** | An amount in the tenant's favor, used on a later bill |
| **Stay** | One tenant in one room or bed, with a start date, an end date and a saved rate |
| **Daily guest** | A person who rents a bed per night. They have no contract |
| **Payment proof** | A screenshot of a GCash or bank payment, waiting for someone to check the real account |
| **Overdue** | A label DAMS puts on a bill that is still unpaid after the allowed days |
| **Uncollectible** | A former tenant's unpaid balance that an admin marked as unlikely to be paid, with Financial approval |
| **Rental month** | Exactly 30 days, counted from the tenant's move-in date, or from the reserved date if they arrive later |
| **Voided stay** | A stay that was marked as wrong, with a reason and Tenancy approval |

### Using this document

- The project owner agreed to the rules in this document. Do not change a rule without asking them.
- If something is not covered here, ask instead of guessing.
- If this document and the code disagree, ask which one is right.

## Purpose

| Module | The question it answers |
|---|---|
| **Dashboard** | What is happening now, and what needs my attention? |
| **Reports** | What happened during this period? |

## How information reaches Overview

```
Billing, Utilities, Payments, Expenses ──┐
Properties & Rooms, Room Assignments ────┤
Maintenance ─────────────────────────────┼──→ Dashboard (now)
Approvals ───────────────────────────────┘    Reports (a period or a date)
```

Information moves in one direction. To correct a wrong number, correct the record in the module that owns it. Overview then shows the result.

## Scope

**Included**

- One Dashboard made of cards
- Seven fixed reports
- Comparison with the previous period
- Printing and CSV export
- Marking Admin Review items as reviewed

**Handled by other modules**

| Topic | Module |
|---|---|
| Entering or correcting any record | The module that owns the record |
| Approving or rejecting requests | Approvals |
| Alerts and daily reminder lists | Notifications |
| The tenant's Home page | Tenant Portal |
| The full history of every action | Activity Log |

**Not included**

- A tool for building custom reports
- A separate dashboard for each role
- Tax computation
- Closing a month by hand
- Splitting shared costs between buildings

## Rules for both modules

1. **View only.** Overview never changes a record of another module. Its only action is marking an Admin Review item as [Reviewed](#admin-review).
2. **Nothing is typed in.** Every number is calculated from the real records.
3. **Every number can be checked.** Clicking it opens the records behind it.
4. **Access is checked by the server.** People see only what their permissions and assigned buildings allow.
5. **Reports use calendar periods**, not 30-day rental months.

---

# When money counts

These rules apply to every money number in the Dashboard and Reports.

## Which date is used

Money counts on its **official date**. The real date is shown beside it and still decides whether a bill is Overdue.

Because of this, past money reports never change. A correction made in February appears in February, even if the mistake was in January.

## What counts as income

Income counts when money is **received**, not when a bill is issued. The total billed is shown separately.

| Money | When it becomes income |
|---|---|
| Rent, utility and damage payments | On the official date of the payment |
| Reservation payment | On move-in or check-in day. Until then it is in Money Held |
| Reservation cancelled late | Only the part the owner keeps, on the day of the cancellation |
| Deposit | Only the part kept at move-out for unpaid bills or damage |
| Unidentified payment | After an admin matches it to a tenant |
| Opening records | Never. A later payment of an old balance counts on its official date |
| Owner added money | Never |
| Uncollectible balance | Never, unless the tenant later pays |

Refunds and reversals reduce income on the day they are made.

### Credit

Credit used on a bill counts as income only if real money was behind it. Each example uses a ₱3,000 rent bill:

| Credit from | Example | Income |
|---|---|---|
| The tenant's extra money | Ana paid ₱500 too much last month, and pays ₱2,500 now | ₱3,000. The ₱500 was not counted before |
| A repair the tenant paid for | Ana paid a plumber ₱800, and pays ₱2,200 now | ₱3,000. The ₱800 is also an expense, so ₱2,200 is left |
| A room that could not be used | Ana gets ₱400 credit for a flooded room, and pays ₱2,600 now | ₱2,600. Nobody ever paid the ₱400 |

## What counts as an expense

- Only approved expenses count, on the day they are approved. If the actual cost is lower, the difference counts on the day it is entered.
- Emergency expenses that were paid but are still waiting for approval are on their own line, "Paid, not approved yet". They are not in the total, but the owner can see that the profit may be lower.
- Owner withdrawals are not expenses. They are shown separately.
- Moving cash to the bank, to an admin or to petty cash is a transfer, not an expense.

## Costs of one building

- A cost appears only in the report of the building it belongs to.
- The whole-business report subtracts everything, with shared costs on their own line.
- A single building's report shows admins a note, such as "Shared costs of ₱6,000 are not included".

## Money Held

| Kind | Leaves Money Held when |
|---|---|
| Deposits and their bank interest | They are returned, or part is kept for unpaid bills or damage |
| Credits | They are used on a bill or returned |
| Reservations not started | The stay starts or the reservation is cancelled |
| Unidentified money | It is matched to a tenant, or returned to its sender |

DAMS warns if an owner withdrawal would leave less than the total of all four. It is a warning, not a block.

---

# Dashboard

There is one Dashboard. Each person sees only the cards they have access to, so someone with two roles sees the cards of both on one page. The numbers are recalculated each time the page is opened or refreshed.

Cards have no settings of their own. Each one follows access the person already has, so custom roles work without extra setup.

| Group | Card | Who sees it |
|---|---|---|
| **Needs attention** | Approvals waiting | Admins. The ones they can decide are listed first |
| | Payment proofs waiting | Admins, and anyone allowed to confirm GCash and bank payments |
| | Overdue bills. Tenants with 2 or more unpaid rent bills are highlighted | Anyone who can open Unpaid Balances |
| | Emergency and late maintenance tasks | Anyone who works with tasks, showing only the tasks they can already see |
| | Items to review | Admins |
| **Today and coming up** | Today's move-ins, move-outs, check-ins and check-outs, including late ones | Anyone who can view Room Assignments |
| | Contracts ending soon: 30 days before the end, or 7 days for a 1-month contract | Anyone who can view Room Assignments |
| **Overall numbers** | Occupancy now | Anyone who can open the Occupancy report |
| | This month's income and expenses | Anyone who can open Income and Expenses |
| | Chart of the last 6 months of income and expenses | Anyone who can open Income and Expenses |

**What each starter role sees**

| Card | Admin | Management | Cashier | Front Desk | Maintenance, Cleaning |
|---|---|---|---|---|---|
| Approvals waiting | Yes | No | No | No | No |
| Payment proofs waiting | Yes | No | No | No | No |
| Overdue bills | Yes | Yes | Yes | No | No |
| Emergency and late maintenance tasks | Yes | Yes | No | Yes, without costs | Their own and unassigned tasks of their type |
| Items to review | Yes | No | No | No | No |
| Today's move-ins, move-outs, check-ins and check-outs | Yes | Yes | Yes | Yes | No |
| Contracts ending soon | Yes | Yes | Yes | Yes | No |
| Occupancy now | Yes | Yes | No | Yes | No |
| This month's income and expenses | Yes | No | No | No | No |
| Chart of the last 6 months | Yes | No | No | No | No |

This table follows from the starter roles' access. If an admin changes a role, its cards change too.

---

# Reports

## Contents

| Report | Shows | Time |
|---|---|---|
| **Income and Expenses** | Income by type: rent, utilities, daily stays, damage charges and kept reservation money. Refunds and corrections. Expenses by category. What is left. Emergency expenses paid but not approved yet, total billed, owner withdrawals and money the owner added are separate | Period |
| **Collections** | Each payment with its receipt number, method, receiver, real date and official date. Totals for each method. Refunds given | Period |
| **Unpaid Balances** | Each tenant's unpaid bills by days late: not yet due, 1–30, 31–60, 61–90 and over 90. Uncollectible balances are separate | One date |
| **Money Held** | The four kinds in [Money Held](#money-held) | One date |
| **Occupancy** | Percentages for beds and for whole rooms. Monthly and daily stays. Empty nights, and how many were due to maintenance | Period |
| **Maintenance** | Tasks finished, still open and late. Cost for each building and room | Period |
| **Admin Review** | Transactions and exceptions that an admin should check. See [Admin Review](#admin-review) | Period |

## Periods and comparison

- A period is a day, a month, a year or a custom date range.
- Reports can cover one building, one property or the whole business, within the buildings the person may see.
- Each period report shows the previous period and the difference, such as "₱90,000, up ₱10,000 from December".
- An unfinished month is compared with the same days of the month before, such as February 1–15 with January 1–15.
- For a past date, Unpaid Balances and Money Held show what DAMS had recorded by then.

A tenant's two rent payments can fall in the same calendar month, because rental months are 30 days. The report has a short note explaining this.

## Days late

Days late are counted from the day a bill is marked **Overdue**, which is day 1. Before that, the bill is under "not yet due", even if the asked payment date has passed. This way the report always matches the label on the bill. If a rejected payment proof delayed the label, the days are counted from the date the bill would normally have been marked.

For a rental month starting January 21, the tenant is asked to pay by January 20 and the bill becomes Overdue on January 26. If it is still unpaid on January 30, it is 5 days late.

The number is only information. DAMS has no late fees.

## Who can open each report

These are the starting settings. Admins can change them for any role, except that Admin Review is always admin-only.

| Report | Admin | Management | Cashier | Front Desk | Maintenance, Cleaning |
|---|---|---|---|---|---|
| Income and Expenses | Yes | No | No | No | No |
| Collections | Yes | Yes | Yes | No | No |
| Unpaid Balances | Yes | Yes | Yes | No | No |
| Money Held | Yes | No | No | No | No |
| Occupancy | Yes | Yes | No | Yes | No |
| Maintenance | Yes | Yes | No | No | No |
| Admin Review | Yes | No | No | No | No |

Two limits always apply:

- **Income and Expenses opened by staff** leaves out salaries, owner withdrawals and shared costs, and says "Not the full total". Only admins may see those amounts.
- **Collections hides a person's own cash total** until they submit their cash count. This includes admins. The count must be honest, so they cannot see the expected total first.

## Which past reports can change

| Reports | Can a past one change? |
|---|---|
| Income and Expenses, Collections, Unpaid Balances, Money Held | No. Corrections appear on the day they are made |
| Occupancy, Maintenance | Yes. They use the corrected facts, and each one shows the date it was made |

## Occupancy

**Occupied nights ÷ possible nights.** Ten beds for 30 nights is 300 possible nights. If 240 were occupied, occupancy is 80%.

- Beds and whole rooms have separate percentages, because one bed is not equal to one family unit.
- A tenant on a [temporary move](tenancy.md#temporary-move) is counted once, in the room where they sleep.
- Rooms and beds marked "Not available for rent" are left out.
- Rooms and beds marked "Under maintenance" stay in, so the owner sees what repairs cost in empty nights.

## Admin Review

It lists:

- Reversals
- Self-approved actions
- Transactions and tasks marked "same person"
- Emergency expenses and expenses marked "No receipt"
- Payments marked "Recorded late", and skipped paper receipt numbers
- Cash count differences and missing counts
- Voided stays
- Cancellations caused by the owner
- Warnings that an admin allowed, such as a tenant with an unpaid balance
- Other decisions an admin made alone:
  - Notice or move-out dates in the past
  - Deposits that are not the default, or kept at the old amount
  - "Different person" chosen for a record with a warning
  - Rent increases above the cap, or a second one within a year
  - A reported room confirmed as safe, or a "dangerous" room found not dangerous
  - Room meters confirmed above the company bill

An admin marks an item **Reviewed**, with an optional note. DAMS saves their name and the date. The original record does not change.

An admin cannot review their own item if there is another active admin. A lone admin can, and it is marked "self-reviewed".

## Printing and exporting

- Reports can be printed or saved as a CSV file, which opens in Excel. This needs the "export/print data" permission.
- The copy contains only what that person can see on screen.
- It shows the business name, period, building, who made it, and the date and time.
- Every print and export is recorded in the Activity Log, because the copy can contain tenants' names and debts.

---

# Functions

| Function | Who | Conditions |
|---|---|---|
| View the Dashboard | Admins and staff | Only the cards they have access to |
| Open a report | People whose role allows it | Staff: assigned buildings only |
| Choose a period, property or building | Anyone who can open the report | Staff: assigned buildings only |
| Print or export a report | Anyone who can open it and has the "export/print data" permission | Recorded in the Activity Log |
| Open the records behind a number | Anyone who can see the number | Only the records they may already see |
| Mark an item Reviewed | Admins | Not their own item, unless they are the only active admin |
| Change which role can open a report | Admins | Not Admin Review |

None of these needs approval.

# Main flows

### A GCash payment reaches the reports

1. Ana uploads a proof for her ₱3,000 rent. It appears in "Payment proofs waiting". Nothing counts as income yet.
2. An admin checks the real account and confirms the payment in Payments. That day is its official date.
3. The proof leaves the card, and Ana's bill leaves Overdue bills and Unpaid Balances if it was there.
4. The ₱3,000 now counts in Income and Expenses and appears in Collections.

### An expense reaches the reports

1. Leo requests ₱500 for a faucet in Building A. The request appears in "Approvals waiting". It does not count as an expense yet.
2. An admin who covers Financial approves it in Approvals. That day is its official date.
3. The ₱500 counts in the reports of Building A and of the whole business, and in the repair cost of that room.
4. If the expense is self-approved, or marked "Emergency" or "No receipt", it also appears in Admin Review.

### A wrong payment is corrected

1. A ₱500 payment made on January 28 was recorded as ₱5,000. The error is found on February 10.
2. The Cashier requests a reversal in Payments, and an admin who covers Financial approves it.
3. January's report does not change. February's report shows −₱5,000 and +₱500.
4. The reversal appears in Admin Review until an admin marks it Reviewed. After that, it stays on record as Reviewed.

### A cashier's shift

1. The Cashier opens the Dashboard and sees overdue bills, today's arrivals and departures, and contracts ending soon.
2. They receive cash in Payments. Collections lists the payments but hides the cash total of the current shift.
3. At the end of the shift, they submit their cash count. DAMS then shows the expected total.
4. A difference needs a reason, alerts the admins and appears in Admin Review.

### The front desk plans the day

1. The Front Desk opens the Dashboard and sees who arrives and leaves today, including anyone late.
2. They check the emergency and late tasks for rooms that may not be ready.
3. They open "Contracts ending soon" and ask those tenants whether they will renew or leave.
4. Each action, such as a check-in or renewal, is done in Room Assignments.

### An admin starts the day

1. The admin opens the Dashboard and sees 2 approvals waiting, 1 payment proof and 3 overdue bills.
2. They click "Approvals waiting", which opens the requests in Approvals, and decide them there.
3. They click "Items to review", check a "same person" payment, and mark it Reviewed.

### The owner checks the month

1. The owner opens Income and Expenses for January and the whole business.
2. They compare it with December and click a high repair cost to see the expenses behind it.
3. They open Money Held to see how much of their money belongs to others.
4. They print the report. DAMS records the print in the Activity Log.

# Worked examples

**A payment recorded late.** During a brownout on January 31, Ben pays ₱3,000 and gets a paper receipt. The cashier enters it on February 1. It counts in February's report, marked "Recorded late", with January 31 beside it. Ben's bill counts as paid on January 31, so it is not Overdue.

**A partly paid bill.** Ana is billed ₱3,000 and pays ₱1,000. Income is ₱1,000 and ₱2,000 is unpaid.

**A reservation.** Carla pays ₱3,000 on January 10 for a bed from February 15. It stays in Money Held and becomes income on February 15 when she moves in. If she cancels late under a 50% rule, ₱1,500 is returned and ₱1,500 becomes income on the day she cancels.

**Two rents in one month.** Luis moves in on December 3. His next two rents are due by January 1 and January 31. If he pays on those dates, January shows two payments and February shows none.

**An owner withdrawal.** The owner has ₱50,000 in total. Money Held is ₱36,000: ₱30,000 deposits, ₱1,000 credits, ₱3,000 reservations and ₱2,000 unidentified. Withdrawing ₱15,000 would leave ₱35,000, so DAMS warns them.

**Two buildings.** The accountant's fee of ₱6,000 is a shared cost.

| | Income | Expenses | Left |
|---|---|---|---|
| Building A | ₱50,000 | ₱20,000 | ₱30,000 |
| Building B | ₱40,000 | ₱25,000 | ₱15,000 |
| Shared costs | | ₱6,000 | −₱6,000 |
| **Whole business** | **₱90,000** | **₱51,000** | **₱39,000** |

**A corrected stay.** Ana was recorded in Bed A for January, but she was in Bed B. In February an admin asks to void the wrong stay. After Tenancy approval, the correct one replaces it. January's Occupancy report now shows Bed B. A printout made earlier still shows Bed A, and its date explains why.

# Why these rules were chosen

| Decision | Reason |
|---|---|
| One dashboard with cards | A person with several roles does not need to switch pages |
| Income counts when received | It matches the owner's real cash, and unpaid bills never look like profit |
| Official dates are used | Past money reports stay the same without closing each month |
| Reservations are not income yet | The money may still have to be returned |
| The withdrawal warning covers all Money Held | The owner should not spend money that belongs to someone else |
| Shared costs are noted, not split | Any split would be a guess, but hiding them would make a building look better than it is |
| Calendar periods | Every tenant's rental month starts on a different day, so they cannot be added together |
| Occupancy counts nights | Counting only the last day can hide a bed that was empty all month |
| Items can be marked Reviewed | Without it, the list only grows and nobody knows what is new |
| Fixed reports only | Seven reports answer the owner's main questions, and a report builder would be much harder to make and secure |

# Connections with other modules

| Module | Connection |
|---|---|
| Users & Roles | Permissions, assigned buildings, and which roles can open each report |
| Approvals | Requests waiting for a decision, and self-approved actions |
| Activity Log | Records every print, export and review |
| Notifications | Sends the daily lists of overdue bills and late tasks. The Dashboard shows the same information at any time |
| Settings | Business name, and the contract reminder days. The "Contracts ending soon" card uses the same days as the reminder |
| Properties & Rooms | Rooms, beds, availability and reservations |
| Room Assignments | Stays, move-ins, move-outs and contract end dates |
| Billing, Utilities, Payments, Expenses | All money numbers |
| Maintenance | Tasks, late tasks and repair costs |

# Still needs advice

An accountant should confirm whether counting income when it is received is right for the owner's taxes. DAMS does not compute taxes. Other questions for advisers are in [legal-basis.md](legal-basis.md).

Authentication, Users & Roles, Approvals, Notifications, the Activity Log and Settings are described in [foundation.md](foundation.md).
