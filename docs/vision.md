# Vision

> Working title: **Quid**. This document says *why* the app exists and *what* the first version covers. The main decisions are in [architecture.md](architecture.md#decisions). User stories and acceptance criteria are GitHub issues.

## Problem

I track my money in Excel. Entering data works, but:

- patterns across years, seasons and events (a vacation, a move) are hard to see;
- fixed costs and subscriptions, how often they recur and how their price changes, are tracked by hand;
- spending that isn't fixed but keeps coming back (the weekly supermarket, the monthly haircut) is invisible;
- the data sits in an office suite and cloud I'd rather not depend on.

## Goal

A native macOS app to record expenses and incomes and **understand where the money goes**: trends, year-over-year changes, seasonality, events, fixed costs, subscriptions and recurring habits. The data never leaves the Mac and is encrypted at rest from day one.

## Users

- **Now:** me, one person, one Mac.
- **Later (maybe):** friends and family, each with their **own separate, local data** (their own install or a fork). No shared data and no server.

## Principles

1. **Private by design.** Local only, encrypted from day one, no network access, no telemetry.
2. **The app sets the data rules.** One documented CSV format is used for both import and export.
3. **Simple entry, rich insight.** Adding an expense takes seconds, and the depth is in the analysis.
4. **Open.** GPL-3.0, a public GitHub repo. The docs live in the repo, stories and requirements in GitHub Issues.
5. **Tested and maintainable.** Automated tests at every level, quality gates that are enforced, small increments.

## Scope of the PoC

- **Secure access:** passphrase that unlocks the encrypted database, recovery key, Touch ID, auto-lock.
- **Reference data:** categories and subcategories, payees, payment methods, accounts, income categories, labels (optionally with dates).
- **Expenses** (including shared expenses with a split) and **incomes**.
- **Recurring payments:** fixed costs and subscriptions, a "Due" list, price history.
- **Analytics:** trends, year-over-year, seasonality, labels/events, fixed vs variable, top payees, unusual months, recurring spending detected automatically.
- **Data:** CSV import and export of raw (non-calculated) data, encrypted backup.
- **Reports:** monthly and yearly report screens, exportable to PDF.

## Out of scope for the PoC

Investments · budgets and targets · bank connections or sync · AI categorization · multiple currencies and exchange rates · sync between devices · iPhone/iPad app · several users in one install · Mac App Store · signed and notarized distribution (planned for later).

## Non-functional requirements

| ID | Area | Requirement |
|---|---|---|
| NFR-01 | Security | The database is encrypted at rest (SQLCipher, AES-256). It can't be opened without the passphrase or the recovery key, and there is no backdoor. |
| NFR-02 | Privacy | The app has no network permission (App Sandbox without network entitlements), sends no telemetry and doesn't check for updates. |
| NFR-03 | Privacy | Amounts, payees and notes never appear in logs. No unencrypted copy of the data is written to disk except files the user explicitly exports, after a warning. |
| NFR-04 | Security | While locked, no financial data is visible on screen. |
| NFR-05 | Performance | With 10 years of synthetic data (~25,000 expenses), every list and analytics screen is ready in under 1 s on an M1 with 8 GB of RAM. |
| NFR-06 | Performance | Cold start to the unlock screen takes under 2 s. Unlocking with the passphrase takes 0.3–1 s (the key derivation is deliberately slow). |
| NFR-07 | Reliability | Every write is transactional. Database migrations only go forward and are tested from every earlier schema version. |
| NFR-08 | Accessibility | Every control has an accessibility label, the whole app works with the keyboard alone, and the UI tests pass Xcode's accessibility audit. |
| NFR-09 | Usability | Adding a typical expense with the keyboard takes under 10 seconds. |
| NFR-10 | Maintainability | Zero lint warnings. At least 80% line coverage on the Core, Security and Store packages. Complexity and length limits are enforced by SwiftLint. |
| NFR-11 | Localization | The UI is in English. Dates and amounts are shown and entered in the Mac's regional format (e.g. `12,50` on an Italian Mac). CSV files don't depend on the region. |
| NFR-12 | Platform | macOS 26 (Tahoe) or later. |

## Glossary

| Term | Meaning |
|---|---|
| Expense | Money spent: date, amount, category, optional subcategory, labels, payee, payment method, account, note, my share. |
| Income | Money received: date, amount, income category, optional account and comment. |
| Category / subcategory | Two-level classification of expenses (e.g. *Home → Rent*). |
| Label | A tag that adds context across categories (e.g. *Vacation Japan 2026*). An expense can have several labels. A label can have a date range. |
| Payee | Who was paid (e.g. a supermarket). Used to recognise recurring spending. |
| Payment method | How it was paid (e.g. card, cash, bank transfer). |
| Account | Where the money came from (e.g. a bank or a joint account). |
| My share | The percentage of an expense that is mine (100% by default; 50% for an expense shared 50/50). Analytics use my share unless I switch to full amounts. |
| Recurring item | A declared fixed cost (rent, gym) or subscription with a cadence (weekly, monthly, every N months, yearly). |
| Due | A recurring item whose next payment date has arrived. |
| Detected pattern | Spending the app sees coming back regularly (same payee) that isn't declared as a recurring item. |
| Data key | The random key that encrypts the database. It is stored only in locked (wrapped) form. |
| Recovery key | A long code shown once at setup. It is the only way back in if the passphrase is forgotten. |

## Success criteria

- I've used the app instead of Excel for new entries for at least two months.
- My historical data is imported, and the app answers: where did the money go this month or year, what changed compared with last year, what did a vacation cost, what are my fixed costs, and how have my subscriptions changed in price.
- Every *Must* story is accepted, its acceptance criteria are automated wherever feasible, and CI is green.
