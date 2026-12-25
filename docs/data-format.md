# Data format (CSV)

Quid imports and exports raw data in this format. Export always follows these rules, and import accepts the result, so an export can be imported back with no changes. The stories that implement it are DAT-01, DAT-02 and DAT-03 on GitHub.

## Rules for every file

- UTF-8, header row required.
- Separator: comma, semicolon or tab. On export the user chooses it (comma by default). On import it is detected from the header row.
- Values containing the separator, a double quote or a line break are quoted (RFC 4180).
- Dates `YYYY-MM-DD`. Amounts with a dot as decimal separator and at most 2 decimals, e.g. `1200.00`.
- Booleans `true` / `false`. Empty cell = no value.
- Links between files use **names**: categories, payees and so on are matched by name, case-insensitively. Names that don't exist yet are created on import and listed in the preview.
- `id` is a UUID. It's optional on import (one is generated when empty) and always written on export. A row whose `id` already exists is skipped as a duplicate.
- The currency isn't in the files. It's an app setting.

| File | Columns (required in **bold**) |
|---|---|
| `expenses.csv` | id, **date**, **amount**, **category**, subcategory, payee, payment_method, account, labels (separated by `\|`), share_percent (1–100, default 100), note, recurring_item (name) |
| `incomes.csv` | id, **date**, **amount**, **income_category**, account, comment |
| `categories.csv` | **category**, subcategory, archived |
| `labels.csv` | **name**, start_date, end_date, archived |
| `recurring_items.csv` | id, **name**, **kind** (`fixed` / `subscription`), **cadence** (`weekly` / `monthly` / `every_n_months` / `yearly`), interval (N for every_n_months), **amount**, **category**, subcategory, payee, payment_method, account, share_percent, **start_date**, end_date |
| `payment_methods.csv`, `accounts.csv`, `payees.csv`, `income_categories.csv` | **name**, archived |
