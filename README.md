# DAMS: Dormitory and Apartment Management System

A web-based system for dormitory and apartment owners, administrators, and staff to manage tenants, rooms, billing, payments, utilities, expenses, and reports in one place. Tenants get their own accounts to view their room, bills, payment history, and notifications.

> **This is a student project and it is not finished.** Do not use it with real tenants yet. Use only invented names, IDs and payments.

The design of every module is in the [docs](docs/) folder. Start with [docs/foundation.md](docs/foundation.md).

## Tech stack

| Layer | Technology |
|---|---|
| Frontend | HTML5, CSS3, JavaScript (ES6+), Bootstrap 5, Chart.js |
| Backend | Node.js, Express 5 (JSON API) |
| Database | MySQL 8 (plain SQL via `mysql2`, numbered migrations) |
| Tools | Visual Studio Code, Git, GitHub |

Locale: Philippines, ₱ peso, Asia/Manila time.

**Full stack details and coding rules: [docs/tech-stack.md](docs/tech-stack.md).** Read it before working on any module.

## Project structure

```
backend/
  config/database.js   MySQL connection pool
  app.js               Express app: middleware, sessions, routes
  server.js            Entry point
frontend/public/       HTML pages, CSS, client-side JS
database/migrations/   Numbered database changes (none yet)
docs/                  Design of every module, rules and legal notes
```

## Getting started

1. Install [Node.js](https://nodejs.org) (v20 or later) and MySQL 8.
2. Install dependencies:
   ```
   npm install
   ```
3. Copy `.env.example` to `.env` and fill in your MySQL password and a `SESSION_SECRET`.
4. Create an empty MySQL database with the name you wrote in `DB_NAME`. The command that creates the tables is added when development starts.
5. Start the development server:
   ```
   npm run dev
   ```
6. Open http://localhost:3000

## User roles

- **Admin**: the owner or a business partner. Can open every module. Approves major actions only in the areas they cover: Financial, Property or Tenancy.
- **Staff**: only what their roles allow, and only in their assigned buildings.
- **Tenant**: monthly tenants, by invitation. They see only their own room, bills, payments and requests.
