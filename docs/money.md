# Money Modules: Billing, Utilities, Payments and Expenses

The complete design of the four money modules of DAMS (Dormitory and Apartment Management System), as of December 29, 2026.

**Status:** design final for now, approved by the project owner on December 29, 2026. It may be revised later. Nothing in these modules has been built yet. This document includes every fix from the [design review](design-review.md). Some rules still need a lawyer's or an accountant's opinion; see [Still needs advice](#still-needs-advice).

## Background

Read this section first if you are new to the project, whether you are a person or an AI assistant.

DAMS is a web system for owners of dormitories and apartments in the Philippines. It is a student capstone project. Each owner has their own installation. The technology and coding rules are in [tech-stack.md](tech-stack.md). Rooms, rates and reservations are in [properties-and-rooms.md](properties-and-rooms.md).

### Users

| User | What they do |
|---|---|
| **Admin** | The owner or a business partner. Every admin can open every module and request any change |
| **Management** | Staff supervisor, such as a caretaker. Handles daily operations but is not an admin |
| **Front Desk** | Staff who handle move-in, transfer, move-out and check-out |
| **Cashier** | Staff who receive cash |
| **Maintenance, Cleaning** | Staff who do repairs and cleaning |
| **Tenant** | Rents a room or bed. Monthly tenants may have a portal account |

Management, Front Desk, Cashier, Maintenance and Cleaning are starter roles. Admins can change what each role may do, one person may hold several roles, and staff see only their assigned buildings.

### Approval areas

Major changes are approved by an admin who covers the matching area: **Financial**, **Property** or **Tenancy**. Most approvals in this document are **Financial approval**. An admin who covers the area may approve their own request, and it is marked "self-approved". Some money requests always need a second admin; see [foundation.md](foundation.md#sensitive-money-needs-a-second-admin). Staff may request but never approve.

### Terms

| Term | Meaning |
|---|---|
| **Stay** | One tenant in one room or bed, with a start date, an end date and a saved rate |
| **Rental month** | Exactly 30 days, counted from the tenant's move-in date, or from the reserved date if they arrive later |
| **Month-to-month** | A monthly stay that continues after the contract ends, without a new contract |
| **Daily guest** | A person who rents a bed per night |
| **Main tenant** | The person responsible for the bills of a whole room |
| **Reversal** | A separate entry that cancels a wrong bill or payment. The original stays visible |
| **Credit** | Tenant money, or an amount in the tenant's favor, used on a later bill |
| **Company bill** | The bill from the electric or water company to the owner |
| **Covered room** | A room marked as covered by the Rent Control Act; see [legal-basis.md](legal-basis.md) |

### Using this document

- The project owner agreed to the rules in this document. Do not change a rule without asking them.
- If something is not covered here, ask instead of guessing.
- If this document and the code disagree, ask which one is right.

## Purpose

The four modules record all money between the owner, the tenants and suppliers. Each has one job:

| Module | Its job | It never |
|---|---|---|
| **Utilities** | Works out each tenant's share of electricity and water | Bills a tenant by itself |
| **Billing** | Records what tenants owe | Receives money |
| **Payments** | Records money received from and returned to tenants | Changes a bill |
| **Expenses** | Records what the business spends | Affects a tenant's balance |

```
Company bill → Utilities → Billing → Payments → cash and account checks
      └──────→ Expenses
```

## Scope

**Included**

- Rent, utility, daily stay and damage bills
- Deposits, credits, refunds and final settlement at move-out
- Meter readings and sharing of electricity and water costs
- Cash, GCash and bank transfer payments, with receipts
- Daily cash counts and weekly account checks
- Business expenses, petty cash, repayments to staff, and money the owner takes out or adds

**Handled by other modules**

| Topic | Module |
|---|---|
| Room rates, reservations and refund rules | Properties & Rooms |
| Contracts, transfers, move-out steps and the room checklist | Room Assignments |
| What tenants see and send online | Tenant Portal |
| Repair and cleaning tasks | Maintenance |
| Charts and financial reports | Dashboard, Reports |

**Not included**

- Late fees, penalties and discounts
- Online payment gateways. DAMS never connects to GCash or a bank
- Internet, garbage and other services as separate charges. The owner includes them in the rent
- Payroll computation and tax computation
- Official BIR invoices. DAMS only stores the owner's invoice number
- Automatic eviction, or cutting electricity or water

## Rules for all four modules

1. **Balances are calculated, never typed.** A balance is the total of permanent entries: bills, payments, reversals and refunds.
2. **Final records never change.** Issued bills, confirmed payments, receipts and approved expenses cannot be edited or deleted, even by an admin.
3. **Corrections are new entries.** They need a reason and are dated the day they are made, so past reports do not change. A corrected payment keeps the real date the tenant paid.
4. **All or nothing.** A payment, its receipt and the balance change are saved together, or none of them is saved.
5. **No duplicates.** There can be only one rent bill for each stay and rental month, not counting reversed or cancelled ones, and a double click cannot save a payment twice.
6. **Income is only money the owner has earned.** Deposits, credits and unidentified money are shown separately.
7. **Separate jobs.** Issuing bills, receiving cash and approving are given to different roles. If one person does several steps, the transaction is marked "same person" for an admin to review.
8. **Nobody handles their own money records.** Staff who are also tenants cannot act on their own bills, payments or refunds.
9. **Every action is recorded** in the activity log with the person, date and time.

---

# Billing

## Rent

### Rental month

- A rental month is exactly 30 days from move-in, or from the reserved date if the tenant arrives later. A contract of 6 months is 180 days.
- One day of rent is the monthly rent ÷ 30.
- Each tenant has their own billing dates, which move slightly through the year.

Example of a stay that starts on December 22, 2026:

| Rental month | Dates |
|---|---|
| 1st | December 22 – January 20 |
| 2nd | January 21 – February 19 |
| 3rd | February 20 – March 21 |

### Billing dates

DAMS issues rent bills automatically from the signed contract. Deposits and unpaid balances from before DAMS was installed are entered once as [opening records](foundation.md#opening-records). For the month starting January 21:

| Date | What happens |
|---|---|
| January 16 | The bill is issued, 5 days before the month starts |
| January 20 | Last day the tenant is asked to pay |
| January 21–25 | The bill shows "Unpaid" |
| January 26 | The bill is marked Overdue |

If the server was off, DAMS issues the missed bills when it starts again. A bill issued late has its pay-by and Overdue dates moved by the same number of days. The rental month itself does not move.

### Rent already paid

| Situation | Result |
|---|---|
| The tenant uses any day of a rental month, then chooses to leave | The full month is owed and nothing is returned |
| The tenant leaves before the month's first day | The bill for that month is cancelled automatically, and returned if already paid, minus anything owed |
| The tenant leaves a contract early | Nothing is owed for the remaining months. Leaving early still needs Tenancy approval |
| The tenant stays a few days past the paid month | The full new month is owed. DAMS warns the tenant and staff beforehand |

The date on the signed move-out checklist is the proof of when the tenant left.

### Changes during a stay

| Situation | Result |
|---|---|
| Transfer to a more expensive room | The tenant pays (new rent − highest rent already charged for this rental month) × days left ÷ 30, then the new rent from the next month. If the new rent is not higher, nothing is paid |
| Transfer to a cheaper room | Nothing is returned. The new rent starts the next month |
| Rent increase, fixed contract | Starts after the contract ends |
| Rent increase, month-to-month | Starts with the next rental month on or after the chosen date, with at least 30 days' notice |
| Another occupant becomes the main tenant | Their first rental month and contract start the day after the month already paid. The old main tenant keeps their own unpaid bills and deposit settlement |
| Daily guest becomes a monthly tenant | Unused paid nights become credit toward the first month |

A transfer does not change the billing dates or the contract end date. DAMS calculates the difference, and staff cannot type it. If money was returned after a transfer the owner caused, DAMS compares with the lower rent instead.

### When the owner is at fault

| Situation | Result | Approval |
|---|---|---|
| Before the stay, such as a broken bed | Full refund, or another suitable bed | None if DAMS has proof, such as the bed being marked Under maintenance. Otherwise Financial |
| During the stay, the tenant must leave because of the owner, such as a room that an admin agrees was dangerous | Unused days or nights are returned | Financial |
| The owner ends the stay in the middle of a paid month | Unused days are returned. DAMS first suggests the last day of the paid month | Financial, plus Tenancy approval to end the stay |
| The room cannot be used for some days, and the tenant stays | A [temporary room](tenancy.md#temporary-move) is offered first. If there is none or it is declined, the tenant gets credit on the next rent bill | Financial |
| The owner moves the tenant to a more expensive room | No extra rent until the contract ends | None for the rent |
| The owner moves the tenant to a cheaper room | The difference is returned | Financial |

- Formula: **rent × unused days ÷ 30**. Multiply first and round once at the end. The owner keeps the remainder, so both parts add up to the full rent.
- Credit for an unusable room counts full days only, starting from the day of the report. The room must be marked Under maintenance.

### Special endings

| Situation | Billing |
|---|---|
| **Abandoned room** | Stops on the day the abandonment is approved. A bill for a month that has not started is cancelled |
| **Deceased tenant** | The paid month is kept and no new bills are made. The owner may return some rent as goodwill, with Financial approval |
| **Tenant does not pay** | Billing continues. Admins are alerted when a bill is Overdue, and more strongly at two unpaid rent bills. Alerts come as one daily list |
| **Former tenant never pays** | From 90 days after move-out, with contact attempts recorded, the balance may be marked Uncollectible with a reason and Financial approval. The debt stays on record and is never counted as income |

A tenant with overdue bills cannot renew, transfer or hand the room to another main tenant unless an admin allows it with a reason. Transfers caused by the owner are never blocked.

## Deposits

- The default is one month's rent. Only an admin may set a different amount, from zero to two months, with a written reason.
- It is paid on move-in day. A tenant cannot move in without paying it.
- It is printed in the contract and does not change until the contract ends.
- It cannot pay rent during the stay, including the last month.
- DAMS records the bank account that holds the deposits.
- At a renewal with a higher rent, the tenant adds the difference. An admin may keep the old amount with a reason. Month-to-month tenants keep the same deposit.
- After a transfer, the deposit stays the same. If it is more than two months of a cheaper room's rent, the extra is returned.

**Returning the deposit**

1. **On move-out day:** DAMS returns the deposit minus unpaid bills, new damage, and a held amount: the tenant's last utility bill × the number of months not billed yet. DAMS calculates it, and it is never more than what is left of the deposit. If the tenant has no past utility bill, DAMS uses the average of the latest utility bills of other tenants in the building. If there are none, an admin sets the amount with a reason.
2. **Within 30 days:** the actual utility bills are settled and the rest is returned. If they total more than the amount held, the tenant owes the difference.

If nothing is unknown on move-out day, everything is returned that day. The tenant gets a printed breakdown, which includes their share of the bank interest. Only the part kept for unpaid bills or damage becomes income.

**Bank interest.** An admin who covers Financial enters the interest from the bank statement. DAMS divides it by each deposit's amount and the number of days it was held.

For a deceased tenant, the deposit is released only with proof that the receiver represents the heirs.

## Daily stays

- All nights are paid before the stay. Electricity and water are included, and there is no deposit.
- Extra nights are a new bill, paid before they begin.
- If a guest leaves early, unused nights are returned. The first night is always kept once the guest has checked in.
- Staff check the room before check-out, and the guest pays for any damage or lost key.
- A guest who moves to a more expensive bed pays the difference for the nights left before moving. For a cheaper bed, the difference is returned. If the owner caused the move, the guest pays nothing extra.

## Damage and lost items

- Tenants pay only the real cost of **new** damage, compared with the signed room checklist. Normal wear is never charged.
- The charge is a separate bill, issued right away, with 7 days to pay. At move-out it is taken from the deposit.

| Type | Who adds it | Approval |
|---|---|---|
| Item on the price list, such as a lost key | Front Desk, Management or an admin, at the fixed price | None |
| Anything else | The same people, with a reason and photo | Financial, before the bill is issued |

- Only admins change the price list, with Financial approval. Without it, an unapproved charge could be added to the list first and then billed.
- In a shared room, only an identified person is charged. If nobody is identified, the owner pays and records it in Expenses. The cost may be divided only among tenants who admit it.
- Maintenance staff may mark a repair as possible tenant damage, but Management decides and adds the charge.
- A tenant may ask an admin to review a charge.

## Bill types, statuses and numbers

**Types:** rent, utility, daily stay, damage or lost item.

| Status | Meaning |
|---|---|
| Unpaid | Nothing has been paid |
| Partially paid | Part of it has been paid |
| Paid | Fully paid |
| Reversed | It was wrong and was corrected |
| Cancelled | The rental month never started |

**Overdue** and **Uncollectible** are separate labels, so a bill can show "Partially paid · Overdue". DAMS sets the statuses and labels. Bills are numbered in order, such as B-2027-00015, and numbers are never reused, even after a [restore](foundation.md#backups).

## Billing functions

| Function | Who | Approval | Conditions |
|---|---|---|---|
| Issue rent bills | DAMS | None | From the signed contract |
| View bills | Admin, Management, Cashier; Front Desk sees only charges they add | None | Staff: assigned buildings only |
| Add a damage or lost-item charge | Admin, Management, Front Desk | See [Damage and lost items](#damage-and-lost-items) | |
| Change the price list | Admin | Financial | |
| Set a deposit that is not the default | Admin | None | Zero to two months, with a reason |
| Request a bill reversal | Admin, Management | Financial | Reason required |
| Request a special refund or credit, such as for an unusable room | Admin, Management | Financial | Reason required |
| Enter the bank interest on deposits | Admin who covers Financial | None | From the bank statement |
| Mark a balance Uncollectible | Admin | Financial | From 90 days after move-out |
| View own bills and calculations | Tenant with a portal account | None | |

---

# Utilities

Covers **electricity and water** only. Each building follows one fixed monthly cycle, separate from rent. Everyone's utility bill is issued on the same day.

## Ways to charge

An admin chooses one way for each building, separately for electricity and water, and may choose a different one for a specific room, except Shared.

| Way | How the tenant is charged |
|---|---|
| **Room meter** | Actual use × the company's rate |
| **Shared** | The company bill is split by the days each person stayed |
| **Fixed amount** | Amount × days ÷ 30, never more than the full amount |
| **Included in rent** | No utility bill |
| **Tenant pays the company** | DAMS does not bill it |

Changing the way or the fixed amount needs Financial approval and 30 days' notice. It starts with the next utility bill.

**No profit.** The total charged to tenants is never more than the company bill. If fixed amounts add up to more, DAMS lowers every share by the same percentage. If they add up to less, the owner pays the difference.

**Rooms charged another way in a shared building**

1. The use of rooms with their own meter is taken off the company bill first.
2. The rest is divided by days among everyone else. This includes people in rooms with a fixed amount or with utilities included in the rent.
3. People in those rooms pay their fixed amount, or nothing, and the owner pays what is left of their share. A fixed amount above their share is lowered to it.
4. A room whose tenant pays the company is not counted, because its use is not on this bill.

**Shared** is chosen for a whole building only. In a building with room meters, a room without a meter uses a fixed amount or has utilities included. Otherwise it would pay for the hallway lights too.

## Monthly steps

| Step | Who |
|---|---|
| 1. Read the room meters, with photos | Maintenance, Front Desk, Management or an admin |
| 2. Enter the company bill, with a photo | Management or an admin |
| 3. Approve the company bill | An admin who covers Financial |
| 4. Review and issue the tenants' bills | Management or an admin |

The company bill is entered once and is also used as the owner's expense. Tenant bills cannot be issued until it is approved. The Cashier may only view, and Cleaning has no access.

Tenants have 7 days to pay. A bill issued on July 1 can be paid until July 7 and is Overdue on July 8.

## Checks on readings

- DAMS fills in the previous reading.
- **Blocked:** a reading lower than the last one.
- **Blocked until an admin confirms:** room totals higher than the company bill. Staff read the meters again first. If the readings are correct, an admin confirms them with a reason. DAMS then lowers every share by the same percentage, so the total matches the company bill. Tenants see this in their calculation.
- **Warning:** use much higher than usual.
- An admin records a replaced meter.

## Who pays

| Situation | Who pays |
|---|---|
| People sharing a room | Each person, by days stayed |
| Whole-room rental | The main tenant. In a shared split, every occupant's days are counted |
| Whole room with its own meter, moving in or out | Based on a reading taken that day |
| Transfer | Treated as moving out of one room and into another |
| Temporary move | By the days in each room. The owner pays the temporary room's share if utilities are included in the tenant's own rent |
| Daily guests | The owner. Their days are counted in the split |
| Owner's family and live-in staff who do not pay rent | The owner. Their days are counted in the split |
| Hallway lights and pump, building with room meters | The owner |
| Hallway lights and pump, building without room meters | Part of the split |

Shares are rounded down to the centavo.

## Problems

| Problem | What happens |
|---|---|
| The company bill is late | Wait for it. For a moved-out tenant whose 30-day deposit limit is ending, use the latest known rate and close the account. The owner takes any difference |
| The company corrects its bill | The difference goes on the next utility bill, with one Financial approval that also corrects the expense. Closed accounts are not charged again |
| Staff made a mistake | The bill is reversed and issued correctly |
| A reading was missed | Average of the last 3 months, marked "Estimated". The next real reading corrects it |
| The meter is broken | The same average, which is final for that month |
| There are no past readings | The owner pays that month |

Electricity and water meters are handled separately. Admins are alerted after two estimates in a row.

**What tenants see:** readings, meter photo, rate, their days and the total days. Roommates' names are hidden. A tenant may ask for a review within the 7 days, and the bill is not marked Overdue until the review ends.

---

# Payments

## Methods

| Method | How it is recorded |
|---|---|
| **Cash** | The Cashier or an admin receives it, and DAMS creates the receipt |
| **GCash or bank transfer** | The tenant uploads a proof, or staff upload it for them. A person allowed to confirm checks the real account, and DAMS creates the receipt |

### Confirming GCash and bank payments

1. A proof has one of three states: **Waiting**, **Confirmed** or **Rejected**. The balance changes only when it is confirmed.
2. Only admins may confirm by default. An admin may give a trusted person the "Confirm GCash and bank payments" permission.
3. The person types the amount, reference number, date and sender's name they see in the **real account**, and DAMS compares them with the proof. A different sender is a warning, because someone else may pay for the tenant.
4. A reference number cannot be reused. If two tenants send the same number, admins are alerted and an admin decides whose payment it is, even if the first one was already confirmed. One transfer may be divided between tenants, but never for more than the amount received.
5. If two people act at once, the first decision counts.
6. The payment date is the day the tenant sent the money. A bill is not marked Overdue while a proof that would pay it in full is waiting. If the proof is rejected, the bill becomes Overdue from its normal date. A proof sent after a bill is Overdue does not remove the label until it is confirmed.
7. Rejecting needs a reason, and the tenant may ask an admin to review it.
8. Staff and admins are reminded if a proof is not checked after 1 day.

DAMS never asks for a PIN, one-time code or account password. Proof screenshots are private.

### The owner's payment accounts

- The owner may have several GCash and bank accounts, each with its own on and off switch.
- Any admin may switch an account off at once, with a reason. It is hidden from tenants and all admins are notified. Switching the same unchanged account back on needs no approval.
- Adding an account, or changing its name or number, needs Financial approval from an admin other than the requester.
- Proofs sent before an account was switched off can still be confirmed.

## Applying money

| Situation | What happens |
|---|---|
| Part of a bill is paid | Accepted. The rest can still become Overdue |
| Reservation, deposit or daily stay | Must be paid in full |
| Several unpaid bills | Oldest due date first, unless the tenant names another bill when paying. The choice is printed on the receipt |
| Extra money | Becomes credit for the next bill. For cash, change is given |
| A paid bill is reversed | The money becomes credit |
| Someone else pays | The receipt is in the tenant's name and shows who paid |
| The sender is unknown | It goes to the "Unidentified" list until an admin matches it with proof, or [returns it](#returning-money) |

Unused credit is returned at move-out.

**Reservations.** The first cash payment or proof recorded in DAMS gets the bed. After a rejected proof, only a confirmed payment or cash does. The payment limit is 24 hours, or check-in time if that is sooner. Nobody checks in on an unconfirmed payment.

## Receipts

- Every confirmed payment gets a numbered receipt, printed or shown in the portal. Numbers are never reused, even after a [restore](foundation.md#backups). A reprint is marked "Copy".
- It is proof of payment only, not an official BIR document. The owner's BIR invoice number may be added.
- A minor's guardian may receive bills, receipts, reversals and overdue notices by email.
- **If DAMS is down:** staff use a booklet of numbered paper receipts. They enter them later with the paper number, a photo and the real payment date, marked "Recorded late". Admins see skipped numbers.

## Reversing a payment

- The Cashier or an admin requests it with a reason, and an admin who covers Financial approves it.
- **The tenant is always told**, with the amount, receipt number and reason. This stops someone from reversing a real cash payment and keeping the money.
- A tenant without an account is told in person, but not by the person who requested the reversal.

## Returning money

- Money goes only to the tenant on record, or to the guardian of a minor, even if someone else paid.
- **Cash:** the Cashier gives it and the tenant signs.
- **GCash or bank:** an admin sends it to the tenant's own account and records the reference number.
- DAMS calculates the amount. Refunds that follow the set rules need no extra approval. Special cases need Financial approval.
- **Unidentified money** that belongs to no tenant can be returned to its sender, with a reason and Financial approval. An admin sends it back to the account it came from and records the reference number. It was never income, so it is not a refund in the reports.

## Checking the money

| When | Check |
|---|---|
| End of each shift, or of the day for anyone else who received cash | **Everyone who received cash, including admins,** types their counted cash first. DAMS then shows the expected total. A difference needs a reason and alerts all admins. So does a count that is still missing the next day |
| Cash is handed over | The receiver confirms the amount |
| Every move after that | The amount, date and person are recorded for each move: to an admin, the bank (with a photo of the slip), petty cash or an owner withdrawal |
| Every week | An admin compares GCash and bank payments with the real accounts, one by one. If there are two or more admins, it is not the person who confirmed them |

Refunds paid from the drawer are part of the expected total. Cash moves are transfers, not income or expenses.

## Payments functions

| Function | Admin | Cashier | Management | Front Desk | Maintenance, Cleaning |
|---|---|---|---|---|---|
| See payments | Yes | Yes | Yes | Only proofs they upload | No |
| Receive cash | Yes | Yes | No | No | No |
| Upload proof for a tenant | Yes | Yes | Yes | Yes | No |
| Confirm GCash and bank payments | Yes | No | No | No | No |
| Request a payment reversal | Yes | Yes | No | No | No |
| Approve a reversal | If they cover Financial | No | No | No | No |

---

# Expenses

**Every expense needs Financial approval**, whatever the amount. Only approved expenses count in the report totals. Emergency expenses still waiting for approval have [their own line](overview.md#what-counts-as-an-expense).

## Recording an expense

| Situation | What happens |
|---|---|
| Normal | Request → approval → spend → enter the actual cost and the receipt |
| Emergency | Pay first, record it within 24 hours, then approval. A rejected one stays visible with the reason, and the admins settle it with the person |
| No receipt | A reason is required, and it is marked "No receipt" |
| Same amount, date and store | DAMS warns that it may be a duplicate |
| Monthly, such as internet | DAMS prepares a draft and a reminder. It still needs a receipt and approval |
| Electric or water company bill | Comes from Utilities, entered once |
| Repair | Requested from the Maintenance task and linked to it |

- Each expense belongs to a **building**, a **property** or the **whole business**. Shared costs are not split and have their own line in reports.
- Admins manage the categories: Utilities, Repairs, Supplies, Salaries, Taxes and fees, Other.

## The actual cost

An approval sets the **most** that may be spent. After spending, the person enters the actual cost and uploads the receipt. Until then, the expense shows "Receipt needed" to the admins.

| Actual cost | What happens |
|---|---|
| Same as approved | Nothing more |
| Less | DAMS adds a linked entry for the difference. The unspent money is returned and recorded |
| More | The extra amount needs a new Financial approval |
| Nothing was bought | DAMS adds a linked entry for the whole amount, and the money is returned |

## Where the money comes from

- **Never from tenant payments** in the cashier's drawer.
- **Petty cash:** one or more separate funds. Each fund has one holder, who is an admin or a person in Management, and its own fixed amount, such as ₱2,000. The cash in a fund plus its approved and waiting spending must equal that amount. A rejected expense does not count, so the fund shows as short until it is settled. An admin refills it. Opening a fund or changing its amount needs Financial approval.
- **Staff's own money:** one expense, marked "To be repaid". It becomes "Repaid" after an admin pays and the person signs. The repayment is not a second expense.
- **A tenant's own money for an urgent repair:** an admin who covers Financial reviews the receipt and photos. If approved, the tenant chooses cash or credit on the next bill.

## Corrections

- **Waiting for approval:** cannot be edited. The person withdraws it and sends a corrected copy, so an admin always approves exactly what they read.
- **Approved:** reversed with Financial approval, then recorded correctly. While the reversal waits, nobody can repay the expense or take it as credit. It can no longer be approved if tenants were billed from it in the meantime.
- **Store refund:** a linked entry on the day the money is received.

## Owner's money

- **Owner withdrawal** and **Owner added money** are neither expenses nor income.
- A withdrawal needs Financial approval from an admin other than the requester, and all admins are notified.
- DAMS warns if a withdrawal would leave less than the money held for others: deposits, credits, payments for reservations that have not started, and unidentified money.

## Expenses functions

| Role | See | Request | Hold petty cash | Approve |
|---|---|---|---|---|
| Admin | All | Yes | Yes | If they cover Financial |
| Management | All except salaries and owner withdrawals | Yes | Yes | No |
| Maintenance | Only their own | Yes | No | No |
| Front Desk, Cashier, Cleaning | Only an emergency they paid for | Only an emergency paid with their own money | No | No |

---

# Main flows

### A monthly tenant from start to finish

1. The tenant pays the first month's rent to reserve, then the deposit on move-in day.
2. DAMS issues a rent bill before each rental month.
3. Utility bills are issued once a month, for everyone on the same day.
4. The tenant pays, and DAMS creates a receipt.
5. At move-out, staff check the room and keys. DAMS calculates the deposit return.
6. After the last utility bill, the rest is settled within 30 days.

### Correcting a wrong bill

1. Management or an admin requests a reversal with a reason.
2. An admin who covers Financial approves it.
3. DAMS adds the reversal and tells the tenant, with the reason. Money already paid becomes credit.
4. A correct bill is issued with a new number.

### An emergency repair at night

1. A pipe bursts, and the only staff member on duty pays the plumber with their own money.
2. They record an emergency expense within 24 hours, with the receipt.
3. An admin who covers Financial approves it, and it is marked "To be repaid".
4. An admin repays them, they sign, and it becomes "Repaid".

# Worked examples

**Leaving after 3 days.** Ana pays ₱3,000 rent and a ₱3,000 deposit, and leaves after 3 days by choice. The owner keeps the rent. The deposit is returned minus unpaid bills and damage.

**Leaving because of the owner.** The rent is ₱7,500 and 20 days are unused. The tenant gets ₱7,500 × 20 ÷ 30 = ₱5,000. With rent of ₱8,000, the tenant gets ₱5,333.33 and the owner keeps ₱2,666.67.

**Transfer.** Ana pays ₱3,000 and moves to a ₱4,500 room with 20 days left in her month. She pays (₱4,500 − ₱3,000) × 20 ÷ 30 = ₱1,000.

**Moving back.** Ben pays ₱4,500 for the month and moves to a ₱3,000 room, so nothing is returned. In the same month, he moves to another ₱4,500 room. He already paid ₱4,500, so he pays nothing extra.

**Deposit return.** The deposit is ₱3,000. ₱500 is deducted for a broken window and ₱350 is held for the last utility bill, so ₱2,150 is returned on move-out day. The actual bill is ₱320, so ₱30 more is returned. Bank interest is added separately.

**Two bills still coming.** Ana leaves on June 5, before the bills for May and June are issued. Her last bill was ₱350, so ₱700 is held. The two bills total ₱520, and ₱180 is returned within 30 days.

**Daily guest changing beds.** Ben has 2 nights left at ₱400 and chooses a ₱500 bed. He pays 2 × ₱100 = ₱200 before moving.

**Bank interest.** One account holds two deposits: ₱3,000 for 100 days and ₱6,000 for 50 days. Both have the same weight (300,000), so interest of ₱100 is divided into ₱50 each.

**Room meter.** The company bills ₱6,000 for 500 kWh, or ₱12 per kWh. Room 201 used 50 kWh, or ₱600. Ana stayed 30 days and Bea 10 days, so Ana pays ₱450 and Bea pays ₱150.

**Room meters above the company bill.** The company bills ₱6,000, but the room meters total ₱6,240. The readings are correct, so an admin confirms them. Ana's share of ₱600 becomes ₱600 × 6,000 ÷ 6,240 = ₱576.92.

**Shared bill.** The bill is ₱6,000. Nine tenants stayed 30 days each and daily guests stayed 30 nights in total. That is 300 days at ₱20. Each tenant pays ₱600 and the owner covers ₱600 for the guests.

**Fixed amounts above the bill.** Ten tenants have a fixed ₱300 for water, or ₱3,000 in total. The company bill is ₱2,700, so each pays ₱270.

**One metered room in a shared building.** The bill is ₱6,000. Room 201 has its own meter and used ₱600. The other nine tenants stayed 30 days each and share ₱5,400, so each pays ₱600.

**A live-in caretaker.** The shared bill is ₱6,000. Nine tenants and one caretaker stayed 30 days each, or 300 days at ₱20. Each tenant pays ₱600, and the owner pays ₱600 for the caretaker.

**Missed reading.** The last three months were 48, 50 and 52 kWh, so 50 kWh is billed as an estimate. The next reading shows 95 kWh for both months, so the next bill charges 45 kWh. If it showed only 30 kWh, the next bill would charge nothing, and the 20 kWh already paid would be taken off the month after.

**Actual cost.** ₱4,500 is approved for a water pump, but it costs ₱4,200. The receipt is uploaded, ₱300 is returned, and the expense becomes ₱4,200.

**Late correction.** A ₱500 payment made on January 28 was recorded as ₱5,000. The error is found on February 10. January's report does not change. February shows −₱5,000 and +₱500, and the payment still counts as made on January 28.

# Why these rules were chosen

| Decision | Reason |
|---|---|
| Balances are calculated | A typed balance can be wrong, and nobody could trace why |
| A rental month is 30 days | The project owner's choice. Every tenant pays for the same number of days |
| A used month is not returned | The project owner's choice. One rule applies to every monthly tenant |
| Daily guests get unused nights back | The project owner sees daily and monthly stays as different |
| Utilities are a separate bill | Everyone's shares are issued together, so DAMS can check them against the company bill |
| No profit on utilities | Tenants pay the real cost, and wrong or invented charges are easier to notice |
| The deposit is returned in two steps | The tenant gets most of it at once, and the last utility bill is still covered |
| The Cashier cannot create charges | A person who does both could invent a charge and keep the cash |
| Cash is counted before the total is shown | The count is honest |
| Admins count their cash too | Cash taken by an admin would otherwise never be checked |
| Expenses never use tenant payments | The daily cash count stays correct |

# Settings used by these modules

| Setting | Default |
|---|---|
| Rent bill issued | 5 days before the rental month |
| Rent bill marked Overdue | After the first 5 days of the month |
| Days to pay a utility bill | 7 |
| Days to pay a damage bill | 7 |
| Deposit | 1 month's rent |
| Limit for the final deposit settlement | 30 days |
| Unpaid rent bills before the stronger alert | 2 |
| Waiting time before Uncollectible | 90 days after move-out |
| Reminder for an unchecked proof | 1 day |
| Time to record an emergency expense | 24 hours |
| Set by the owner | Refund rules, rent increase cap, price list, meter reading date, weekly check day, petty cash funds and their amounts, expense categories |

The refund rules, price list and petty cash amounts need Financial approval to change. The full list of settings is in [foundation.md](foundation.md#settings-list).

# Connections with other modules

| Module | Connection |
|---|---|
| Users & Roles | Roles, assigned buildings, and permissions to see balances and confirm GCash or bank payments |
| Approvals | Reversals, expenses, special refunds, unlisted damage charges, owner withdrawals, and changes to the price list or a petty cash amount. See [foundation.md](foundation.md#what-needs-approval) |
| Properties & Rooms | Rates, reservations, refund rules and Under maintenance status |
| Room Assignments | Start and end of a stay, transfers, contracts and the room checklist |
| Tenant Portal | Shows bills, receipts and the deposit; receives proofs of payment |
| Maintenance | Repair costs, possible tenant damage, and the date a room became unusable |
| Notifications | New and overdue bills, receipts, reversals, rejected proofs, cash differences, monthly expense reminders |
| Reports | Income, expenses, and separate lines for deposits, credits, unidentified money and owner withdrawals |

# Still needs advice

Some rules need a lawyer's or an accountant's opinion before real use, including the 30-day month, keeping the full month's rent, and invoices. The full list of questions is in [legal-basis.md](legal-basis.md).
