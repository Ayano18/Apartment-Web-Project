# DAMS Tech Stack

The final technology stack for DAMS and the rules to follow when coding with it. Decided December 2026.

Read this before you start working on any module.

## Overview

| Layer | Technology | Used for |
|---|---|---|
| Frontend | HTML5, CSS3, JavaScript (ES6+) | Page structure, styling, in-browser behavior |
| Frontend | Bootstrap 5 | Responsive layout and UI components |
| Frontend | Chart.js | Dashboard charts |
| Backend | Node.js | Server-side JavaScript runtime |
| Backend | Express 5 | Web server and JSON API |
| Database | MySQL 9.7 LTS | All system data |
| Database | `mysql2` | Database driver, parameterized queries |
| Sessions | `express-session`, `express-mysql-session` | Login sessions stored in MySQL |
| Security | `bcryptjs` | Password hashing |
| Security | `helmet` | Secure HTTP headers |
| Security | `express-validator` | Server-side input validation |
| Security | `express-rate-limit` | Blocking repeated failed logins |
| Security | CSRF tokens | Blocking forged requests from other websites |
| Email | Nodemailer + Gmail app password | Invitations and notifications |
| Uploads | `multer` | Tenant IDs, profile photos, payment proofs, expense receipts, signed papers and repair photos |
| Scheduled tasks | `node-cron` | Deadline-based automatic actions |
| Receipts and reports | Print CSS (browser print / Save as PDF) | Printable receipts and reports |
| Export | CSV | Exporting records for Excel |
| Configuration | `dotenv` | Loading settings from `.env` |
| Logging | `morgan` | Request logging during development |
| Development | `nodemon` | Auto-restart on code changes |
| Tools | Visual Studio Code, Git, GitHub | Editing and version control |

Optional, only if needed later: **PDFKit** (real PDF files) and **ExcelJS** (formatted `.xlsx` exports).

## Architecture

DAMS uses **plain HTML pages + a JSON API**:

1. The server sends a page's HTML layout.
2. JavaScript on that page calls the API with `fetch` (for example `GET /api/tenants`).
3. The server checks the user's login and permissions, queries MySQL, and returns JSON.
4. The page displays the data.

DAMS does not use server-side templates (EJS or similar).

## Locale

- **Country:** Philippines
- **Currency:** Philippine peso (₱), shown as `₱4,100.00`
- **Time zone:** `Asia/Manila`, set once for the whole system; Node.js and MySQL both use it

## Environment

- Development runs on **localhost** (`http://localhost:3000`), with MySQL 9.7 LTS on the same computer. DAMS answers only this computer, unless `HOST` in `.env` says otherwise.
- Passwords and secrets are kept in the `.env` file. **Never commit `.env`.** Copy `.env.example` instead.
- Publishing online (free subdomain or paid domain) will be decided near the end of development.
- Budget: free tools only.

## Coding rules

### Security

1. **The server checks permissions on every API request.** Hiding a button in the page is only cosmetic; it is never the protection.
2. **Every action that changes data sends a CSRF token.** Use the shared `fetch` helper, which adds it automatically.
3. **Validate all input on the server** with `express-validator`, even if the page already checks it.
4. **Uploaded files never go in `frontend/public/`.** They are saved in a private folder and served only after a permission check.

### Database

5. **Always use `?` placeholders in SQL.** Never build a query by joining strings with user input.
   ```js
   // Correct
   pool.query('SELECT * FROM tenants WHERE id = ?', [tenantId]);

   // Never do this (SQL injection)
   pool.query('SELECT * FROM tenants WHERE id = ' + tenantId);
   ```
6. **Plain SQL only; no ORM.**

### Money

7. **Money columns are `DECIMAL(12,2)`.**
8. **Never add or subtract money with JavaScript `+` / `-` on decimals.** Do totals and balances in SQL (`SUM(amount)`), or work in whole centavos (₱412.35 → `41235`).
   ```js
   0.1 + 0.2   // 0.30000000000000004, which is why this rule exists
   ```

### Migrations

9. **Every change to the database structure is a new numbered migration file** in `database/migrations/`, for example:
   ```
   001_create_users.sql
   002_create_buildings_and_rooms.sql
   003_add_phone_to_users.sql
   ```
   Never create or change tables by hand in MySQL Workbench.
10. **Never edit a migration file after it has been used on a database.** The database would no longer match the file. To fix a mistake, add a new migration.
11. **After getting new code from GitHub, run `npm run migrate`** so the database matches it. It applies only the files that the database does not have yet.
