# Tenancy Modules

The complete design of the three Tenancy modules of DAMS (Dormitory and Apartment Management System), as of December 29, 2026:

1. [Tenants](#module-1-tenants): who the person is
2. [Room Assignments](#module-2-room-assignments): the person's stay, from move-in to move-out
3. [Tenant Portal](#module-3-tenant-portal): what the tenant can see and do online

**Status:** design final for now, approved by the project owner on December 29, 2026. It may be revised later. Nothing in these modules has been built yet. This document includes every fix from the [design review](design-review.md).

## Background

Read this section first if you are new to the project, whether you are a person or an AI assistant.

DAMS is a web system for owners of dormitories and apartments in the Philippines. It is a student capstone project. Each owner has their own installation. The technology and coding rules are in [tech-stack.md](tech-stack.md), and rooms, beds, rates and reservations are in [properties-and-rooms.md](properties-and-rooms.md).

### Users

| User | What they can do |
|---|---|
| **Admin** | The owner or a business partner. Every admin can open every module and request any change. |
| **Staff** | Access comes from the roles an admin gives them, and only for their assigned buildings. A person can hold several roles. The starter roles are Front Desk, Cashier, Management, Maintenance and Cleaning. |
| **Tenant** | Monthly tenants may have a portal account. |

Management is a staff supervisor, such as a caretaker. It is not an admin.

### Approval areas

Major changes are approved by an admin who covers the matching area: **Financial**, **Property** or **Tenancy**. An admin who covers an area may approve their own request, and the log marks it "self-approved". Every area always has at least one active admin, so an owner who is the only admin covers all three.

### Rules for the whole system

1. **Nothing is deleted.** Records are edited, archived, deactivated or voided. The only exception is personal data that DAMS removes by itself after a set time. See [Keeping and removing personal data](foundation.md#keeping-and-removing-personal-data).
2. **Issued bills, payments and receipts never change.** Mistakes are fixed with a separate, linked entry that states the reason.
3. **Every action is recorded** in the activity log with the person, date and time.
4. **Staff can never act on their own tenant record**, stay, bills, payments or requests.
5. **Security, integrity and consistency come first** when a rule has to be chosen.

### Terms

| Term | Meaning |
|---|---|
| **Tenant record** | The profile of a person. Every tenant has one |
| **Tenant account** | The portal login. Optional |
| **Stay** | One tenant in one room or bed, with a start date, an end date and a saved rate |
| **Tenancy** | One unbroken rental by one tenant, from move-in to move-out. Transfers add stays and renewals add contracts, but a tenancy has one deposit and one set of billing dates |
| **Main tenant** | The person responsible for the bills of a whole room |
| **Occupant** | Another person living in a whole room with the main tenant |
| **Bed spacer** | A person who rents one bed in a shared room |
| **Daily guest** | A bed spacer who pays per night |
| **Temporary move** | A tenant sleeps in another room or bed during a repair and keeps their own |
| **Rental month** | Exactly 30 days, counted from the move-in date, or from the reserved date if the tenant arrives later. A 6-month contract is 180 days |
| **Month-to-month** | A monthly stay that continues without a fixed end date |
| **Covered room** | A room marked as covered by the Rent Control Act in Properties & Rooms, explained in [legal-basis.md](legal-basis.md) |

### Using this document

- The project owner agreed to the rules in this document. Do not change a rule without asking them.
- If something is not covered here, ask instead of guessing.
- If this document and the code disagree, ask which one is right.

## Scope

**Included**

- Tenant records, IDs, guardians, occupants and duplicate checks
- Tenant statuses and warnings about past stays
- Move-in, contracts, renewals, transfers and move-out
- The room checklist
- Evictions (record only), abandoned rooms and deceased tenants
- The tenant portal: what tenants see, request and submit

**Handled by other modules**

| Topic | Module |
|---|---|
| Rooms, beds, rates, reservations and cancellations | Properties & Rooms, in [properties-and-rooms.md](properties-and-rooms.md) |
| Amounts of bills, deposits, refunds and damage charges | Billing, in [money.md](money.md) |
| Receiving and confirming payments, handing out refunds | Payments, in [money.md](money.md) |
| Electricity and water | Utilities, in [money.md](money.md) |
| Working on repair requests | Maintenance, in [maintenance.md](maintenance.md) |
| Login, passwords and invitation details | Authentication, in [foundation.md](foundation.md) |

**Not included**

- Online booking by guests
- Automatic online payment. Tenants upload proof of payment instead
- Electronic signatures. Contracts are signed on paper
- A "do not rent" list. DAMS shows warnings based on recorded facts instead
- Portal accounts for daily guests, occupants and guardians
- Carrying out an eviction. DAMS only records it; the owner must follow the legal process

Limited portal accounts for occupants (repair requests and announcements, no bills) are a possible future enhancement. The design should not make them difficult to add.

## How the three modules work together

```
Register → Reserve (optional) → Move in → Stay → Move out → Settle → Close
```

- **Tenants** handles the first and last parts: the record, the checks, the status and the closing of the record's open items.
- **Properties & Rooms** handles the reservation.
- **Room Assignments** handles moving in, the stay and moving out.
- **Tenant Portal** is open from move-in until 30 days after everything is settled.

### A monthly tenant

| Step | What happens | Who acts | Tenant status | Portal |
|---|---|---|---|---|
| 1. Register | Staff search first, then create or reuse the record | Front Desk, Management or admin | Registered | None |
| 2. Reserve (optional) | An exact room or bed is chosen and the first month's rent is paid. A walk-in skips this step | Staff reserve; the Cashier takes cash, or an admin confirms online payment | Reserved, once the payment is confirmed | None |
| 3. Move in | The move-in checklist is completed: warnings, ID, contract, deposit (and the first month's rent for a walk-in), room checklist and keys | Front Desk, Management or admin | Current | Invitation sent if they gave an email address |
| 4. Stay | Rent is billed every 30 days. The tenant pays, sends requests, transfers or renews | Tenant, staff and DAMS | Current | Full |
| 5. Move out | A reason is recorded, approval is requested if needed, and the room and keys are checked | Staff; a Tenancy-area admin when approval is needed | Settling | View only, plus proof of payment |
| 6. Settle | The last utility bill, unpaid bills and damage are taken from the deposit, and the rest is returned | DAMS calculates; the Cashier or an admin returns the money | Former | View only for 30 days |
| 7. Close | The portal closes and the ID photo is erased. The record stays | DAMS | Former | Closed |

If the person returns, step 1 finds the same record and the flow starts again.

### A daily guest

1. Staff register the guest and choose a bed that allows daily stays.
2. The guest pays for all nights.
3. At check-in, staff record the ID, fill in the room checklist and give a slip and the key. There is no contract, deposit, utility bill or portal account.
4. The guest can extend, change to a monthly stay, or check out.
5. At check-out, staff check the room first. The guest pays for any damage or lost key, and the stay ends.

---

# Module 1: Tenants

## Who has a tenant record

| Person | Tenant record | Portal account |
|---|---|---|
| Main tenant of a whole room | Yes | Optional |
| Monthly bed spacer | Yes | Optional |
| Daily guest | Yes | No |
| Occupant of a whole room | No, listed under the main tenant's stay | No |
| Guardian of a minor | No, listed on the minor's record | No |

Each person has **one permanent record**. A returning tenant uses the same record, so their full history stays together.

## Information collected

Only what has a clear purpose is collected, and only when it is needed.

| When | Information |
|---|---|
| Registration | Full name and mobile number |
| Before reserving | Sex, because bed rooms are male-only or female-only |
| Before move-in or check-in | Date of birth and a valid ID |
| Before move-in, monthly tenants | Home address and emergency contact |
| Optional | Email address, needed only for the portal. Any working address is accepted |

Job, school, religion and similar details are not collected.

**Occupants of a whole room** give their name, contact number, relationship to the main tenant and date of birth. Adult occupants must also show an ID. DAMS saves only its type and last 4 digits, with no photo. Children need only a date of birth.

**Privacy consent.** The law treats age and government ID numbers as sensitive.

- Before recording a date of birth or ID, staff show the person the privacy notice and ask for their consent. DAMS saves the date and the version of the notice.
- Each adult occupant gives their own consent. A parent or guardian gives it for a child.
- People without a portal account sign a printed copy.

## Registering a tenant

1. Staff search by name or mobile number.
2. If the person is found, staff use that record. If not, they fill in the form.
3. Before saving, DAMS looks for a similar name, mobile number, date of birth or email address.
4. If there is a match, staff choose **Use this record** or **Different person**. The choice is logged.
5. If the matching record has a past eviction or an unpaid balance, staff cannot choose **Different person**. An admin decides, with a reason. The same applies to occupants.

In other cases, the check warns instead of blocking, because relatives may share a phone number and different people may have the same name. Registering does not reserve or occupy a room.

If two records for the same person both have history, an admin archives the extra one and links it to the correct record. Its receipts stay unchanged.

## Statuses

DAMS works out the status from real records. Nobody sets it by hand.

| Status | Meaning |
|---|---|
| **Registered** | Has a record, but no reservation or stay |
| **Reserved** | Has an upcoming reservation with a confirmed payment |
| **Current** | Living there now |
| **Settling** | Moved out, but the balance or deposit is still open |
| **Former** | Moved out and settled, or the remaining balance was marked uncollectible |

If more than one applies, DAMS shows the first one in this order: Current, Settling, Reserved, Former.

## Valid ID

- An ID is required before move-in or check-in, not at registration. School IDs are accepted.
- If a person has no ID, only an admin can allow the move-in, with a reason.
- The ID photo is erased **1 month** after the tenant becomes Former. If the person never moved in, the month counts from their last activity.
- After that, only the ID type and last 4 digits remain. Other personal details are removed later; see [foundation.md](foundation.md#keeping-and-removing-personal-data).
- An admin can pause the erasing during a dispute, with a reason.

## Tenants under 18

- A parent or guardian is required before move-in: name, relationship, contact number and ID.
- The guardian gives the privacy consent.
- The guardian signs the contract.
- If the guardian gives an email address, they receive copies of bills, receipts, reversals and overdue notices. They have no login.
- When the tenant turns 18, staff are reminded to have them sign their own contract. The emails stop unless the tenant agrees to continue.
- Refunds for a minor may be given to the guardian.
- For a daily stay, the accompanying adult must be the registered guest.

## Warnings about past stays

DAMS warns staff when a person has a **past eviction** or an **unpaid balance**. The check runs when someone reserves, moves in, transfers, or is added as an occupant.

- Staff cannot continue. An admin decides and must give a reason.
- Staff without permission to see balances are told only that there is an unpaid balance, not the amount.
- Every occupant is checked, so an evicted person cannot return unnoticed under someone else's name.

## Balances that are never paid

A former tenant who never pays would otherwise stay in Settling forever.

- From **90 days** after move-out, an admin can mark the balance **uncollectible**. It needs a reason, recorded attempts to contact the tenant, and Financial approval.
- DAMS reminds the admins on that day, and every 30 days after, while the tenant is still Settling. Otherwise the ID photo would be kept forever.
- The tenant becomes Former, and the portal and ID photo periods start.
- The debt is never erased and never counted as income. The warning still appears if the person returns.
- If the person pays later, the payment is recorded normally and the mark is removed.

## Which staff can see a tenant

- The record saves the building where the person was registered.
- Staff see tenants who registered, reserved or stayed in one of their assigned buildings, and only the stays and bills from those buildings.
- If a duplicate belongs to another building, staff see only the name and that a record exists. They can choose **Use this record**.

## Functions: Tenants

| Function | Who | Approval | Conditions |
|---|---|---|---|
| View tenants | Admin, Front Desk, Management, Cashier | None | Staff: assigned buildings only |
| Register or edit a tenant | Admin, Front Desk, Management | None | Duplicate check first |
| Correct a tenant's name | Admin | None | Documents already issued stay as printed |
| See contact details and IDs | Admin, Front Desk, Management | None | Extra permission for each |
| See balances | Admin, Cashier, Management | None | Extra permission |
| Allow a person with a warning, or without an ID | Admin | None | Reason required |
| Archive or restore a tenant | Admin | None | Reason; not while Current, Reserved or Settling |
| Mark a balance uncollectible | Admin | Financial | See the rules above |
| Pause erasing an ID photo | Admin | None | Reason required |

Cleaning and Maintenance staff cannot open tenant records. Maintenance staff see only the tenant's name and room on a repair request.

---

# Module 2: Room Assignments

Every assignment is a **stay**. When something major changes, the old stay ends and a new one starts, so history is never overwritten. A person has one active stay at a time, unless they rent several whole rooms.

## Moving in

A stay starts only when this checklist is complete:

1. The room or bed is free, available and not reported as unsafe, and matches the tenant's sex.
2. Any warning has been cleared by an admin.
3. Privacy consent is given, and the ID is recorded, with the guardian's details if the tenant is under 18.
4. All occupants are listed and checked, for a whole room, and the capacity is not exceeded.
5. The contract is signed (monthly stays).
6. The first month's rent and the deposit are paid (monthly), or all nights are paid (daily).
7. The room checklist is filled in and the keys are given.

**Nobody moves in on an unconfirmed payment.** A guest who paid by GCash or bank transfer waits until it is confirmed, or pays cash. Taking cash needs the Cashier role, so night staff may need that role too.

Afterwards, a monthly tenant who gave an email address is invited to the portal. The address is printed on the contract, so the tenant confirms it by signing.

Tenants who already live there when DAMS is installed are entered once as [opening records](foundation.md#opening-records).

## Room checklist

A short list of what is in the room or bed space, such as bed, mattress, cabinet, fan and key. Admins set the items once for each room or bed.

- At move-in, staff mark each item **Good**, **Damaged** or **Missing**, with a photo of anything not Good. The tenant signs it.
- At move-out, staff check the same list. Only new damage can be charged. Normal wear is never charged.
- For daily guests, staff fill in the same list without a signature and check it before check-out.

## Contracts

Contracts are for monthly stays. Daily guests receive a printed slip.

1. Staff ask how long the tenant plans to stay. DAMS fills in **6 months**, and staff can change it. The minimum is 1 month, and the owner can set a longer one.
2. DAMS prints the contract with the exact end date. The tenant signs it on paper, and staff upload a copy.
3. Staff and the tenant are reminded **30 days** before it ends, or 7 days before for a 1-month contract.
4. When it ends, the tenant renews, leaves, or continues **month-to-month** if nobody acts.

| | Fixed contract | Month-to-month |
|---|---|---|
| End date | Yes | None |
| Rent | Stays the same until the contract ends | May change, with at least 30 days' notice |
| Leaving | At the end date without approval | With 30 days' notice, without approval |

- **Overdue bills:** staff cannot renew the contract. An admin can allow it with a reason. If it is not renewed and the tenant stays, the stay continues month-to-month.
- **Rent increase check:** DAMS compares the new rent with the rent the tenant pays now. If the increase is above the cap in Settings, or is the second within a year, staff cannot continue. An admin decides and must give a reason.
- **Renewing at a higher rent:** the tenant adds to the deposit to match when signing. An admin can keep the old amount with a reason.

The terms the contract must state are listed in [legal-basis.md](legal-basis.md).

## Transfers

A transfer moves a tenant to another room or bed. The old stay ends and a new one starts.

- The contract end date and billing dates stay the same. The new room's rate applies.
- A reason and a signed transfer slip are required. No approval is needed.
- The move-in checks run again, and the old room is checked for damage.
- Staff can transfer only between their assigned buildings.
- Two tenants can swap beds in one step.
- A tenant with overdue bills needs an admin's permission, with a reason. Any debt follows the tenant, not the room.

| New room | What the tenant pays |
|---|---|
| More expensive | The difference for the days left in the paid month, compared with the highest rent already charged for that month. Then the new rent |
| Cheaper | Nothing is returned for the current month. The new rent starts next month |

The deposit stays the same until the contract ends. If it is now more than two months of the new rent, the extra is returned.

**If the owner causes the transfer**, such as for repairs, it is never blocked by overdue bills. The tenant pays nothing extra for a more expensive room until the contract ends. If the new room is cheaper, the difference is returned with Financial approval.

### Temporary move

Used when a tenant cannot use their room or bed during a repair but will come back. It is not a transfer.

- **Their own room or bed stays theirs.** Nobody else can rent it. The stay, rent, contract, deposit and billing dates do not change.
- Staff choose a free and safe room or bed that matches the tenant's sex, and enter the start date, the expected return date and the repair task. The return date can be extended.
- No approval is needed, and overdue bills never block it. For a whole room, everyone living there moves together.
- Staff fill in the room checklist for the temporary room and give the key.
- Utilities are charged by the days in each room. If they are included in the tenant's own rent, the owner pays them in the temporary room too.
- There is no rent credit for days in a temporary room.
- When the room can be used again, staff are reminded to move the tenant back. If the tenant wants to stay in the other room, it becomes a normal transfer.

**A daily guest who becomes monthly** follows the same process with the full monthly checklist. Unused paid nights become credit toward the first month.

## Moving out

There is one move-out process with a required reason. The reason decides the approval and whether DAMS warns staff if the person returns.

| Reason | Approval | Warning if they return |
|---|---|---|
| Contract ended | None | No |
| Tenant gave 30 days' notice (month-to-month) | None | No |
| Tenant leaves early or with short notice | Tenancy | No |
| Room is dangerous | None before leaving; an admin reviews it afterwards | No |
| Ended by owner | Tenancy | No |
| Evicted | Tenancy, with the court document | Yes |
| Abandoned | Tenancy | No |
| Deceased | None, recorded by an admin | Not applicable |

An unpaid balance always causes a warning, whatever the reason.

**Steps**

1. Staff record the move-out date and reason. DAMS checks the reason and asks for approval if needed.
2. On the day, staff check the room against the checklist and collect the keys. The tenant signs the checklist, which is the proof of the move-out date. Staff upload a photo of it.
3. The stay ends. The tenant becomes Settling, or Former if nothing is open.
4. The deposit is returned in two steps: most of it on move-out day, and the rest within 30 days, after the last utility bill is known.
5. DAMS creates a cleaning task for the bed or room.

**Rules**

- **DAMS checks the dates itself.** "Contract ended" can be chosen only if the contract has ended by the move-out date. The 30 days' notice counts from the day it was recorded in DAMS, by the tenant or by staff.
- **Past dates need an admin.** Staff cannot enter a notice or move-out date earlier than today. An admin can, with a reason and a photo of the signed paper.
- DAMS never moves anyone out by itself. If the date passes, staff are reminded.
- A tenant can cancel or change the move-out date until someone pays for that room or bed. After that, the reservation stands, and the tenant transfers to another free room or bed or leaves as planned.
- Others can reserve the room or bed from the move-out date. If the tenant has not left by then, the incoming guest chooses another bed or a full refund.
- Once any day of a rental month is used, that month's rent is kept. DAMS warns the tenant and staff before a new month begins.
- A tenant who leaves a contract early owes nothing for the remaining months. The deposit is returned minus what is owed.

### Room is dangerous

Used when staying would seriously endanger the tenant's life or health, such as a ceiling about to collapse. Article 1660 of the Civil Code lets the tenant end the lease at once.

- The tenant can leave right away, even during a fixed contract. No notice or approval is needed first.
- Staff record the reason and report the problem in Maintenance as unsafe to use.
- An admin reviews the reason afterwards and records the decision:

| Decision | Result |
|---|---|
| The room was dangerous | The owner is responsible. The unused paid days are returned with Financial approval |
| The room was not dangerous | It counts as leaving early, and the unused rent is not returned. The admin must add a reason and photos, and the tenant is told. The deposit follows the normal rules |

### Ended by owner

Used when the owner needs the room back and the tenant did nothing wrong, such as for a renovation.

- An admin requests it with a reason. It needs Tenancy approval and at least **30 days' notice**. If the notice is given in person, a [signed copy](foundation.md#when-a-notice-does-not-arrive) is needed.
- It is not allowed during a fixed contract.
- For a **covered room**, the admin must choose a legal reason: the owner needs it for personal use, an official order requires repairs, or the contract has expired. If the owner needs it for personal use, the contract must have ended and at least **3 months' notice** is required.
- Unused paid days are returned with Financial approval. DAMS first suggests the last day of the paid month.

### Evicted

An eviction goes through the court, and DAMS only records the result.

- An admin requests it and uploads the court document. Without it, the request cannot be sent.
- If the tenant leaves without a court case, a different reason is used, such as leaving early or Ended by owner.

### Abandoned

All of these must be true before an admin can request it:

1. Nobody has seen or reached the tenant for **30 days**.
2. The rent is unpaid.
3. At least **3 contact attempts** are recorded, including the emergency contact.
4. A written final notice was given.

After Tenancy approval, billing stops. Two people list and photograph the belongings, which are stored and not thrown away. The owner should confirm the legal steps before entering or clearing the room.

### Deceased

- An admin records it with a supporting document.
- New bills and reminders stop, and the portal closes. The rent for the paid month is kept, and the family has until its end to collect the belongings.
- The belongings are listed and photographed.
- The remaining deposit is released only with proof that the receiver represents the heirs. Their ID details and signature are recorded. If relatives disagree, it is held until they settle it.
- In a whole room, another occupant can become the main tenant.

## Changing the main tenant

Used when the main tenant leaves a whole room and another occupant stays.

1. The old main tenant's stay ends. If the contract has not ended, this needs Tenancy approval. If they have overdue bills, an admin must allow the change, with a reason.
2. The new main tenant gets their own record, ID check, contract and deposit, and a new stay starts.
3. Their rent starts the day after the month that is already paid, so the same days are not charged twice.
4. Each person keeps their own bills. The old tenant's deposit is settled with them.
5. The old main tenant must really leave. If they come back as an occupant, the [warning check](#warnings-about-past-stays) runs like for anyone else.

When other occupants come or go, staff record the dates. Their names stay on the stay until DAMS removes them together with the main tenant's personal details; see [foundation.md](foundation.md#keeping-and-removing-personal-data).

## Daily guests who overstay

Staff are notified after check-out time and choose:

- **Extend:** the guest pays before the extra nights begin. It is blocked if someone else reserved the bed, but staff can transfer the guest to a free bed.
- **Check out:** the stay ends.

A daily guest who leaves early needs no approval. Staff check the room, and DAMS calculates the refund for the unused nights. The first night is always kept.

## Fixing mistakes

| When | How |
|---|---|
| Before the stay starts | Edit it normally |
| After it starts, with the wrong room, dates or rate | An admin asks to mark the stay **Voided**, with a reason. The request includes the correct stay, if there is one. After Tenancy approval, both change at the same moment. Payments are corrected with a reversal |

## Functions: Room Assignments

| Function | Who | Approval |
|---|---|---|
| View stays | Admin, Front Desk, Management, Cashier | None |
| Move in, transfer, renew, extend a daily stay | Admin, Front Desk, Management | None |
| Make a temporary move, or record the return | Admin, Front Desk, Management | None |
| Allow a renewal, transfer or change of main tenant with overdue bills | Admin | None, reason required |
| Record a normal move-out or a daily check-out, including an early one | Admin, Front Desk, Management | None |
| Enter a notice or move-out date in the past | Admin | None, reason and photo of the signed paper required |
| Record a move-out from a dangerous room | Admin, Front Desk, Management | None before leaving; an admin reviews it afterwards |
| Request an early or short-notice move-out | Admin, Front Desk, Management | Tenancy |
| Request Ended by owner, Evicted or Abandoned | Admin | Tenancy |
| Record a deceased tenant | Admin | None |
| Void a stay | Admin | Tenancy, reason required |
| Set the checklist items | Admin | None |

Staff work only in their assigned buildings. Cleaning and Maintenance staff have no access to this module.

---

# Module 3: Tenant Portal

The portal is optional and designed for phones first. Tenants without an account do the same things at the front desk.

## Pages

| Page | What it shows |
|---|---|
| **Home** | Balance, next due date and announcements |
| **Bills & Payments** | Bills with their calculation, payments, receipts and deposit |
| **My Stay** | Room or bed, rate, contract dates and copy, past stays |
| **Requests** | Their requests and the progress of each |
| **Profile** | Their personal details |

Tenants see only their own information. They never see roommates' names or details, staff notes, warnings, or their stored ID photo (only its type and last 4 digits).

## Access by status

| Tenant status | Portal access |
|---|---|
| Registered, Reserved | None |
| Current | Full |
| Settling | View only, plus uploading proof of payment |
| Former | View only for 30 days, then closed |

After the portal closes, staff can still print old receipts. A returning tenant uses the same account, with a new invitation and a new password.

## Requests

A request never changes anything by itself. Staff must act on it.

| Request | How it works |
|---|---|
| **Repair** | The tenant describes the problem, adds a photo and chooses Normal or Emergency. They also say whether the room is still safe to use and when staff may visit. They see its progress, can say whether it was fixed, and can cancel it before work starts. Details are in [maintenance.md](maintenance.md) |
| **Renew contract** | The tenant chooses a length, then signs at the desk |
| **Move out** | The tenant chooses a date. **Month-to-month:** the 30 days' notice counts from the day the request is sent, and an earlier date needs Tenancy approval. **Fixed contract:** leaving on the end date needs no approval, and leaving before it needs Tenancy approval |

Transfers are arranged with staff, who know which rooms are free.

## Paying

Tenants pay cash at the desk, or send money by GCash or bank transfer and upload proof. DAMS never connects to GCash or a bank.

1. The tenant sends money to an account shown in the portal.
2. They upload the screenshot, amount, reference number, date and sender's name. The payment shows as **Waiting for confirmation**, with the date and time it was received.
3. An authorized person checks the real account and types the amount, reference number, date and sender's name they see there. DAMS compares them.
4. The payment becomes **Confirmed** or **Rejected**. The balance changes and a receipt is created only when it is confirmed.

**Protection for the owner**

- By default, only admins confirm GCash and bank payments. An admin can give the "Confirm GCash and bank payments" permission to a trusted staff member.
- A reference number cannot be used twice. If another tenant sends the same number, admins are alerted. One transfer may be split between tenants, such as siblings, up to the amount that arrived.
- Nobody can confirm their own payment.

**Protection for the tenant**

- The payment date is the day the money was sent, not the day it was checked.
- A bill is not marked Overdue while a proof that would pay it in full is waiting. If the proof is rejected, it becomes Overdue from its normal date.
- Staff and admins are reminded if nobody checks the proof within 1 day.
- A rejection needs a reason, and the tenant can ask an admin to review it.
- The portal says to pay only to the accounts shown there, and that DAMS never asks for a PIN, OTP or bank password.

**Payment accounts**

- The owner can have several GCash and bank accounts, each with its own on/off switch. Bank transfer stays off until an admin sets it up.
- Any admin can switch an account off at once, with a reason. It disappears from the portal, and all admins and affected tenants are told.
- Adding an account or changing its name or number needs Financial approval from an admin other than the requester, because it decides where the rent goes. Switching an unchanged account back on does not.
- Proof sent before an account was switched off is still checked and keeps its original date.

## Profile changes

Tenants can change their password, photo, phone number and emergency contact. For anything else, such as a wrong name, they ask staff. Every change is logged.

## Functions: Tenant Portal

| Function | Who | Approval |
|---|---|---|
| Use the portal | Main tenants on monthly stays, by invitation | None |
| Send or resend an invitation | Admin, Front Desk, Management | None |
| Close a portal early | Admin | None, reason required |
| Confirm or reject proof of payment | Admin, or staff with the permission | None |
| Add or change a payment account | Admin | Financial, not by the requester |
| Switch a payment account on or off | Admin | None |

- The tenant record shows the portal as **Not invited**, **Invited**, **Active**, **View only** or **Closed**.
- Staff can never log in as a tenant.
- A staff member who is also a tenant uses one account and switches between the two views. Each side is switched on and off separately.

---

# Shared information

## Starter role access

| Role | Tenants | Room Assignments | Contact details and IDs | Balances |
|---|---|---|---|---|
| Front Desk | View, create, edit | View, create, edit | Yes | No, only that a balance exists |
| Cashier | View | View | No | Yes |
| Management | View, create, edit | View, create, edit | Yes | Yes |
| Maintenance, Cleaning | None | None | No | No |

Admins have full access and can change what each role allows. In a small dormitory, one person can hold both Front Desk and Cashier.

## Default values

An admin can change these in Settings.

| Setting | Default |
|---|---|
| Contract length | 6 months |
| Shortest contract | 1 month |
| Reminder before a contract ends | 30 days (7 days for a 1-month contract) |
| Notice to move out | 30 days |
| No contact before a room can be abandoned | 30 days |
| Wait before a balance can be uncollectible | 90 days after move-out |
| ID photo kept after the tenant becomes Former | 1 month |
| Portal stays open after the tenant becomes Former | 30 days |
| Time to pay for a reservation | 24 hours, or until check-in if sooner |

## Worked examples

**A contract and a rent increase.** Juan moves in on January 1, 2027 with a 6-month contract at ₱3,000. Six rental months are 180 days, so it ends on June 29, and staff are reminded on May 30. In April, the rate for everyone rises to ₱3,030. Juan still pays ₱3,000 until June 29 and pays ₱3,030 from June 30.

**A shorter stay.** Juan wants only 2 months. If he says so before signing, staff make a 2-month contract and he leaves without approval. If he signed for 6 months and leaves after 2, it is an early move-out and needs Tenancy approval.

**A transfer.** Ana paid ₱3,000 for January 21 to February 19. On January 31, she moves to a ₱4,500 room with 20 days left. She pays (₱4,500 − ₱3,000) × 20 ÷ 30 = ₱1,000. From February 20, she pays ₱4,500.

**A temporary move.** Ana's room floods on March 2, and she sleeps in Room 105 until March 7. Nobody else can rent her bed, and she pays her normal rent. On March 7 she moves back, and her stay never ended.

**A new main tenant.** Carlo paid the rent until February 19 and leaves on January 31. His wife Dina stays. Dina signs her own contract and pays her own deposit, and her first rent bill starts on February 20.

**First to pay.** Maria reserves Bed C at 9 AM but has not paid. Ben pays cash for it at 2 PM and gets the bed. If Maria had uploaded her proof at 1 PM, the bed would have been locked for her.

**Changing a move-out date.** Juan gives notice for February 9. Nobody has paid for his bed, so he can cancel. If Maria had already paid to reserve it from February 10, he would have to transfer or leave as planned.

**A dangerous room.** Ana paid ₱3,000 for January 21 to February 19. On January 30, her ceiling is about to collapse and she leaves that day. The 20 days from January 31 are unused. An admin reviews it afterwards, and she gets ₱3,000 × 20 ÷ 30 = ₱2,000 back with Financial approval.

**A room that was not dangerous.** Ben leaves on January 30 because of a "collapsing ceiling". The admin's photos show only a small water stain. It counts as leaving early, so the rent for the other 20 days is not returned. Ben is told why, and he still gets his deposit under the normal rules.

**The room checklist.** The cabinet was marked Damaged when Juan moved in, so he is not charged for it. The fan was Good and is now broken, so he pays its real cost. The mattress is slightly worn, which is normal and not charged.

**An unpaid balance.** Juan leaves owing ₱8,000. His ₱3,000 deposit covers part of it, and ₱5,000 remains. After 90 days without an answer, an admin marks it uncollectible with Financial approval. Juan becomes Former, and staff are still warned if he returns.

## Why these rules were chosen

| Decision | Reason |
|---|---|
| Statuses are automatic | Staff forget to update them, and a former tenant would still show as Current |
| ID photos are erased | They are a risk once they are no longer needed |
| Warnings instead of a "do not rent" list | A manual list could be used unfairly |
| Every occupant is checked | An evicted person could return under a relative's name |
| A transfer creates a new stay | Editing the room number would lose the history |
| One move-out process with a reason | It stays simple, and DAMS can still treat each case correctly |
| Voiding a stay needs approval | It could otherwise hide an eviction or an early move-out |
| "Ended by owner" is separate from "Evicted" | A tenant who did nothing wrong should not get a warning |
| A tenant can leave a dangerous room before any approval | Safety cannot wait for an admin, and the law allows it |
| DAMS never moves anyone out by itself | A date passing does not prove that the person left |
| Requests need staff to act | A tenant's mistake cannot change a contract or a stay |
| Only admins confirm online payments by default | The person confirming must be able to open the owner's account |
| Account changes need approval, but switching off does not | Changing where the rent goes is risky, and stopping payments to a problem account is urgent |

## Connections with other modules

| Module | Connection |
|---|---|
| Users & Roles | Provides roles, assigned buildings and extra permissions |
| Authentication | Handles invitations, login and passwords |
| Approvals | Handles Tenancy and Financial approval requests |
| Properties & Rooms | Provides rooms, beds, rates and reservations; occupancy comes from stays |
| Billing | Creates rent bills from the contract; calculates deposits, transfer differences and damage charges |
| Utilities | Uses the move-in, transfer and move-out dates and the number of occupants to divide costs |
| Payments | Receives cash, confirms proof of payment and hands out refunds |
| Maintenance | Works on repair requests and creates a cleaning task after each move-out, check-out and transfer |
| Settings | Stores the default values, checklist items and payment accounts |
| Notifications | Sends reminders for contracts, move-out dates, overstays, unchecked payments, guardian emails and lost reservations |
| Reports | Shows uncollectible balances separately from income |

The legal basis for these rules, and the questions for a lawyer or accountant, are in [legal-basis.md](legal-basis.md).
