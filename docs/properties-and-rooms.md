# Properties & Rooms Module

The complete design of the Properties & Rooms module of DAMS (Dormitory and Apartment Management System), as of December 25, 2026.

**Status:** design agreed for now and open to revision. Nothing in this module has been built yet, and no design questions are open.

## Background

Read this section first if you are new to the project, whether you are a teammate or an AI assistant.

DAMS is a web system for owners of dormitories and apartments in the Philippines. It is a student capstone project. Each owner has their own installation. The technology and coding rules are in [tech-stack.md](tech-stack.md).

### Users

| User | What they can do |
|---|---|
| **Admin** | The owner or a business partner. Every admin can open every module and request any change. |
| **Staff** | Access comes from the roles an admin gives them, and only for their assigned buildings. The starter roles are Front Desk, Cashier, Management, Maintenance and Cleaning. |
| **Tenant** | Monthly tenants may have a portal account to see their own bills, payments and requests. |

### Approval areas

Being an admin does not include the right to approve everything. Major changes are approved by an admin who covers the matching area:

| Area | Approves |
|---|---|
| **Financial** | Payment corrections, special refunds, expenses, refund rules |
| **Property** | Rates, adding or archiving rooms and buildings, beds and capacity, Not available for rent |
| **Tenancy** | Ending a contract early, evictions |

An admin may cover several areas or none. Every area always has at least one active admin, so an owner who is the only admin covers all three.

### Rules for the whole system

1. **Nothing is deleted.** Records are edited, archived or deactivated. The only exception is a tenant's ID photo, which is erased after a set period.
2. **Issued bills, payments and receipts never change.** Mistakes are fixed with a separate, linked entry that states the reason.
3. **Every action is recorded** in the activity log with the person, date and time.
4. **Security, integrity and consistency come first** when a rule has to be chosen.

### Terms

| Term | Meaning |
|---|---|
| **Bed spacer** | A person who rents one bed in a shared room |
| **Daily guest** | A bed spacer who pays per night |
| **Main tenant** | The person responsible for the bills of a whole room |
| **Stay** | One tenant in one room or bed, with a start date, an end date and a saved rate |
| **Rental month** | Exactly 30 days, counted from the tenant's move-in date |
| **Archive** | Hide a record from normal lists while keeping its history |

### Using this document

- The project owner agreed to the rules in this document. Do not change a rule without asking them.
- If something is not covered here, ask instead of guessing.
- If this document and the code disagree, ask which one is right.

## Purpose

This module records what the owner rents out: the properties, buildings, floors, rooms and beds, their prices, and whether each one can be rented. It also covers reservations. Tenancy, Billing, Utilities and Maintenance all depend on it.

## Scope

**Included**

- Properties, buildings, floors, rooms and beds
- Room types and rental modes
- Capacity and the male-only, female-only or mixed setting
- Monthly and nightly rates, and rate changes
- Occupancy and availability
- Reservations, cancellations, no-shows and date changes
- Correcting, archiving and restoring records

**Handled by other modules**

| Topic | Module |
|---|---|
| Tenant records and IDs | Tenants |
| Move-in, contracts, transfers, move-out and the room checklist | Room Assignments |
| Bills, deposits and damage charges | Billing |
| Receiving payments and handing out refunds | Payments |
| Electric and water meters | Utilities |
| Repairs and cleaning | Maintenance |

**Not included**

- Online booking by guests. Staff or admins make every reservation.
- Daily rental of a whole room
- Weekly rates
- An extra charge per person in a whole room
- Amenities, room size, photos and notes on the room record

Weekly rates and extra-person charges are possible future enhancements.

## Structure

```
Property → Building → Floor → Room → Bed (only in rooms rented by bed)
```

- DAMS supports one or many properties, each with one or more buildings.
- The property level is hidden on screens while there is only one property.
- Every new building gets a "Ground floor" automatically. The floor level is hidden while a building has only one floor.
- The business name belongs to the owner. Each property has its own name and address, which appear on its bills and receipts.
- A room number must be unique among the active rooms of a building. Two buildings may use the same number, and an archived room's number may be reused.

## Room information

| Information | Example |
|---|---|
| Room number or name | 201 |
| Property, building and floor | Sunrise Dormitory, Building A, 2nd floor |
| Room type | Bed space |
| Rental mode | Rent by bed |
| Capacity and beds | 6 (Bed A to F) |
| Who may stay | Female-only |
| Stay setting (bed rooms only) | Monthly only, Daily only, or Both |
| Rates | ₱2,500 per month, ₱250 per night |
| Availability | Available |

### Room types

Admins manage the list of room types. Each type has one rental mode and a default capacity, which can be changed for each room.

| Starter type | Rental mode |
|---|---|
| Single, Shared, Studio, Family unit | Rent by room |
| Bed space | Rent by bed |

Types can be added, renamed or deactivated, but never deleted.

### Rental modes

| | Rent by room | Rent by bed |
|---|---|---|
| What is rented | The whole room | One bed in a shared room |
| Length of stay | Monthly only | Monthly or daily, depending on the room's setting |
| Who may stay | Male-only, female-only or mixed | Male-only or female-only, never mixed |
| Who pays | The main tenant | Each bed's own tenant |
| Rate | One flat rate, however many people live there | A monthly or nightly rate per bed |

A single bed may have its own special rate, such as a higher price for a lower bunk.

## Room status

DAMS keeps two separate statuses, because a room can be partly occupied and under maintenance at the same time.

**Occupancy** is always worked out by DAMS: Vacant, Partially occupied or Full.

**Availability** is set only by admins, for a whole room or for one bed in a bed room:

| | Under maintenance | Not available for rent |
|---|---|---|
| Used for | Temporary repairs | Owner's use, renovation, storage, staff housing, other |
| Reason | Required | Required |
| Property approval | No | Yes, also when making it available again |
| End date | Required, can be extended | None |
| Current tenants | Stay; only new rentals are blocked | The room or bed must be empty |
| Affected reservations | Handled first, only those inside the period | Handled first |

When a maintenance end date passes, DAMS reminds the admins. It never makes the room or bed available by itself.

## Functions

"Property approval" means approval by an admin who covers the Property area. An admin who covers that area may approve their own request, and the log marks it "self-approved". Every change is recorded in the activity log.

| Function | Who | Approval | Conditions |
|---|---|---|---|
| View properties, rooms and vacancies | Admins; all starter roles, in their assigned buildings | None | None |
| Add a property, building, floor or room | Admin | Property | Room number not already used in that building |
| Edit a property or building name or address | Admin | None | Documents already issued stay as printed |
| Manage the room type list | Admin | None | Types are deactivated, never deleted |
| Change a room's Monthly only, Daily only or Both setting | Admin | None | Current stays and reservations are not affected |
| Correct a room number or floor | Admin | None | Bills, receipts and contracts already issued stay as printed |
| Move a room to another building | Admin | None | Only if the room was never used |
| Change room type or rental mode | Admin | Property | Room empty, no future reservations |
| Change the male, female or mixed setting | Admin | Property | Room empty, no future reservations |
| Add beds or raise capacity | Admin | Property | None |
| Archive a bed | Admin | Property | Bed empty, no future reservations |
| Lower a whole room's capacity | Admin | Property | Not below the number of people living there |
| Change a room or bed rate | Admin | Property | See [Changing a rate](#changing-a-rate) |
| Mark Under maintenance | Admin | None | Reason and end date |
| Mark Not available for rent | Admin | Property | Empty, with a reason |
| Archive or restore a record | Admin | Property | See [Archiving and restoring](#archiving-and-restoring) |
| Make or change a reservation | Admins; Front Desk and Management, in their assigned buildings | None | See [Reservations](#reservations) |
| Change the refund rules | Admin | Financial | Existing reservations keep their old rules |

**Waiting requests.** A request changes nothing until it is approved. DAMS checks its conditions again at the moment of approval and blocks it if they are no longer met. For example, a room cannot be archived if someone reserved it while the request was waiting.

## Main flows

### Adding a room

1. An admin chooses the building, floor and room type. DAMS fills in the rental mode and default capacity.
2. The admin enters the room number, capacity, who may stay and the rates. For a bed room, the admin also chooses Monthly only, Daily only or Both.
3. DAMS creates the beds for a bed room, such as Bed A to F.
4. A Property-area admin approves the request, and the room can be rented.

### Changing a rate

1. An admin enters the new rate and chooses who it applies to: **new tenants only**, or **everyone from a future date**. Past dates are not allowed.
2. DAMS shows every affected bed with its old and new rate. Beds with a special rate keep it when the room's default rate changes.
3. DAMS warns if an increase for the same tenant is above the cap entered in Settings, or is the second within a year. The admin must then give a reason.
4. A Property-area admin approves the change, and affected tenants are notified.

When "everyone from a future date" is chosen:

| Tenant | When the new rate starts |
|---|---|
| With a fixed contract | After the contract ends |
| Month-to-month | At their next 30-day rental month on or after the chosen date, with at least 30 days' notice |
| With a reservation | The booked price does not change |

### A broken bed

1. Any staff member reports it in Maintenance and answers whether the bed is still safe to use.
2. If it is not safe, all admins are notified at once. Staff see a warning if they try to reserve or check someone into that bed.
3. An admin marks the bed Under maintenance with an end date.
4. Before saving, the admin handles every reservation inside that period: another suitable bed, or a full refund.
5. When the repair is done, DAMS asks the admins to make the bed available again.

### Renting a room again after owner's use

This applies to rooms covered by the Rent Control Act, explained in [legal-basis.md](legal-basis.md).

1. The owner ends a tenant's stay to use the room personally. The room is marked Not available for rent with the reason "Owner's use".
2. The law does not allow the owner to rent that room to others for at least one year.
3. If an admin tries to make the room available within that year, DAMS shows a warning first. It is a warning, not a block.

### Archiving and restoring

Nothing in this module is ever deleted.

- Archiving a property or building is one request that covers everything inside it.
- It is blocked while anyone lives there or has a reservation. DAMS lists who they are.
- DAMS warns if a staff member would be left with no building.
- Archived records are hidden from normal lists but stay in history and reports, marked "(archived)".
- Restoring brings back only what was archived in the same request.

## Reservations

### Making a reservation

1. Front Desk, Management or an admin chooses an exact bed or room and the dates. The guest does not need an account.
2. DAMS checks that it is free, that the guest matches the male or female setting, and that the room allows that kind of stay.
3. The guest pays in full: **all nights** for a daily stay, or the **first month's rent** for a monthly stay. The deposit is paid on move-in day.
4. The guest has 24 hours to pay, or until check-in time if that is sooner.
5. The first cash payment or proof of payment recorded in DAMS gets the bed. The 24 hours is a payment deadline, not a guarantee, and staff must say so.
6. A bed with uploaded proof stays held until the payment is confirmed or rejected. The reservation counts only once the payment is confirmed.
7. Someone who pays too late chooses another bed or a full refund.

Each reservation keeps a copy of the refund rules from the day it was made, and they are printed on the reservation slip.

### Cancellations and no-shows

These are the default rules. The owner can change them in Settings.

| | Daily | Monthly |
|---|---|---|
| Cancelled early | At least 1 day before: full refund | At least 7 days before: full refund |
| Cancelled late | First night kept, the rest returned | 50% of the first month's rent returned |
| Guest does not arrive | Cancelled automatically at check-out time the next day; late rule applies | Not cancelled automatically; staff are reminded after 3 days to follow up |

- **Refunds that follow the rules** need no approval. Anything extra needs a reason and Financial approval.
- **Changing dates** is free before the cancellation deadline, and any price difference is paid or returned. After the deadline, it counts as a late cancellation and a new reservation, with the refundable amount used as credit.
- **When the owner is at fault**, the guest chooses another suitable bed or a full refund. No approval is needed if DAMS has proof, such as the bed being marked Under maintenance. Otherwise it needs Financial approval.

### Daily stays

- Stays are counted in nights: March 10 to March 13 is 3 nights.
- A daily guest has a tenant record but no portal account.
- A daily guest can change to a monthly stay in a room that allows it, keeping the same tenant record. Unused paid nights become credit toward the first month.

## Worked examples

**Moving a late reservation.** Ana pays ₱750 for 3 nights from March 10. On March 10, before checking in, she asks to move to March 20. The deadline has passed, so ₱250 for the first night is kept and ₱500 becomes credit. The new 3-night reservation costs ₱750, so she pays ₱250.

**Cancelling a monthly reservation.** Ben pays ₱3,000, the first month's rent, for a room from June 1. If he cancels on May 20, he gets ₱3,000 back. If he cancels on May 29, he gets ₱1,500 back.

**A bed under maintenance.** Bed C breaks on March 8 and is expected back on March 12. Ana's reservation for March 10 to 12 must be handled. Bea's reservation for March 25 stays. If the end date is later moved to March 28, Bea's reservation must be handled too.

**A special bed rate.** Every bed in Room 201 costs ₱2,500, except Bed A at ₱2,800. The room's default rate rises to ₱2,700. Beds B to F become ₱2,700 and Bed A stays at ₱2,800.

**Lowering capacity.** Room 305 has a capacity of 4 and 3 people living there. It can be lowered to 3, but not to 2.

**A wrong room number.** Room 201 was entered as "21". An admin corrects it. New receipts say 201, and receipts already issued still say 21.

## Why these rules were chosen

| Decision | Reason |
|---|---|
| Bed spacers are supported | Many dormitories rent by bed, and each person needs their own bill |
| A room is rented by room or by bed, never both | It avoids conflicts between whole-room and bed rentals in the same room |
| Bed rooms are never mixed | Strangers share the room |
| Occupancy and availability are separate | An occupied room can also need repairs |
| Only admins change availability | The project owner chose this over letting staff do it. Staff report problems through Maintenance |
| No automatic return from maintenance | The bed might still be broken |
| Whole-room rent is a flat rate | Bills stay simple, and extra water or electricity use is handled in Utilities |
| Requests are checked again at approval | A guest who reserved in the meantime must not lose their bed |
| Refund rules are saved with each reservation | Later changes cannot affect a guest who already paid |

## Connections with other modules

| Module | Connection |
|---|---|
| Users & Roles | Staff see only their assigned buildings |
| Approvals | Handles Property and Financial approval requests |
| Tenants | Provides the person's record, sex and warnings |
| Room Assignments | Places tenants in rooms and beds, which determines occupancy; uses the item checklist for each room or bed |
| Billing | Uses the rate saved for each stay |
| Utilities | Connects meters and charging methods to buildings and rooms |
| Maintenance | Reports unsafe rooms and beds |
| Settings | Stores refund rules, check-in and check-out times, the 24-hour payment limit, the no-show waiting time and the rent increase cap |
| Notifications | Sends rate changes, maintenance reminders and no-show reminders |
| Reports | Shows totals for each property and for the whole business |

The legal basis for the rent, deposit and refund rules is in [legal-basis.md](legal-basis.md).
