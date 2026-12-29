# Legal and Publishing Checklist

What to check before sharing DAMS on GitHub, publishing it, or using it with real tenants. Last updated December 29, 2026.

**This is the project's own research, not legal advice.** Completing this list lowers the risk. It does not guarantee that nobody will complain or sue.

## When each part applies

| Stage | Main risk | Complete |
|---|---|---|
| **Code on GitHub** | Leaking passwords or real people's data | Part 1 |
| **Building pages** | Problems that are expensive to fix later | Parts 2 and 3 |
| **Real tenants use it** | Personal data, money and wrong promises | All parts |

A school project is not named as an exception in the Data Privacy Act. **Use only made-up people and payments** until every part is complete.

The property owner who uses DAMS decides how tenants' data is used, so most duties fall on them. A developer who hosts DAMS for an owner may have duties too. Ask an adviser.

## Part 1. Code on GitHub

The repository is public, so anyone can read it.

- [x] No password or secret in the saved history of `.env` or `.env.example` (checked December 29, 2026)
- [ ] No real names, IDs, phone numbers, payment screenshots or database copies, including in test data and screenshots
- [ ] Every sample person and account number is invented
- [x] `README.md` says that DAMS is a student project, is not finished, and must not be used with real tenants yet
- [ ] A license is chosen. Common open-source licenses, such as MIT, include a "no warranty" statement. First check the school's rules on who owns a capstone project
- [ ] No private file was ever committed. Deleting a file later does not remove it from the history

## Part 2. Every page

Use **WCAG 2.1 level AA**, the common standard for accessible websites. The Philippine policy we found covers government websites. We did not find a clear rule for private ones, but accessible pages are easier for everyone.

- [ ] **Contrast:** text is at least 4.5 to 1 against its background. Large text, icons and field borders are at least 3 to 1
- [ ] **Not color alone:** "Overdue" is also written, not only shown in red
- [ ] **Images:** useful images have alt text, and decorative ones have an empty `alt=""`
- [ ] **Buttons:** labels say what happens, such as "Approve ₱4,500 expense" instead of "OK". Icon buttons have a text label for screen readers
- [ ] **Forms:** every field has a visible label. Errors are written beside the field and say how to fix it
- [ ] **Keyboard:** everything works with Tab, Enter and Escape, in a sensible order, and the selected item is clearly visible
- [ ] **Zoom:** the page still works at 200% zoom and on a small phone
- [ ] Checked with a free tool such as Lighthouse or WAVE, **and** once by hand with only the keyboard

**Found on December 29, 2026:**

- [ ] The grey subtitle in `frontend/public/index.html` has a contrast of 4.45, just below 4.5. Use a darker grey

## Part 3. Content from other people

- [ ] **Bootstrap** is served from our own files. It now loads from jsDelivr, so each visitor's network address goes to another company
- [ ] Any future map, video, font or chart file is checked for what it sends to others, and listed on the privacy page
- [ ] Every image, icon and font is our own or has a license that allows its use. Keep the source and license in a list. There are no images yet
- [ ] Licenses of installed packages are kept. On December 29, 2026 all were permissive types, such as MIT, ISC, BSD and Apache
- [ ] No reviews, ratings or numbers of users unless they are real and can be proven
- [ ] No claims such as "100% secure", "BIR-approved" or "legally compliant"

## Part 4. Personal data

The Data Privacy Act (RA 10173) applies to tenants, guests, occupants, guardians and staff.

**Information and consent**

- [ ] The [privacy page](draft-privacy-page.md) is complete, reviewed, and matches what DAMS really does
- [ ] It is linked on the login page, in the portal and in every form that collects personal data
- [ ] People see it **before** their data is recorded (Section 16). A printed copy exists for people without an account
- [ ] Consent for date of birth and ID is asked separately, never ticked in advance, and saved with its date and version. The law treats age and government ID numbers as sensitive (Sections 3 and 13)
- [ ] Staff are also told that their logins, actions and opened pages are recorded

**Collecting and keeping**

- [ ] Each form asks only for the information listed in [tenancy.md](tenancy.md#information-collected) (Section 11)
- [ ] The [automatic removal](foundation.md#keeping-and-removing-personal-data) works and has been tested, including in the log and after restoring a backup
- [ ] No one uses copies of ID photos in chat apps, email or personal phones

**People and duties**

- [ ] One person is named as responsible for privacy (Section 21). Their contact details are in Settings
- [ ] The owner has checked registration with the National Privacy Commission. It is required with 250 or more employees, sensitive data of 1,000 or more people, or processing that is likely to be risky for people. Others submit a sworn declaration instead. **Former tenants whose data is still kept may count**
- [ ] Someone can answer a request to see, correct or remove data, and the answer is recorded
- [ ] There is an agreement with each company that stores data for DAMS, such as the hosting provider

**Tracking and cookies**

- [ ] DAMS has no analytics, advertising or social media trackers. There are none now
- [ ] Only the login and remembered-device cookies are used. If any other cookie is added, add a consent banner first

## Part 5. Business and terms

- [ ] The [terms page](draft-terms-page.md) is complete, reviewed, and linked beside the privacy page
- [x] The refund rules on the page come from Settings and match the reservation slip
- [ ] The business name, address, phone number and email address appear on every page
- [x] The rental contract has every term listed in [legal-basis.md](legal-basis.md#terms-the-rental-contract-must-state)

The Internet Transactions Act (RA 11967) requires people who sell to consumers through their own website to publish these business details. DAMS has no online booking, so the law may not apply. Showing them is simple and useful anyway. **If online booking is ever added, check this law first.**

## Part 6. Security before real use

Most of this code was written with AI help. AI-written code can look correct and still be unsafe, so a person must check it.

- [ ] Someone other than the developer, such as an instructor or a trusted programmer, reviewed the code for login, permissions, payments and file uploads
- [ ] Someone tried to break it: opening another tenant's bill by changing the address, acting without permission, and uploading a harmful file
- [ ] Every rule in [tech-stack.md](tech-stack.md#coding-rules) is followed
- [x] ID photos cannot be opened by a direct link (tested in `backend/tests/safety.test.js`)
- [x] Money rules have automatic tests that use the examples in [money.md](money.md#worked-examples)
- [ ] The site uses HTTPS, and error messages show no technical details
- [ ] Installed packages have no serious known problems (`npm audit`)
- [ ] A backup was restored successfully at least once

## Part 7. If data leaks

Examples: a stolen laptop with ID photos, a stranger in an admin account, or a list of tenants sent to the wrong person.

1. **Stop it.** Log out all devices, change passwords, and take DAMS offline if needed.
2. **Keep the evidence.** Do not clear the activity log or erase the computer.
3. **Tell the person responsible for privacy at once.** Write down when it was discovered.
4. **Decide what was exposed:** whose data, what kind, and what harm it could cause.
5. **Report it within 72 hours** of knowing or reasonably believing it happened, if the law requires it. The National Privacy Commission and the affected people must be told, even if not everything is known yet.
6. **Fix the cause** and record what was done.

- [ ] The owner has this plan, with names and phone numbers, in printed form

## Items we decided not to do

| Item | Reason |
|---|---|
| Cookie consent pop-up | DAMS uses only cookies needed to log in. We found no Philippine rule written only for cookies, and sources disagree on some details, so confirm this with an adviser |
| Separate cookies page | It is a section of the privacy page |
| Separate refund page | It is a section of the terms page |
| Removing fake reviews | There are none. Part 3 keeps it that way |

## Questions for an adviser

**Lawyer or privacy adviser**

1. Are the periods for keeping data acceptable? See [foundation.md](foundation.md#keeping-and-removing-personal-data).
2. May names, past evictions and unpaid balances be kept with no end date?
3. May DAMS record every page a tenant or staff member opens?
4. Is consent the right basis for a birth date and ID, when a person cannot stay without giving them?
5. Who is responsible if the developer hosts DAMS for a property owner?
6. Does the Internet Transactions Act apply to DAMS?
7. Are the privacy page, terms and consent wording correct?

**Accountant**

8. Which records must be kept for 5 years, and from what date?

## Sources

Accessed on December 29, 2026.

| Topic | Source | Checked |
|---|---|---|
| Data Privacy Act, RA 10173 | https://lawphil.net/statutes/repacts/ra2012/ra_10173_2012.html | Law text read, Sections 1 to 27. Its detailed rules (IRR) could not be opened |
| Internet Transactions Act, RA 11967 | https://lawphil.net/statutes/repacts/ra2023/ra_11967_2023.html | Law text read. Its detailed rules were not |
| Registration, NPC Circular 2022-04 | https://privacy.gov.ph/wp-content/uploads/2023/05/Circular-2022-04.pdf | Search summary only |
| Reporting a leak within 72 hours | https://privacy.gov.ph/wp-content/uploads/2022/01/DPO4-ThreatsandBreachManagement.pdf | Search summary only |
| Accounting records, 5 years | https://kpmg.com/ph/en/home/insights/2025/03/ensuring-compliance-preservation-and-examination-of-books-of-accounts.html | Search summary only |
| Written contracts and court judgments, 10 years (Civil Code, Article 1144) | https://lawphil.net/statutes/repacts/ra1949/ra_386_1949.html | Law text read |
| Cookies | https://www.legal500.com/developments/thought-leadership/philippines-cookies-similar-technologies/ | Search summary only |
| Government web accessibility policy | https://legaldex.com/laws/prescribing-the-philippine-web-accessibility-policy-and-adopting-for-this | Search summary only |

Read the full official documents before using these in the final paper.
