# DAMS: Dormitory and Apartment Management System

A web-based system for dormitory and apartment owners, administrators, and staff to manage tenants, rooms, billing, payments, utilities, expenses, and reports in one place. Tenants get their own accounts to view their room, bills, payment history, and notifications.

## Tech stack

| Layer | Technology |
|---|---|
| Frontend | HTML5, CSS3, JavaScript (ES6+), Bootstrap 5, Chart.js |
| Backend | Node.js, Express 5 (JSON API) |
| Database | MySQL 8 (plain SQL via `mysql2`, numbered migrations) |
| Tools | Visual Studio Code, Git, GitHub |

Locale: Philippines, ₱ peso, Asia/Manila time.

**Full stack details and team coding rules: [docs/tech-stack.md](docs/tech-stack.md).** Read it before working on any module.

## Project structure

```
backend/
  config/database.js   MySQL connection pool
  app.js               Express app: middleware, sessions, routes
  server.js            Entry point
frontend/public/       HTML pages, CSS, client-side JS
database/schema.sql    Database tables
```

## Getting started

1. Install [Node.js](https://nodejs.org) (v20 or later) and MySQL 8.
2. Install dependencies:
   ```
   npm install
   ```
3. Copy `.env.example` to `.env` and fill in your MySQL password and a `SESSION_SECRET`.
4. Create the database:
   ```
   mysql -u root -p < database/schema.sql
   ```
5. Start the development server:
   ```
   npm run dev
   ```
6. Open http://localhost:3000

## User roles

- **Admin / Owner**: full access, including properties, rooms, rates, staff accounts, expenses, and reports.
- **Staff**: tenants, room assignments, meter readings, payments, and maintenance.
- **Tenant**: their own room, bills, payment history, and notifications.
