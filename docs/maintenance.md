# Maintenance Module

The complete design of the Maintenance module of DAMS (Dormitory and Apartment Management System), as of December 29, 2026. It is the only module in the Operations group.

**Status:** design final for now, approved by the project owner on December 29, 2026. It may be revised later. Nothing in this module has been built yet. This document includes every fix from the [design review](design-review.md).

## Background

Read this section first if you are new to the project, whether you are a person or an AI assistant.

DAMS is a web system for owners of dormitories and apartments in the Philippines. It is a student capstone project. Each owner has their own installation. The technology and coding rules are in [tech-stack.md](tech-stack.md). Rooms and beds are in [properties-and-rooms.md](properties-and-rooms.md), and tenants and stays are in [tenancy.md](tenancy.md).

### Users

| User | What they can do |
|---|---|
| **Admin** | The owner or a business partner. Every admin can open every module and request any change. |
| **Staff** | Access comes from the roles an admin gives them, and only for their assigned buildings. A person can hold several roles. The starter roles are Front Desk, Cashier, Management, Maintenance and Cleaning. |
| **Tenant** | Monthly tenants may have a portal account. |

Management is a staff supervisor, such as a caretaker. It is not an admin.

### Approval areas

Major changes are approved by an admin who covers the matching area: **Financial**, **Property** or **Tenancy**. An admin who covers an area may approve their own request, and the log marks it "self-approved". Some money requests always need a second admin; see [foundation.md](foundation.md#sensitive-money-needs-a-second-admin).

Maintenance work itself needs no approval. Only the money connected to it does, and that belongs to the Financial area.

### Rules for the whole system

1. **Nothing is deleted.** A task that is not needed is cancelled and stays in the history.
2. **Issued bills, payments and receipts never change.** Mistakes are fixed with a separate, linked entry that states the reason.
3. **Every action is recorded** in the activity log with the person, date and time.
4. **Staff can never act on their own tenant record or requests.** A staff member who is also a tenant cannot handle, check or close a request they sent as a tenant.
5. **Security, integrity and consistency come first** when a rule has to be chosen.

### Terms

| Term | Meaning |
|---|---|
| **Task** | One repair or cleaning job, from the report until it is finished or cancelled |
| **Reporter** | The person who reported the problem. If staff file it for someone else, the staff member is the reporter and records who told them |
| **Worker** | The one person responsible for a task |
| **Repeating task** | A schedule that makes DAMS create the same task regularly |
| **Under maintenance** | A status that stops new rentals of a room or bed. Only admins set it |
| **Daily guest** | A person who rents a bed per night. They have no portal account |

### Using this document

- The project owner agreed to the rules in this document. Do not change a rule without asking them.
- If something is not covered here, ask instead of guessing.
- If this document and the code disagree, ask which one is right.

## Purpose

This module records every repair and cleaning job: who reported it, who is responsible, how far along it is, what it cost and whether the problem was really fixed.

## Scope

**Included**

- Repair and cleaning tasks in one list
- Reports from tenants and staff, about rooms, beds and shared areas such as hallways
- Assigning, tracking and checking work
- Urgency, target dates and late tasks
- Visits to occupied rooms
- Work done by outside repairmen
- Automatic cleaning tasks and repeating tasks
- Marking possible tenant damage and unsafe rooms or beds

**Handled by other modules**

| Topic | Module |
|---|---|
| Approving and recording repair costs | Expenses |
| Charging a tenant for damage, and rent credit | Billing |
| Marking a room or bed Under maintenance | Properties & Rooms |
| Moving a tenant to another room, also temporarily | Room Assignments |
| Reading electric and water meters | Utilities |
| Sending alerts and reminders | Notifications |

**Not included**

- Accounts for outside repairmen
- An inventory of tools, parts or supplies
- Staff attendance or payroll

## Task information

| Information | Example |
|---|---|
| Type | Repair or Cleaning |
| Place | Building A, Room 201, Bed C |
| Problem and photo | "Faucet is leaking" |
| Reporter | Ana, through the portal |
| Urgency | Normal |
| Can the bed or room still be used safely? | Yes |
| Preferred visit times, and entry while the tenant is out | Weekdays after 3 PM; no |
| Worker | Leo |
| Stage | On hold: "part arrives Friday" |
| Target date | March 5 |
| Outside repairman, if any | Name, shop and contact number |
| Linked records | Expenses, tenant charge, earlier report |

## Stages

```
Reported → Assigned → In progress → Done
                         ↕
                      On hold
```

| Stage | Meaning |
|---|---|
| **Reported** | Nobody is responsible yet |
| **Assigned** | One worker is responsible |
| **In progress** | The worker has started |
| **On hold** | Waiting. Needs a reason and an expected date to continue |
| **Done** | The work is finished. For a repair, the reporter can still answer "Not fixed" |
| **Cancelled** | Not needed or a duplicate. Needs a reason |

**Late** is a label, not a stage. It appears next to the stage.

A tenant sees the stage and the reason for their own request in the portal.

## Urgency and target dates

| | Normal | Emergency |
|---|---|---|
| Used for | Everyday problems | Danger to people or serious damage, such as fire risk, flooding or a door that will not lock |
| Target | 3 days | 1 day |
| Alerts | Normal notification | All admins, and the building's Management and Maintenance staff, at once |
| If nobody takes it | Appears in the daily list once Late | Admins are alerted again after 1 hour |

- The reporter chooses the urgency. Management or an admin can change it, with a reason.
- For an Emergency, the portal also tells the tenant to **call**, because a notification may not be seen at night.
- Management or an admin can change the target date of one task, with a reason.
- The target date starts again from that day when a task is sent back or its urgency changes.
- A worker can put a task On hold **once, for up to 7 days**. A second hold, a longer one or a later date needs Management or an admin to allow it. Until then, the task stays In progress. Waiting for an expense approval does not count.
- A task is Late after its target date. A task On hold is Late only after its expected date.
- Management and admins receive one daily list of late tasks.

## Functions

Staff can act only in their assigned buildings. Every action is recorded in the activity log.

| Function | Who | Conditions |
|---|---|---|
| Report a problem | Any staff member, any admin, tenants through the portal | Staff may report whatever their role is. Tenants may also report problems in shared areas |
| Assign or reassign a task | Management, admins | One worker per task, whose role allows that type of work |
| Take an unassigned task | Workers | Must match their role and buildings |
| Update a task's stage | The worker, Management, admins | On hold needs a reason and an expected date. See the [hold limit](#urgency-and-target-dates) |
| Schedule a visit | The worker | See [Entering an occupied room](#entering-an-occupied-room) |
| Record an outside repairman | The worker | The worker stays responsible |
| Request an expense | The repair worker, Management, admins | Financial approval, under the Expenses rules |
| Mark "Possible tenant damage" | The worker | Photo required |
| Mark a task Done | The worker | A repair needs a photo and a short note. Cleaning needs neither |
| Answer Fixed or Not fixed | The reporter | Repairs only, within 3 days. Not fixed needs a reason |
| Send a finished task back | Management, admins | None |
| Change urgency or target date | Management, admins | Reason |
| Cancel a task | Management, admins | Reason |
| Cancel own request | The tenant | Only before work starts |
| Set up, change or pause a repeating task | Management, admins | None |
| Mark a room or bed Under maintenance | Admins only | Reason and end date |
| Confirm that a room or bed reported as unsafe is safe | Admins only | Reason |

If one person reports, does and checks the same work, it is allowed but marked **"same person"** for admins to review.

## Role access

| Role | Sees | Can do |
|---|---|---|
| **Admin** | Everything | Everything |
| **Management** | All tasks in their buildings | Assign, change urgency or dates, cancel, send back, set up repeating tasks |
| **Maintenance** | Unassigned repairs and their own tasks | Take and update repairs, request expenses |
| **Cleaning** | Unassigned cleaning and their own tasks | Take and update cleaning tasks |
| **Front Desk** | All tasks in their buildings, without costs | Report problems and answer tenants' questions |
| **Cashier** | Only their own reports | Report problems |
| **Tenant** | Only their own requests | Report, answer Fixed or Not fixed, cancel before work starts |

**Permissions behind the roles**

- **"Does repair work"** and **"Does cleaning work"** are two checkboxes on every role. They decide which tasks a person can take or be given. The Maintenance starter role has the first, and Cleaning has the second. A custom role such as Caretaker can have both.
- **Maintenance: Edit** allows managing tasks, including assigning them to others. It also shows repair costs, so a custom role without it sees tasks without costs. Workers do not need it: they see the costs of their own tasks.
- A worker sees only the tenant's name and room, never the tenant record.
- Cleaning staff cannot request expenses. Management requests cleaning supplies.

## Main flows

### A normal repair

1. Ana reports a leaking faucet in the portal, with a photo, her preferred times and whether staff may enter while she is out.
2. Management assigns the task to Leo, or Leo takes it himself.
3. Leo sets the visit, and Ana is notified.
4. Leo does the work, adds a photo and a note, and marks it Done.
5. Ana has 3 days to answer:
   - **Fixed**, or no answer: the task stays Done. A later problem is a new report linked to this one.
   - **Not fixed**, with a reason: the same task goes back to Leo.
6. If the same task comes back twice, Management and the admins are alerted.

For daily guests and tenants without an account, staff file the report and record who told them.

### A repair that costs money

1. Leo enters the item and amount inside the task. The task goes On hold: "Waiting for approval".
2. A Financial-area admin approves the expense, and Leo is notified to continue. The approved amount is the most he may spend.
3. If it is rejected, Leo and Management see the reason. Management decides whether to try another way or cancel the task.

After buying, Leo enters the actual cost and the receipt. If it costs more than approved, the extra needs a new approval; see [money.md](money.md#the-actual-cost). The cost is entered once and also counts in Expenses. Each task shows its total cost. In an Emergency, the expense may be paid first and recorded within 24 hours. It is still approved or rejected afterwards.

### An outside repairman

A staff member or admin stays responsible for the task and updates it. DAMS records the repairman's name, shop and contact number. Outsiders never get an account.

### Entering an occupied room

| Situation | Rule |
|---|---|
| The tenant asked for a repair | The worker schedules a visit using the tenant's preferred times. Staff enter while the tenant is out only if the tenant allowed it |
| The owner needs the visit, such as an inspection | At least 24 hours' notice |
| Emergency | Staff may enter at once. DAMS records who entered, when and why, and tells the tenants |

In a shared room, every tenant with a portal account is notified. The rental contract must state these rules.

### A bed or room that is not safe to use

1. The reporter answers "No" to "Can the bed or room still be used safely?"
2. All admins are notified at once. An admin can mark it Under maintenance from the task.
3. From the report on, DAMS **blocks** new reservations, move-ins, check-ins, transfers and temporary moves into it. The block ends only when an admin marks it Under maintenance, or confirms that it is safe, with a reason. Finishing or cancelling the task does not end it.
4. If someone lives there, staff are reminded to offer a temporary room, using a [temporary move](tenancy.md#temporary-move).
5. When the task is Done, the admins are asked to make the bed or room available again. DAMS never does this by itself.

**Rent credit.** If no temporary room is available, or the tenant declines it, Billing credits the full days the room could not be used. The days count from the report, not from when an admin marked the room. The room must still be marked Under maintenance, and a Financial-area admin approves the credit.

### Damage caused by a tenant

1. The worker marks "Possible tenant damage" with a photo. The repair continues.
2. Management reviews it and adds the charge under the Billing rules: real cost only, never normal wear. An item that is not on the price list needs admin approval.
3. The task, the expense and the charge are linked, so the tenant can see why they were billed.

Workers can never charge a tenant. In a shared room, if nobody is identified as responsible, nobody is charged and the owner pays.

### An urgent repair paid by the tenant

1. The tenant adds the receipt and photos to their report.
2. A Financial-area admin reviews it.
3. If approved, it is recorded once as an expense marked "To be repaid". The tenant chooses cash or credit on the next bill.
4. A rejection needs a reason.

### Cleaning

- DAMS creates a cleaning task after every move-out, daily check-out and transfer, and when a tenant returns from a temporary move. It covers the bed, or the whole room if the room is now empty.
- If a new person arrives before the cleaning is done, DAMS shows a warning but does not block the check-in. Staff confirm the bed is clean or offer another one.

### Repeating tasks

1. Management or an admin sets the place, the type, how often it repeats and the usual worker.
2. DAMS creates each task when it is due.
3. If the last one is unfinished, it is marked Late and no second copy is created.

### When people leave

- **The tenant moves out:** the task stays open, because it belongs to the room. Management checks the finished work instead of the tenant.
- **The worker's account is deactivated:** DAMS warns the admin, who reassigns the open tasks or leaves them unassigned.

## Default values

All of these can be changed in Settings.

| Setting | Default |
|---|---|
| Target for a Normal task | 3 days |
| Target for an Emergency | 1 day |
| Second alert for an Emergency nobody has taken | 1 hour |
| Longest hold a worker can set | 7 days |
| Time to answer Fixed or Not fixed | 3 days |
| Notice for a visit the owner needs | 24 hours |

## Worked examples

**A late task.** Ana's faucet is reported on March 2 as Normal, so its target date is March 5. On March 4, Leo puts it On hold until March 6 because a part is arriving. It becomes Late on March 7 if he has not continued.

**A broken bed at night.** At 9 PM, Marco from the Front Desk reports that the frame of Bed C collapsed and that it is not safe. All admins are notified. Before an admin responds, a guest asks for a bed. DAMS blocks Bed C, so Marco offers Bed F.

**Rent credit.** Ana pays ₱3,000 a month. She reports a flooded room on the evening of March 2. An admin marks it Under maintenance on March 4, and it is usable again on the morning of March 7. No temporary room is available. The full unusable days are March 3 to 6, so the credit is ₱3,000 × 4 ÷ 30 = ₱400. Counting from the admin's action would have given her less.

**A same-day arrival.** A daily guest leaves Bed C at 11 AM, and DAMS creates a cleaning task. The next guest arrives at 2 PM, and the task is not Done. DAMS warns the Front Desk, who checks that the bed is clean before the check-in.

**A tenant who repairs a pipe.** A pipe bursts at 2 AM and nobody answers. Ana pays a plumber ₱800 and sends the receipt and photos. A Financial-area admin approves it, and she chooses ₱800 credit on her next bill.

## Why these rules were chosen

| Decision | Reason |
|---|---|
| Repair and cleaning share one list | They follow the same steps, and two modules would repeat the same screens |
| Any staff member can report | The person who sees a problem first may be a cleaner or a cashier |
| One worker per task | It is always clear who to ask |
| Only two urgency levels | More levels are harder to choose between |
| Workers can take tasks themselves | Work continues when Management is off duty |
| Long or repeated holds need permission | A worker could otherwise keep moving the date so the task is never Late |
| The reporter checks the repair | They know whether the problem is really gone |
| Workers cannot charge tenants | The person who finds the damage should not also decide the bill |
| Unfinished cleaning warns but does not block | The bed may be clean even if nobody updated the task |
| An unsafe bed is blocked, not only warned about | A guest could be hurt. A false report costs less than an injury |
| Rent credit counts from the report | A tenant should not lose money because an admin was late |
| Two checkboxes for repair and cleaning work | A role can do the work without being able to assign it to others |

## Connections with other modules

| Module | Connection |
|---|---|
| Users & Roles | Provides roles, assigned buildings and the two work checkboxes |
| Properties & Rooms | Provides the places. Admins mark unsafe rooms and beds there |
| Room Assignments | Move-outs, check-outs and transfers create cleaning tasks |
| Tenant Portal | Tenants send, follow, check and cancel their requests |
| Billing | Charges for tenant damage and gives rent credit |
| Expenses | Approves and records repair costs and repayments |
| Notifications | Sends emergency and unsafe-bed alerts, visit notices and the daily late list |
| Settings | Stores the [default values](#default-values) |
| Reports | Shows repair costs and late tasks |

The legal basis for the repair, damage and room-entry rules is in [legal-basis.md](legal-basis.md).
