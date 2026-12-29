# Foundation Modules: Authentication, Users & Roles, Approvals, Notifications, Activity Log and Settings

The complete design of the six Foundation modules of DAMS (Dormitory and Apartment Management System), as of December 29, 2026.

**Status:** design final for now, approved by the project owner on December 29, 2026. It may be revised later. Nothing in these modules has been built yet. Some privacy questions still need advice; see [Still needs advice](#still-needs-advice). This document includes every fix from the [design review](design-review.md).

## Summary

- **Authentication** lets people in with an email address and a password, and protects their accounts.
- **Users & Roles** decides what each person can see and do, and in which buildings.
- **Approvals** holds major actions until an admin who covers the right area decides.
- **Notifications** tells the right people what happened, inside DAMS and by email.
- **Activity Log** records every action and every page opened. Nobody can edit or delete entries.
- **Settings** stores the values the other modules use. This document also covers backups.
- **Seeing and approving are separate.** Every admin can open the whole system, but only admins who cover an area can approve its requests.

## Background

Read this section first if you are new to the project, whether you are a person or an AI assistant.

DAMS is a web system for owners of dormitories and apartments in the Philippines. It is a student capstone project. Each owner has their own installation. The technology and coding rules are in [tech-stack.md](tech-stack.md).

Every other module depends on Foundation:

| Modules | Document |
|---|---|
| Properties & Rooms | [properties-and-rooms.md](properties-and-rooms.md) |
| Tenants, Room Assignments, Tenant Portal | [tenancy.md](tenancy.md) |
| Billing, Utilities, Payments, Expenses | [money.md](money.md) |
| Maintenance | [maintenance.md](maintenance.md) |
| Dashboard, Reports | [overview.md](overview.md) |

### Users

| User | What they can do |
|---|---|
| **Admin** | The owner or a business partner. All admins are equal, and every admin can open every module and request any change |
| **Staff** | Access comes from the roles an admin gives them, and only for their assigned buildings. A person can hold several roles |
| **Tenant** | Monthly tenants may have a portal account that shows only their own information |

### Rules for the whole system

1. **Nothing is deleted.** Records are edited, archived, deactivated or voided. The only exception is personal data that DAMS removes by itself after a set time. See [Keeping and removing personal data](#keeping-and-removing-personal-data). Nobody has a Delete button.
2. **Issued bills, payments and receipts never change.** Mistakes are fixed with a separate, linked entry that states the reason.
3. **Everything is recorded** in the activity log.
4. **The server checks access on every request**, using the person's current roles. Hiding a button is never the protection.
5. **Security, integrity and consistency come first** when a rule has to be chosen.

### Terms

| Term | Meaning |
|---|---|
| **Role** | A named set of permissions for staff, such as Cashier |
| **Approval area** | Financial, Property or Tenancy. It decides which requests an admin may approve |
| **Cover an area** | To hold that approval area |
| **Temporary cover** | An admin who approves for another admin between two dates |
| **Self-approved** | The same admin requested and approved the action |
| **Bell** | The list of notifications inside DAMS |
| **New device** | A browser or phone that the account has not used, or that DAMS no longer remembers |

### Using this document

- The project owner agreed to the rules in this document. Do not change a rule without asking them.
- If something is not covered here, ask instead of guessing.
- If this document and the code disagree, ask which one is right.

## Not included

- Sign in with Google, and authenticator apps
- Text messages (SMS), because providers charge for them
- Permissions given to one person outside their roles
- Approving from inside an email
- Different settings for each building, except those listed in [Settings](#settings)

Google sign-in, SMS and settings per building could be added later.

---

# Authentication

## First setup

1. When DAMS starts for the first time, it shows a **setup code** on the server.
2. The person installing it opens the "Set up DAMS" screen and enters the code, business name, their name, email address and password.
3. They confirm the email address, and become the first admin. They start with all three approval areas.
4. The screen locks permanently. This is the first entry in the activity log.

DAMS has no default accounts. The first admin has no special status afterwards.

## Invitations

- Every other account starts with an emailed invitation. Any working email address is accepted, not only Gmail.
- The link works **once** and expires after **3 days**. Sending a new one cancels the old one.
- The person creates their own password, so nobody else ever knows it.
- Tenants also accept the terms at this step. DAMS saves the date and the version they accepted. This is separate from the [privacy consent](tenancy.md#information-collected), which is given before their ID is recorded.
- Admins send and resend staff and admin invitations. Front Desk, Management and admins do so for tenants.
- Until a tenant accepts, Front Desk or Management may correct a typing mistake in the address.
- **The tenant confirms the address in writing.** It is printed on the contract they sign. A corrected address is printed and signed again. This stops staff from entering their own address and using the tenant's account.
- DAMS refuses an address that belongs to an admin or staff account. If a staff member is also a tenant, an admin links the tenant record to that person's account.

## Passwords

A password must have:

- At least 12 characters
- At least one uppercase letter, one number and one special character
- No common password, and not the person's own name or email address

Passwords do not expire. The page shows these rules as a checklist while the person types.

**Forgotten password.** DAMS emails a link that works once, for 30 minutes. After the reset, the account is logged out on every device. The page always says "If this email has an account, we sent a link", so strangers cannot learn who has one. An admin may send this link, but can never see or set someone's password.

## Logging in

| Rule | Detail |
|---|---|
| Wrong passwords | After 5, the account waits 15 minutes and its owner gets an email. It is never locked permanently, and the reset link still works |
| Many accounts tried from one device | DAMS slows that device down |
| New device | Admins, and staff who can confirm GCash and bank payments, also enter a 6-digit code sent by email. The code works once, for 10 minutes, and a new code cancels the old one. After 5 wrong codes, the 15-minute wait applies. The device is remembered for 30 days |
| Staff who are also tenants | See the staff view first, then can switch to "My Tenancy" |

| Who | Logged out after no activity | Must log in again after |
|---|---|---|
| Admins and staff, including staff who are also tenants | 30 minutes | 12 hours |
| Tenants | 7 days | 30 days |

Everyone has a **Log out of all devices** button and a list of their recent logins in their profile.

The emailed code does not help if the email account itself is stolen. Admins should turn on 2-step verification for their own email.

## Password asked again

DAMS asks for the password again before these actions, unless it was typed in the last 10 minutes:

- Approving a request
- Confirming a GCash or bank payment
- Adding or changing a payment account
- Changing someone's roles, buildings, email address or approval areas
- Deactivating or reactivating an account

## Changing an email address

Whoever controls the email address of an account can reset its password, so changes are checked.

| Whose address | Who changes it | Steps |
|---|---|---|
| **Staff or tenant** | An admin | The admin confirms the person's identity, face to face or by calling the number on record, and writes a reason. Nothing changes until the link sent to the new address is opened. The old address is told, and the account is logged out everywhere |
| **Admin** | Only that admin | Nobody else can change it directly |
| **Admin who lost access** | Another admin requests it | The admin concerned is notified at the old address and inside DAMS, and so are all other admins. The change waits **7 days**, which nobody can shorten. The admin concerned can cancel it during that time |

**No other admin can help.** This happens when the only admin, or every admin, has lost both the password and the email address. The person who manages the server runs a recovery command that sets a new email address for one admin, who then uses "Forgot password".

- The command works for any admin, but only on the server. There is no button for it in DAMS.
- It is recorded in the log, and all admins are notified at once.
- If another admin can still log in, use the 7-day request above instead.

---

# Users & Roles

## Accounts

- **One person has one account**, identified by its email address. Accounts are never handed to another person and never deleted, only deactivated.
- The only allowed combination is **staff and tenant**. An admin cannot also be a tenant. If an owner lives in the building, their room is marked Not available for rent, with the number of people living there, so that tenants do not pay for their electricity and water.
- **The staff side and the tenant side are switched on and off separately.** Losing the job does not close the portal, and moving out does not end staff access. Either change logs the person out on every device.
- Staff can never act on their own tenant record, such as recording their own payment.
- People may change their own password, photo and phone number. Tenants may also change their emergency contact. Everything else is changed by someone with access.
- Changes to access take effect at once. A deactivated person is logged out immediately.

## Roles and buildings

- **Roles decide what** a staff member can do. **Buildings decide where.** Admins assign both on the staff member's profile, and no approval is needed.
- A person with several roles has the access of all of them together.
- A role sets **View**, **Create** and **Edit** for each module. There is no Delete.
- Roles can be renamed or edited. They are never deleted.
- A role can be deactivated only when no active staff hold it. DAMS offers to move them to another role first. A deactivated role can be reactivated.
- Starter roles have a **Restore default** button. It resets the permissions but not who holds the role.

Each role also has these separate choices:

| Choice | Decides |
|---|---|
| **Six sensitive permissions** | View tenant ID documents; view contact and emergency details; view balances and payment history; export or print data; view the activity log; confirm GCash and bank payments |
| **Reports** | Which reports the role can open. Admin Review is always admin-only |
| **Does repair work, Does cleaning work** | Which maintenance tasks the person can take |
| **Announcements** | Whether the role can post announcements |

Admins always have every permission. "Export or print data" covers reports and lists. Printing a receipt, bill, contract or slip is normal work and does not need it.

## Starter roles

| Role | Can do |
|---|---|
| **Front Desk** | Tenants, with contact details and IDs. Reservations, move-ins, transfers and move-outs. Adds damage charges, uploads payment proofs, reads meters. Sees all maintenance tasks without costs. Occupancy report |
| **Cashier** | Views tenants, stays, bills and balances. Receives cash, uploads payment proofs, requests payment reversals. Collections and Unpaid Balances reports |
| **Management** | Everything Front Desk does. Also sees balances and payments, enters company bills, issues utility bills, requests bill reversals, special refunds and expenses, holds petty cash, manages maintenance and posts announcements. Collections, Unpaid Balances, Occupancy and Maintenance reports |
| **Maintenance** | Takes repair tasks, reads meters, requests expenses and sees its own |
| **Cleaning** | Takes cleaning tasks |

- **Every role** sees the rooms in its buildings, without the names of tenants and guests unless it can view tenants, can report a problem, and can record an emergency expense the person paid with their own money.
- **No starter role** has the export, activity log or payment confirmation permission. An admin adds those on purpose.

Management is a staff supervisor, such as a caretaker. It is not an admin.

## Staff leaving and returning

- Deactivating a staff member is never blocked, because access may have to stop at once. If they are also a tenant, only the staff side closes.
- DAMS first lists their open tasks, uncounted cash, petty cash and waiting requests.
- An admin then counts the cash and records the result. It stays on the admins' list until it is settled.
- Open tasks are reassigned or left unassigned. Waiting requests stay, and admins decide them.
- A returning person uses the same account with a new invitation and a new password. An admin assigns roles and buildings again.

## Admins

| Situation | Rule |
|---|---|
| **Adding an admin** | All other active admins must approve. One rejection stops it, and silence is never a yes. The invitation is sent only after approval. An admin who is alone can invite directly |
| **Staff becoming an admin** | The same rule and the same account. Their roles and buildings are removed, and their history stays |
| **Returning admin** | The same rule, with no approval areas at first |
| **Removing an admin** | Another admin requests it and sets a deadline 7 to 30 days ahead. Without an objection, it goes through. An objection stops it, and the partners settle it outside DAMS |

For a removal:

- The admin concerned is notified at once, with the exact deadline.
- The deadline can be extended or the request withdrawn, but the deadline is never shortened.
- An admin can never approve their own removal.
- There is always at least one active admin.

---

# Approvals

## Who approves

| Area | Covers |
|---|---|
| **Financial** | Money leaving or being corrected, and rules about money |
| **Property** | Rooms, rates and availability |
| **Tenancy** | Stays that end early or against the plan, and stays recorded by mistake |

- An admin may cover several areas or none.
- An admin who covers an area may approve their own request, and it is marked "self-approved". Sensitive money is the exception; see below.
- Staff may request some actions for their buildings, but never approve.

### Sensitive money needs a second admin

The requester cannot approve these, even if they cover Financial:

- An owner withdrawal
- An expense or repayment that is paid to the requester. The request states who receives the money
- Adding a payment account, or changing its name or number

If nobody else covers Financial, the requester first gives the area or temporary cover to another admin. Someone who is the only active admin may still approve alone, marked "self-approved".

### Giving and taking areas

- **Giving:** any admin may give an area to **another** admin, never to themselves. All admins are notified. New admins start with none.
- **Giving up:** an admin may give up their own area at any time, unless they are the only one covering it.
- **Temporary cover:** before being away, an admin names another admin with a start and end date. It ends by itself, and decisions are marked "covering for" that admin. The cover cannot approve their own requests in that area.
- **Taking an area from someone who does not agree or cannot be reached:** another admin requests it and names who takes over. The deadline and objection rules are the same as for [removing an admin](#admins). Both changes happen at the same moment, so an area is never empty.

## The life of a request

| Step | Rule |
|---|---|
| **Sent** | It cannot be edited. The requester may withdraw it before a decision and send a corrected copy |
| **Waiting** | It waits until someone decides. Nothing changes in the meantime |
| **Approved** | One admin covering the area is enough, and the first decision counts. DAMS checks all conditions again at that moment and blocks the approval if they are no longer met |
| **Rejected** | A reason is required, and the rejection is final. A new request is linked to it |
| **Date passed** | If the date in the request has passed, it cannot be approved. It is withdrawn and copied with a new date, or rejected |

**Reminders:** admins covering the area after 2 days, all admins after 5 days, then all admins once a week. The list shows the longest-waiting request first.

**Cancelling an approved change.** A change that has not started yet, such as a rate increase next month, can be cancelled with a new request, a reason and approval from the same area. Everyone who was told about the change is told it was cancelled. After it starts, the correction rules of its module apply.

**Who sees requests.** Admins see all of them. Staff see only the ones they sent, with the result and the reason.

**Decisions are made only inside DAMS.** The email only links to the request.

## What needs approval

| Area | Action |
|---|---|
| **Financial** | Every expense, any amount spent above what was approved, and the electric or water company's bill |
| | Reversing a bill, a payment or an approved expense |
| | Special refunds and credits, including repaying a tenant's urgent repair |
| | Returning unidentified money to its sender |
| | Damage charges that are not on the price list |
| | Marking a balance uncollectible |
| | Owner withdrawals. [Second admin needed](#sensitive-money-needs-a-second-admin) |
| | Adding a payment account, or changing its name or number. Second admin needed |
| | Changing the refund rules, the price list, or how utilities are charged. Opening a petty cash fund or changing its amount |
| **Property** | Adding, archiving or restoring properties, buildings, floors, rooms and beds |
| | Changing a rate, capacity, room type, the male, female or mixed setting, or whether the Rent Control Act covers a room |
| | Marking a room Not available for rent, and making it available again |
| **Tenancy** | Leaving early or with short notice |
| | Ended by owner, Evicted or Abandoned |
| | Changing the main tenant before the contract ends |
| | Voiding a stay that was recorded by mistake |
| **Special rules** | Adding an admin: all other admins |
| | Removing an admin, or taking an area: 7 to 30 days to object |
| | Changing the email address of an admin who lost access: 7-day wait |

Anything not listed needs no approval, but it is still recorded. The conditions of each action are in its module's document.

---

# Notifications

## How they are sent

| Level | How | Used for |
|---|---|---|
| **Urgent** | Bell and email at once | Danger, and changes to money accounts or admin access |
| **Normal** | Bell at once. Email only if the person must act or needs a copy | Daily work |
| **Daily list** | One email at 8 AM, and the bell | Reminders that can be read together |

- People may turn off the **emails** for Normal notices and daily lists. The bell always stays on.
- These emails cannot be turned off: urgent notices, security emails, and a tenant's bills, receipts, reversals and overdue notices.
- Staff receive notices by **permission and building**, not by role name, so custom roles work without extra setup. If a building has nobody with the permission, admins receive them.
- The bell shows the last 90 days. Older notices stay in the records, with the time each was sent and opened in DAMS.

A free Gmail account can send only about 500 emails a day, which is another reason for the daily list.

## Who gets what

**Urgent**

| Notice | Who |
|---|---|
| Emergency repair | All admins, and the building's Management and Maintenance staff. Admins again after 1 hour if nobody takes it |
| Bed or room not safe to use. It stays blocked until an admin acts | All admins |
| Payment account added, changed or switched off | All admins. Affected tenants too, when one is switched off |
| Owner withdrawal | All admins |
| Request to add or remove an admin, take an area, or change an admin's email address | All admins, including the person concerned |
| Approval area or temporary cover given | All admins |
| Wrong-password wait, or email address changed | The owner of the account |
| Backup failed, or DAMS restored from a backup | All admins |
| Recovery command used on the server | All admins, including the person concerned |

**Normal**

| Who | Notices |
|---|---|
| **Admins** | Request waiting, and its reminders. Setting changed. Cash count difference, or a missing count. Missed weekly account check. Under maintenance end date passed. Repaired room ready to reopen. Move-out from a dangerous room to review. Same repair sent back twice. Two estimated meter readings in a row. Same payment reference number sent by two tenants |
| **People who can confirm payments, and admins** | Payment proof not checked after 1 day |
| **Staff** | Result of their own request. Task given to them. Guest staying past check-out. Move-out date passed. Reserved guest did not arrive. Reservation lost because someone else paid first, so staff can contact the guest. Repaired room ready for a tenant on a temporary move. Minor tenant turned 18 |
| **Management and admins** | Monthly expense ready to complete |
| **Tenants** | New bill, receipt, rejected proof, overdue bill. Bill or payment reversed. Rate or utility charge change. A change they were told about is cancelled. Rental month about to end. Contract ending. The owner is ending the stay. Room visit. Repair update. Decision about a dangerous room they left. Result of their request. Announcements |
| **Guardians of minors** | Copies of bills, receipts, reversals and overdue notices, by email only |

**Daily list**

| List | Who |
|---|---|
| Overdue bills, with 2 or more unpaid rent bills highlighted | Admins |
| Late tasks | Management for their buildings, and admins |
| Contracts ending soon | Staff who handle room assignments, and admins |
| Tenants still Settling 90 days after move-out, repeated every 30 days | Admins |

The tenant is told about the end of a contract on the same day as staff.

## What an email may contain

| May include | Never includes |
|---|---|
| Name, bill amount, due date, receipt number | Passwords, ID numbers or ID photos |
| Date and time of a room visit | Other tenants' names or debts |
| "A request is waiting for you", with a link | Payment screenshots |
| | **The owner's GCash or bank account number** |

Because DAMS never emails a payment number, tenants can treat any email that has one as fake. Payment accounts are shown only in the portal.

Guardians have no login, so their emails show the full bill or receipt. The "never" list still applies.

## When a notice does not arrive

- DAMS tries a failed email again for up to 24 hours. Notices missed while DAMS was off are sent when it starts again.
- After that, the notice is marked **Not sent** and shown on the tenant's record.
- If every email is failing, all admins see a warning inside DAMS.
- Login codes and password links are not sent again, because they expire. The person asks for a new one.
- DAMS knows that an email was sent, not that it arrived. Failure messages go to the DAMS Gmail inbox, so an admin should check it.

**Tell in person.** Front Desk and Management have a list of people who must be told another way: tenants without an account or email address, daily guests, and anyone with a notice marked Not sent. Staff record the date and how the person was told: face to face, by call or with a printed copy. A reversal must be told by someone other than the person who requested it.

**Signed notices.** A rent increase, or a notice that the owner is ending a stay, needs more proof when it is given in person. The tenant signs a printed copy, and staff upload a photo of it. If the tenant refuses to sign, a second person signs as a witness. Until the photo is uploaded, the notice counts as not given.

## Announcements

- Admins post for any building. Staff whose role allows it, such as Management, post for their assigned buildings.
- The writer chooses who sees it: everyone, a property or a building.
- It shows on the portal's Home page until its end date. Emailing it is optional.
- It can be corrected or taken down, but not deleted. A corrected one shows "Edited", and the log keeps the old text.

---

# Activity Log

## What is recorded

| Tab | Contents |
|---|---|
| **Actions** (opens first) | Changes, approvals, payments, logins, wrong passwords, ID photos opened, prints and exports |
| **Pages opened** | Every page or record opened and every search, by staff, admins and tenants |

Clicks that only open a menu or close a box are not recorded. The portal and the staff rules must tell people that their activity is recorded.

## What an entry shows

| Detail | Example |
|---|---|
| When | December 28, 2026, 2:10 PM |
| Who | Carla Reyes (Cashier), or "DAMS (automatic)" |
| What | Edited a tenant's phone number |
| Which record | Ana Santos, Building A |
| Before and after | 0917 111 2222 → 0918 333 4444 |
| Reason | "Ana changed her number", when a reason is required |
| Labels | Self-approved, Same person, Covering for |
| Where from | Device and network address |

Passwords, login codes and ID photos are never copied into the log.

## Protection

- **Nobody can edit or delete an entry.** Actions are kept. Pages opened are removed by DAMS after 1 year.
- When DAMS removes a person's details, it also blanks those details in the "before and after" of their Action entries. The entry itself stays, with who acted, when and what they did.
- The database login that DAMS uses every day may only add and read entries. The automatic removal uses a separate login that can do nothing else. Someone with the main database password could still change them, so very few people should have it.
- **An action and its entry are saved together.** If the entry fails, the action is not saved, and the person sees an error. The same applies to opening an ID photo.
- Ordinary pages still open if their entry fails, so a small problem does not stop all work.

The log grows quickly, by roughly 1 million entries a year with 10 busy staff. It needs database indexes for searching.

## Who can see it

- **Admins** see everything.
- **Staff with the "view the activity log" permission** see only the Actions of their assigned buildings, and only details they could already open elsewhere.
- Entries about admins, approval areas, salaries and logins, and the whole Pages opened tab, are admin-only.

The log can be searched by person, date, building, module and type of action.

---

# Settings

## Rules

1. **Only admins** open and change Settings. Every change is recorded, and all admins get a notice with the old and new value.
2. **[F]** in the list means the change needs Financial approval.
3. **Each setting has a lowest and highest value.** For example, a deposit is zero to two months' rent.
4. **Security rules are not in Settings.** Password rules, login limits, waiting periods for admins and the rule that nobody can delete records are fixed.
5. **A change applies only to new things.** Signed contracts, issued bills and paid reservations keep the values they started with.
6. **One value applies to the whole business**, except how utilities are charged and the meter reading date, which belong to each building, and the petty cash amount, which belongs to each fund.

## Settings list

| Group | Settings and defaults |
|---|---|
| **Business** | Business name, address, phone number and email address. Name and contact details of the person responsible for privacy. Time the daily list is sent (8 AM) |
| **Reservations** | Time to pay (24 hours). Check-in and check-out times. When a monthly guest does not arrive: follow-up (3 days), and staff may cancel (7 days without contact). Refund rules **[F]** |
| **Contracts** | Default length (6 months). Shortest length (1 month). Ending reminder (30 days, or 7 for a 1-month contract). Move-out notice (30 days) |
| **After move-out** | Final deposit settlement (30 days). Portal stays open (30 days). ID photo kept (1 month). Wait before Uncollectible (90 days). No contact before Abandoned (30 days) |
| **Billing** | Rent bill issued (5 days before the month). Overdue (after the first 5 days). Days to pay utilities (7) and damage (7). Deposit (1 month's rent). Stronger alert (2 unpaid rent bills). Rent increase cap. Price list **[F]** |
| **Payments and Expenses** | Payment accounts **[F]**. Unchecked proof reminder (1 day). Weekly check day. Time to record an emergency expense (24 hours). Expense categories. Petty cash funds, each with a holder and an amount **[F]** |
| **Utilities** | How each building is charged **[F]**. Meter reading date |
| **Privacy** | Personal details of former tenants (5 years) and of people who never moved in (1 year). Signed papers, eviction documents and death documents (10 years). Pages opened (1 year) |
| **Maintenance** | Normal task (3 days). Emergency (1 day). Second emergency alert (1 hour). Longest hold a worker can set (7 days). Time to answer Fixed or Not fixed (3 days). Visit notice (24 hours) |

Switching a payment account off, or switching the same unchanged account back on, needs no approval. Room types and room checklists are managed in Properties & Rooms and Room Assignments.

**Empty settings.** A **Finish setup** list shows admins what still has no value. Only the feature that needs the value is blocked, with a message that says why. DAMS never guesses a value.

## Opening records

Used once, when a business that already has tenants starts using DAMS.

| What is entered | Detail |
|---|---|
| Tenants and stays | Real move-in date, room or bed, rent, contract dates and the start of the next rental month |
| Money held for tenants | Deposits and credits |
| Money tenants owe | Unpaid balances, with the original due dates |
| Business money | Cash and bank balances on the starting day |
| Meters | The latest electricity and water readings |

- Only admins enter them. An admin who covers Financial checks the totals and closes the step. After that, the normal rules apply.
- Every entry is marked **Opening record**. Nothing counts as income, and no DAMS receipt is created. A later payment of an old balance is recorded normally and counts as income.
- The move-in payment checks are skipped, because these people already live there. Privacy consent and a valid ID are still needed.
- DAMS issues its first bills from the next rental month, so no month is billed twice.

## Keeping and removing personal data

The Data Privacy Act allows personal data to be kept only as long as it is needed. DAMS removes it by itself every night, and records each removal in the log.

| Data | Removed |
|---|---|
| ID photo | 1 month after the tenant becomes Former |
| Pages opened | 1 year after the page was opened |
| Details of a person who registered but never moved in | 1 year after their last activity |
| Phone number and photo of a former staff member | 1 year after the staff account is deactivated, unless they are still a tenant |
| A former tenant's personal details | 5 years after they become Former, or 10 years if they still owe money |
| Copies of signed papers: contract, room checklist and notices. Court documents of an eviction. Documents about a tenant's death, with the ID details of the person who received the deposit | 10 years after they become Former |

- **Personal details** are the mobile number, email address, home address, date of birth, ID type and last 4 digits, emergency contact, the names and details of guardians and occupants, payment screenshots, and photos sent with requests.
- **What stays:** the tenant's own name, their stays with the number of occupants, bills, payments and receipts, and warnings about a past eviction or unpaid balance. A payment keeps its amount, reference number, date and sender's name after its screenshot is removed. The accounts remain complete.
- An admin can pause a removal during a dispute, with a reason.
- If the person returns before the removal, the countdown stops. If they return later, staff ask for the details again.
- The 5 years follows the time accounting records must be kept, and the 10 years follows the time allowed for lawsuits about written contracts and court judgments (Civil Code, Article 1144). Signed checklists and notices are kept as long as the contract, because they prove what happened under it. The Data Privacy Act allows keeping data for legal claims (Section 11). The 1-year periods are the project's own choice. An adviser should confirm all of them; see [legal-checklist.md](legal-checklist.md).

## Backups

- DAMS backs up the database and uploaded files **every night**.
- Backups are encrypted. The password is kept somewhere other than the DAMS computer.
- A copy is kept in another place, such as a USB drive or a private cloud folder.
- Daily backups are kept for **30 days**, and one per month for **12 months**.
- Monthly backups leave out ID photos, so an erased photo is gone from every backup after 30 days. Other removed details are gone after 12 months.
- If a backup fails, all admins get an urgent notice.

**Restoring** replaces all current data, so it is done only on the server and never from a button in DAMS. Afterwards, everyone is logged out, all admins are notified, and the log shows "Restored from backup". Anything recorded after that backup is entered again and marked "Recorded late". The automatic removal runs again, so removed data does not come back.

Bills and receipts given out after that backup are missing from DAMS, but people still hold them. Their numbers must not be used twice, so DAMS skips 1,000 bill numbers and 1,000 receipt numbers for each day since the backup. The log records the skipped range.

Practice restoring once before real use.

---

# Main flows

### A new staff member

1. An admin enters Carla's name and email address, the Cashier role and Building A.
2. Carla opens the invitation within 3 days and creates her password.
3. She sees only what a Cashier can see, and only for Building A.

### An expense request

1. Management requests ₱4,500 for a water pump.
2. The admins who cover Financial are notified.
3. One of them opens the request in DAMS, types their password and approves it.
4. Management sees the result, and the log records both people.
5. After buying the pump, Management enters the actual cost and the receipt.

### An admin loses their email address

1. Ana, an admin, can no longer open her email. Ben requests a new address for her.
2. Ana is notified at the old address and inside DAMS. All other admins are notified too.
3. The change waits 7 days. If Ana did not ask for it, she cancels it.
4. If nobody cancels, a link goes to the new address. The change is complete when it is opened.

### A cashier leaves suddenly

1. An admin deactivates Carla, and she is logged out at once.
2. DAMS shows that she still has ₱8,000 in uncounted cash and two open tasks.
3. An admin counts the drawer, records the result and reassigns the tasks.

# Worked examples

**A withdrawn request.** Management asks for ₱4,500, but the price is ₱4,800. They withdraw the request and send a copy with the new amount. An admin approves exactly what they read.

**A date that passed.** A rate increase was requested for March 1. On March 10 nobody has decided, so it shows "Date passed" and cannot be approved. The admin sends a copy for April 15.

**An area that nobody can take alone.** Ben does not cover Financial and requests a ₱50,000 owner withdrawal. He cannot approve it, and he cannot give himself Financial. Another admin must act.

**Money for the requester.** Ben covers Financial and requests a ₱10,000 owner withdrawal. He cannot approve it himself. Ana does not cover Financial, so Ben gives her temporary cover and she decides.

**A vacation.** Ana covers Financial and names Ben as her cover from January 5 to 12. Ben approves Management's expenses, marked "covering for Ana". His own ₱2,000 expense waits until Ana is back or another admin covering Financial decides.

**A log entry that fails.** Carla records a ₱3,000 payment, but the log cannot be saved. The payment is not saved either, and she tries again.

# Why these rules were chosen

| Decision | Reason |
|---|---|
| Email address and password only | One way in is easier to protect and test |
| Any email address | A tenant should not need a new Gmail account to see their bills |
| Passwords need 12 characters and mixed characters | The project owner's choice |
| A wait instead of a permanent lock | Otherwise anyone could lock an admin out by typing wrong passwords |
| Nobody can set another person's password | If someone else knew it, the log could not prove who acted |
| An admin's email address is protected | A partner could use it to take over the account and avoid the removal rules |
| Admins cannot give themselves an area | Otherwise one admin alone could approve anything |
| Sensitive money needs a second admin | Otherwise an admin could send the rent to their own account and approve it alone. A notice would come too late |
| Waiting requests cannot be edited | The amount could change just before the click on Approve |
| Requests wait forever | The project owner's choice. Silence never counts as a yes |
| The price list needs approval | An unapproved charge could be added to the list and then billed |
| Every page opened is recorded | The project owner's choice. A separate tab keeps the important entries easy to find |
| Security rules are not settings | One careless change could weaken every account |
| Deactivating staff is never blocked | Access may have to stop at once |
| Personal data is removed after a set time | The law does not allow keeping it longer than needed, and data that is gone cannot leak |

# Connections with other modules

| Module | Connection |
|---|---|
| Properties & Rooms | Buildings assigned to staff; Property approvals; reservation settings |
| Tenants, Room Assignments | Tenant records, Tenancy approvals, contract and move-out settings |
| Tenant Portal | Tenant accounts, announcements, bills and notices |
| Billing, Utilities, Payments, Expenses | Financial approvals, payment accounts and money settings |
| Maintenance | Emergency alerts, visit notices, late tasks and the two work choices in each role |
| Dashboard, Reports | Which cards and reports a person can open; self-approved and same-person items to review |

# Still needs advice

The research on data privacy, and the questions for an adviser, are in [legal-checklist.md](legal-checklist.md). The planned privacy page and terms are drafts: [draft-privacy-page.md](draft-privacy-page.md) and [draft-terms-page.md](draft-terms-page.md).

Other questions for advisers are in [legal-basis.md](legal-basis.md).
