# Design Review: Loopholes and Gaps

A review of all 17 modules before coding, made on December 29, 2026. Item 41 was found while fixing the others. It compares the design documents with each other. It cannot find coding mistakes, which need testing later.

**All 41 items are fixed.** The project owner agreed to the rules on December 29, 2026, and each one is in its module's document. The tables below say what was wrong and where the new rule is. If the two differ, the module's document is right.

| Priority | Meaning | Items |
|---|---|---|
| H | Had to be settled before coding | 15 |
| M | Had to be settled before building that module | 17 |
| S | Small | 9 |

If you find a new gap while coding, ask the project owner before choosing a rule.

## High priority

| # | Module | Problem | Fix | Status |
|---|---|---|---|---|
| 1 | Approvals | An admin who covers Financial can add their own GCash number as a payment account, or approve their own withdrawal, alone | Another admin must approve when money goes to the requester or a payment account changes. A lone admin still can | Fixed in [foundation.md](foundation.md#sensitive-money-needs-a-second-admin) |
| 2 | Authentication | Staff could enter their own email address on a tenant's record, accept the invitation and act as the tenant | The tenant confirms the address by signing it, and addresses of staff accounts are refused | Fixed in [foundation.md](foundation.md#invitations) |
| 3 | Settings | No way to enter tenants, deposits and debts from before DAMS was installed | A one-time opening records step | Fixed in [foundation.md](foundation.md#opening-records) |
| 10 | Properties & Rooms | A monthly guest could reserve a date, arrive weeks later and pay nothing for the days between | Rent starts on the reserved date. Staff may cancel after 7 days without contact | Fixed in [properties-and-rooms.md](properties-and-rooms.md#cancellations-and-no-shows) |
| 11 | Properties & Rooms | Nothing recorded which rooms the Rent Control Act covers | A Yes or No answer for each room | Fixed in [properties-and-rooms.md](properties-and-rooms.md#room-information) |
| 12 | Properties & Rooms | The rent increase warning did not run at a renewal | It runs at a renewal too | Fixed in [tenancy.md](tenancy.md#contracts) |
| 16 | Tenants | Staff could choose "Different person" and skip a warning about an eviction or debt | An admin decides if the matching record has a warning | Fixed in [tenancy.md](tenancy.md#registering-a-tenant) |
| 17 | Room Assignments | An admin can void a stay without approval, which could hide an eviction or avoid Tenancy approval | Require Tenancy approval | Fixed in [tenancy.md](tenancy.md#fixing-mistakes) |
| 18 | Room Assignments | Staff could choose a false move-out reason or an earlier date to avoid approval or a month's rent | DAMS checks the dates, and past dates need an admin | Fixed in [tenancy.md](tenancy.md#moving-out) |
| 19 | Room Assignments | "Evicted" needed no legal document | The court document is required | Fixed in [tenancy.md](tenancy.md#evicted) |
| 25 | Billing | A tenant who moved to a cheaper room and back paid the difference twice | Compare with the highest rent already charged that month | Fixed in [money.md](money.md#changes-during-a-stay) |
| 26 | Payments | A tenant could send another tenant's reference number first and get the credit | Compare the sender and date too, and alert admins about a repeated number | Fixed in [money.md](money.md#confirming-gcash-and-bank-payments) |
| 27 | Payments | A cash payment could be reversed and the money kept, without the tenant knowing | The tenant is always told about a reversal | Fixed in [money.md](money.md#reversing-a-payment) |
| 28 | Expenses | The approved amount was recorded, but not what was really spent | The actual cost and receipt are entered | Fixed in [money.md](money.md#the-actual-cost) |
| 37 | Maintenance | Staff can still place a guest in a bed reported as unsafe, because DAMS only warns them | Block it until an admin clears it | Fixed in [maintenance.md](maintenance.md#a-bed-or-room-that-is-not-safe-to-use) |

## Medium priority

| # | Module | Problem | Fix | Status |
|---|---|---|---|---|
| 4 | Users & Roles | A person who is staff and a tenant has one account, so deactivating one side closes both | Switch each side on or off separately | Fixed in [foundation.md](foundation.md#accounts) |
| 5 | Authentication | The 6-digit code has no expiry or limit on tries | 10 minutes and 5 tries | Fixed in [foundation.md](foundation.md#logging-in) |
| 6 | Backups | After a restore, DAMS could reuse receipt and bill numbers already given out | Skip ahead to unused numbers | Fixed in [foundation.md](foundation.md#backups) |
| 7 | Notifications | Staff can mark "told in person" without telling anyone | Require a signed copy for rent increases and for ending a stay | Fixed in [foundation.md](foundation.md#when-a-notice-does-not-arrive) |
| 13 | Properties & Rooms | A false payment proof holds a bed until someone checks it | The 1-day reminder already exists. After a rejection, a new proof does not hold the bed until it is confirmed | Fixed in [properties-and-rooms.md](properties-and-rooms.md#making-a-reservation) |
| 20 | Room Assignments | A tenant with debts can hand the room to another occupant and stay in it | Apply the overdue check when the main tenant changes | Fixed in [tenancy.md](tenancy.md#changing-the-main-tenant) |
| 21 | Room Assignments | Nothing says what happens if an admin decides that a room was not dangerous | Treat it as leaving early, with no refund | Fixed in [tenancy.md](tenancy.md#room-is-dangerous) |
| 22 | Room Assignments | A temporary room is offered during repairs, but no function exists for it | Add a temporary move that keeps the original bed | Fixed in [tenancy.md](tenancy.md#temporary-move) |
| 23 | Tenants | A tenant who never pays can stay Settling forever, so the ID photo is never erased | Remind admins on day 90 | Fixed in [tenancy.md](tenancy.md#balances-that-are-never-paid) |
| 24 | Tenant Portal | It says 30 days' notice needs no approval, which is wrong during a fixed contract | Correct the wording | Fixed in [tenancy.md](tenancy.md#requests) |
| 29 | Billing | The deposit holds back one utility bill, but two may still be coming | Hold one for each month not billed yet | Fixed in [money.md](money.md#deposits) |
| 30 | Utilities | In a shared split, people in owner or staff rooms are not counted, so tenants pay for them | Count them, and the owner pays their share | Fixed in [money.md](money.md#who-pays) |
| 31 | Utilities | If room meters total more than the company bill, no bill can be issued | Reduce every share equally, with a warning | Fixed in [money.md](money.md#checks-on-readings) |
| 32 | Payments | A bill can become Overdue while a proof sent on time is still waiting | Wait for the decision first | Fixed in [money.md](money.md#confirming-gcash-and-bank-payments) |
| 33 | Payments | Cash received by an admin is never counted | Everyone who receives cash does a count | Fixed in [money.md](money.md#checking-the-money) |
| 38 | Maintenance | A worker can keep moving the On hold date, so the task is never Late | A second hold, or one longer than 7 days, needs Management | Fixed in [maintenance.md](maintenance.md#urgency-and-target-dates) |
| 41 | Utilities | Nothing says how to split a shared bill when one room is charged another way, so tenants could pay for that room or be charged more than the bill | Take off the metered use first. Count the people in fixed or included rooms, and the owner covers the rest | Fixed in [money.md](money.md#ways-to-charge) |

## Small

| # | Module | Problem | Fix | Status |
|---|---|---|---|---|
| 8 | Notifications | The notice for a lost reservation is missing from the full list | Add it | Fixed in [foundation.md](foundation.md#who-gets-what) |
| 9 | Activity Log and privacy | [tenancy.md](tenancy.md#changing-the-main-tenant) says occupants' names are never removed, but [foundation.md](foundation.md#keeping-and-removing-personal-data) removes them after 5 years | Follow the 5 years | Fixed in [foundation.md](foundation.md#keeping-and-removing-personal-data) |
| 14 | Properties & Rooms | "At least 1 day before" does not say what time | Count back from check-in time | Fixed in [properties-and-rooms.md](properties-and-rooms.md#cancellations-and-no-shows) |
| 15 | Properties & Rooms | A building can be archived with unsettled tenants or open repairs | Block it until they are finished | Fixed in [properties-and-rooms.md](properties-and-rooms.md#archiving-and-restoring) |
| 34 | Utilities | Fixed amounts can total more than the company bill, against the "no profit" rule | Reduce them to match | Fixed in [money.md](money.md#ways-to-charge) |
| 35 | Billing | "Only one rent bill for each stay and rental month" would block the correct bill after a reversal | Do not count reversed bills | Fixed in [money.md](money.md#rules-for-all-four-modules) |
| 36 | Expenses | Petty cash looks short while an expense waits for approval | Count waiting expenses too | Fixed in [money.md](money.md#where-the-money-comes-from) |
| 39 | Reports | Emergency expenses already paid but not approved are not visible, so the profit looks too high | Show them on a separate line | Fixed in [overview.md](overview.md#what-counts-as-an-expense) |
| 40 | Reports | Admin Review does not list past move-out dates, unusual deposits or "Different person" choices | Add them | Fixed in [overview.md](overview.md#admin-review) |

## Code that does not follow the design

All three are fixed (December 29, 2026).

- `backend/config/database.js` read money as ordinary decimal numbers (`decimalNumbers: true`). Money now stays text or whole centavos, as the [money rules](tech-stack.md#money) say.
- `backend/app.js` let the login library create the `sessions` table. The migrations create it now.
- `backend/app.js` kept everyone logged in for 8 hours. It now uses the limits in [foundation.md](foundation.md#logging-in).
