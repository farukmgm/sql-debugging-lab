
# SQL Troubleshooting Case Study #001

## Retailer Sales Database: Schema Design and SQL Query Troubleshooting

**Status:** Practical investigation complete; final reproducibility review pending  
**Technology:** SQLite  
**Project type:** Relational database design, SQL troubleshooting, and data verification

---

## 1. Project overview

A retailer needs a relational database for recording customers, products, and customer orders.

The database should support questions such as:

- How much has each customer spent?
- Which products has each customer purchased?
- How many units of each product have been sold?
- What is the total sales value?

The objective of this case study was to design the database, investigate SQL query behaviour, diagnose errors, correct the queries, and verify the results independently.

## 2. Database design

The database consists of three relational tables:

### customers

Stores customer information.

- `id`: Primary key.
- `customer_name`: Unique customer name.
- `created_at`: Record creation timestamp.

### order_items

Stores the products available to the retailer.

- `id`: Primary key.
- `item_name`: Unique product name.

### orders

Stores individual customer order records.

- `id`: Primary key.
- `customer_id`: Foreign key referencing `customers.id`.
- `item_id`: Foreign key referencing `order_items.id`.
- `quantity`: Number of units ordered.
- `price`: Price per unit.
- `order_date`: Order timestamp.
- `ship_date`: Shipping timestamp.
- `is_shipped`: Shipping status.

### Relationships

- One customer can have multiple order records.
- One product can appear in multiple order records.
- Each order record references one customer and one product.

The corrected schema is preserved in `03_corrected_schema.sql`.

## 3. Initial schema investigation

During the initial investigation, the `orders` table was defined before the referenced `order_items` table.

SQLite permits a foreign-key declaration to reference a table that has not yet been created. Therefore, the creation order was not itself a schema error.

A separate naming inconsistency was also identified: the initial `order_items` table used `name`, while the original query expected `item_name`.

The original random-pricing database was updated using:

```sql
ALTER TABLE order_items
RENAME COLUMN name TO item_name;
```

The migration was verified by inspecting the resulting schema, checking the five product records, and running:

```sql
PRAGMA foreign_key_check;
```

No foreign-key violations were returned.

The cleaned canonical database was not modified during this migration.

## 4. Dataset preparation and provenance

Two database versions were retained for different purposes:

| Database | Description | Total spending |
|---|---|---:|
| `retailer.db` | Cleaned canonical dataset with consistent product pricing | 12,350 |
| `retailer_original_random_pricing.db` | Original dataset with randomly generated per-order prices | 14,088 |

The difference in totals is attributable to the different pricing data, not an aggregation error.

The cleaned canonical database was used for the corrected query results and final verification.

## 5. Initial query investigation

The initial aggregation query selected customer and product names while grouping only by customer ID.

SQLite permits nonaggregated columns that are not included in the `GROUP BY` clause, commonly called bare columns.

Consequently, a selected product name could represent an arbitrary row from a customer's group rather than a complete product breakdown.

The customer-level spending calculation could still be correct, but the selected product name did not reliably represent all products purchased.

This demonstrated why successful query execution does not necessarily mean the result answers the intended business question.

## 6. Corrected customer spending query

The customer spending query was corrected to aggregate spending at the customer level:

```sql
SELECT
    c.customer_name,
    SUM(o.quantity * o.price) AS total_spending
FROM customers AS c
JOIN orders AS o
    ON o.customer_id = c.id
GROUP BY
    c.id,
    c.customer_name
ORDER BY total_spending DESC;
```

### Verified results

| Customer | Total spending |
|---|---:|
| Adam | 8,000 |
| Moses | 2,150 |
| Yusuf | 1,300 |
| Ibrahim | 900 |
| **Grand total** | **12,350** |

The corrected query is preserved in `04_corrected_queries.sql`.

## 7. Customer-product breakdown

A separate query was designed to show spending and units purchased for each customer-product combination.

It groups by both customer and product identifiers and names.

The corrected implementation is preserved in `06_corrected_bug.sql`.

### Verified results

| Customer | Product | Units | Spending |
|---|---|---:|---:|
| Adam | Huawei | 4 | 2,600 |
| Adam | Itel | 8 | 2,000 |
| Adam | Samsung | 4 | 3,400 |
| Ibrahim | Tecno | 3 | 900 |
| Moses | Huawei | 1 | 650 |
| Moses | Nokia | 1 | 350 |
| Moses | Samsung | 1 | 850 |
| Moses | Tecno | 1 | 300 |
| Yusuf | Nokia | 2 | 700 |
| Yusuf | Tecno | 2 | 600 |

The report contains ten customer-product combinations.

## 8. Deliberate JOIN error: diagnosis and correction

A deliberate JOIN error was introduced to test the ability to identify a logically incorrect relationship.

### Faulty condition

```sql
ON oi.id = o.customer_id
```

This compares the product primary key with the customer foreign key.

### Correct condition

```sql
ON oi.id = o.item_id
```

This correctly connects each order record to its referenced product.

### Observed impact

The faulty query executed successfully but returned misleading product associations.

The output contained four customer-level rows rather than the ten expected customer-product combinations.

The customer-level totals happened to remain correct, but the product labels and breakdown were wrong.

This was a semantic JOIN error, not a syntax error.

The original faulty and corrected queries are preserved separately:

- `05_deliberate_bug.sql`
- `06_corrected_bug.sql`

The detailed diagnosis is documented in `07_bug_diagnosis.md`.

## 9. Foreign-key and aggregate verification

### Foreign-key verification

SQLite foreign-key enforcement was initially found disabled on the test connection:

```sql
PRAGMA foreign_keys;
```

The result was `0`.

After enabling it:

```sql
PRAGMA foreign_keys = ON;
```

the result was `1`.

A controlled in-memory test attempted to insert an order referencing a nonexistent customer. SQLite rejected the insert with a foreign-key constraint error.

The canonical database was also checked using:

```sql
PRAGMA foreign_key_check;
```

No violations were returned.

### Aggregate reconciliation

Multiple independent calculations were performed against the cleaned canonical database.

| Verification | Total units | Total spending |
|---|---:|---:|
| Direct order aggregation | 27 | 12,350 |
| Sum of customer totals | 27 | 12,350 |
| Sum of customer-product totals | 27 | 12,350 |
| Independent product-level aggregation | 27 | 12,350 |

The independent product-level check is preserved in `08_verify_aggregate_totals.sql`.

All calculations reconciled.

## 10. Key lessons learned

This investigation reinforced several important SQL concepts:

1. **Relational keys:** Foreign keys must reference the intended primary keys.
2. **Schema consistency:** Query column names must match the actual database schema.
3. **JOIN correctness:** A syntactically valid JOIN can still express the wrong relationship.
4. **Aggregation:** Grouping determines the level of detail represented by aggregate results.
5. **SQLite bare columns:** Nonaggregated selected columns outside the `GROUP BY` clause can produce misleading results.
6. **Foreign-key enforcement:** SQLite enforcement must be enabled on each connection where it is required.
7. **Independent verification:** Aggregate results should be reconciled through independent calculations.
8. **Schema migration:** SQLite's `ALTER TABLE ... RENAME COLUMN` can resolve a column naming inconsistency without recreating the database.

## 11. Project files

| File | Purpose |
|---|---|
| `01_initial_schema.sql` | Initial database schema |
| `02_initial_queries.sql` | Initial aggregation query |
| `03_corrected_schema.sql` | Corrected database schema |
| `04_corrected_queries.sql` | Customer spending query |
| `05_deliberate_bug.sql` | Deliberately faulty JOIN |
| `06_corrected_bug.sql` | Corrected customer-product query |
| `07_bug_diagnosis.md` | Detailed error diagnosis |
| `08_verify_aggregate_totals.sql` | Independent aggregate verification |
| `retailer.db` | Cleaned canonical SQLite database |
| `case-study-report.md` | Consolidated case-study report |

## 12. Conclusion

This case study demonstrates a practical SQL troubleshooting workflow, from relational schema design through query investigation, error diagnosis, correction, and independent verification.

The work demonstrates the ability to:

- Design and inspect relational database schemas.
- Understand primary-key and foreign-key relationships.
- Investigate SQL aggregation behaviour.
- Diagnose incorrect JOIN conditions.
- Correct SQL queries to meet reporting requirements.
- Validate data integrity and reconcile aggregate results.

The practical investigation is complete. Final reproducibility checks, repository documentation, and publication remain before the project is presented as a finished portfolio item.
