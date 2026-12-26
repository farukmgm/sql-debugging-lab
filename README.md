
# SQL Troubleshooting Case Study #001

**Retailer Sales Database: Schema Design and SQL Query Troubleshooting**

A practical SQLite project demonstrating relational database design, SQL query debugging, JOIN troubleshooting, aggregation, and independent data verification.

## Project overview

This project simulates a retailer's sales database containing customers, products, and orders.

The investigation focuses on answering questions such as:

- How much has each customer spent?
- Which products has each customer purchased?
- How many units of each product were sold?
- Are the resulting aggregate figures accurate?

The project demonstrates how to investigate incorrect SQL results, identify their root causes, implement corrections, and independently verify the results.

## Technologies

- SQLite
- SQL
- SQLite command-line interface

## Skills demonstrated

- Relational database design
- Primary keys and foreign keys
- SQL JOIN operations
- Aggregate functions (`SUM`, `COUNT`)
- `GROUP BY` and `ORDER BY`
- SQLite schema inspection and migration
- Foreign-key integrity checks
- SQL debugging and result reconciliation

## Project structure

```text
retailer-case-study/
│
├── 01_initial_schema.sql
├── 02_initial_queries.sql
├── 03_corrected_schema.sql
├── 04_corrected_queries.sql
├── 05_deliberate_bug.sql
├── 06_corrected_bug.sql
├── 07_bug_diagnosis.md
├── 08_verify_aggregate_totals.sql
│
├── retailer.db
├── retailer_original_random_pricing.db
├── case-study-report.md
└── README.md
```

## Case study exercises

### 1. Initial database design and query investigation

The initial schema and query scripts preserve the original investigation.

Issues examined include:

- Schema and query column-name consistency.
- Foreign-key relationships.
- SQLite aggregate-query behaviour.
- Bare columns in aggregate queries.

See `01_initial_schema.sql` and `02_initial_queries.sql`.

### 2. Corrected customer spending query

The customer spending query calculates the total amount spent by each customer.

See `04_corrected_queries.sql`.

### 3. Deliberate JOIN troubleshooting exercise

A deliberately incorrect JOIN condition was introduced:

```sql
ON oi.id = o.customer_id
```

The query executed but associated order records with incorrect products.

The corrected relationship is:

```sql
ON oi.id = o.item_id
```

Compare:

- `05_deliberate_bug.sql`
- `06_corrected_bug.sql`

The diagnosis is documented in `07_bug_diagnosis.md`.

## Verification results

All final aggregate verification was performed against the cleaned canonical database, `retailer.db`.

### 1. Customer spending

The corrected customer-level query returned:

| Customer | Total spending |
|---|---:|
| Adam | 8,000 |
| Moses | 2,150 |
| Yusuf | 1,300 |
| Ibrahim | 900 |
| **Grand total** | **12,350** |

### 2. Customer-product breakdown

The corrected JOIN query returned ten customer-product combinations.

The results accounted for:

- **27 total units**
- **12,350 total spending**

### 3. Independent aggregate reconciliation

An independent product-level aggregation was executed using `08_verify_aggregate_totals.sql`.

Expected output:

| Metric | Verified result |
|---|---:|
| Total units | 27 |
| Total spending | 12,350 |

The independent result agreed with the customer-level and customer-product calculations.

This provided an additional check that the corrected JOIN and aggregation produced consistent totals.

### 4. Foreign-key integrity

The canonical database was checked using:

```sql
PRAGMA foreign_key_check;
```

No foreign-key violations were returned.

Foreign-key enforcement was also tested separately by enabling it with:

```sql
PRAGMA foreign_keys = ON;
```

A controlled in-memory test confirmed that SQLite rejected an order referencing a nonexistent customer.

**Verification outcome:** All recorded aggregate totals reconciled, and no foreign-key violations were detected.

## Running the queries

### Requirements

Install SQLite and ensure the `sqlite3` command-line program is available.

Open a terminal in the project directory.

### Run the customer spending query

```bash
sqlite3 --box retailer.db ".read 04_corrected_queries.sql"
```

### Run the deliberately faulty JOIN

```bash
sqlite3 --box retailer.db ".read 05_deliberate_bug.sql"
```

### Run the corrected JOIN

```bash
sqlite3 --box retailer.db ".read 06_corrected_bug.sql"
```

### Run independent aggregate verification

```bash
sqlite3 --box retailer.db ".read 08_verify_aggregate_totals.sql"
```

### Check foreign-key integrity

```bash
sqlite3 retailer.db "PRAGMA foreign_key_check;"
```

The supplied `retailer.db` is the cleaned canonical dataset used
for the reported results. The SQL scripts and databases are
provided for inspection and query execution; a complete fresh
database rebuild also requires the original data-loading
procedure, which is not included in this project version.

## Database versions and data provenance

Two database versions were retained during the investigation:

| Database | Description | Total spending |
|---|---|---:|
| `retailer.db` | Cleaned canonical dataset with consistent product pricing | 12,350 |
| `retailer_original_random_pricing.db` | Original dataset with randomly generated per-order prices | 14,088 |

The original database is preserved unchanged and included for
historical reference, data provenance, and independent inspection.

The difference in total spending reflects the different pricing
data, not an aggregation error.

The cleaned canonical database is the reference dataset for the
final verification results.

Both databases passed SQLite integrity checks and returned no
foreign-key violations during verification.

## Documentation

For a detailed account of the investigation, findings, and technical lessons, see:

- `case-study-report.md` — consolidated case-study report.
- `07_bug_diagnosis.md` — detailed diagnosis of the deliberate JOIN error.

## Conclusion

This project demonstrates a practical SQL troubleshooting workflow, from relational schema design through query investigation, error diagnosis, correction, and independent verification.

It highlights the importance of understanding table relationships, checking aggregation logic, and validating results rather than relying solely on successful query execution.

**Project status:** Practical investigation complete; published on GitHub. Both database versions are included for inspection and verification.
