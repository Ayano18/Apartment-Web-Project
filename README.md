# DAMS: Dormitory and Apartment Management System

A web-based system for dormitory and apartment owners, administrators, and staff to manage tenants, rooms, billing, payments, utilities, expenses, and reports in one place. Tenants get their own accounts to view their room, bills, payment history, and notifications.

> **This is a student project and it is not finished.** Do not use it with real tenants yet. Use only invented names, IDs and payments.

The design of every module is in the [docs](docs/) folder. Start with [docs/foundation.md](docs/foundation.md). The database design and its tutorials are in [docs/database.md](docs/database.md).

## Tech stack

| Layer | Technology |
|---|---|
| Frontend | HTML5, CSS3, JavaScript (ES6+), Bootstrap 5, Chart.js |
| Backend | Node.js, Express 5 (JSON API) |
| Database | MySQL 9.7 LTS (plain SQL via `mysql2`, numbered migrations) |
| Tools | Visual Studio Code, Git, GitHub |

Locale: Philippines, ₱ peso, Asia/Manila time.

**Full stack details and coding rules: [docs/tech-stack.md](docs/tech-stack.md).** Read it before working on any module.

## Project structure

```
backend/
  server.js            Starts DAMS: checks the settings and the database, then the website and the daily jobs
  app.js               Security headers, sessions, the API and its errors
  routes/              Addresses of the API: who may call them and what they accept
  services/            The rules of every module
  middleware/, utils/  Login and permission checks, validation, dates, money
  commands/            Restore a backup, recover an admin account
  tests/               Tests of the rules, with the examples from docs/
frontend/
  pages/               The HTML page of each part: staff, tenant portal, account, print
  public/js/           dams.js (shared parts), forms.js (every form), pages/ (staff screens), portal.js, print.js
  public/css/dams.css  The look, described in DESIGN.md
database/
  migrations/          Numbered database changes
  demo.js              Builds and opens the sample business
  tests/               Checks for the database changes
docs/                  Design of every module, rules and legal notes
```

## Getting started

In PowerShell, type `npm.cmd` instead of `npm`.

1. Install [Node.js](https://nodejs.org) (22.2 or later) and MySQL 9.7 LTS.
2. Install the packages:
   ```
   npm install
   ```
3. Copy `.env.example` to `.env`. Fill in your MySQL password and a `SESSION_SECRET`. The other lines may stay empty at first.
4. Create the database and its tables. Run this again whenever you get new code:
   ```
   npm run migrate
   ```
5. Start DAMS:
   ```
   npm run dev
   ```
6. The first time, the terminal shows a **setup code**. Open http://localhost:3000/setup and enter it to make the first admin. Then follow **Finish setup** in Settings.

While `EMAIL_USER` is empty, every email is printed in the terminal, including login codes and invitation links.

### Try it with sample data

```
npm run demo
```

This builds an invented business with five months of bills, payments and repairs, and opens it at http://localhost:3100. It has its own database, `dams_demo`, and never touches `dams`. The terminal shows the accounts and their password. Every start builds it again, so changes in it are not kept.

### Other commands

| Command | What it does |
|---|---|
| `npm test` | Tests the rules. It needs the [practice MySQL server](docs/database.md#tutorial-5-practice-with-example-data) on port 3399 |
| `npm run restore -- 2026-12-29` | Replaces all data with the backup of that day. Stop DAMS first |
| `npm run recover-admin -- old@address new@address` | For when every admin lost both the password and the email address |

## User roles

- **Admin**: the owner or a business partner. Can open every module. Approves major actions only in the areas they cover: Financial, Property or Tenancy.
- **Staff**: only what their roles allow, and only in their assigned buildings.
- **Tenant**: monthly tenants, by invitation. They see only their own room, bills, payments and requests.
