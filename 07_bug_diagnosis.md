
# Deliberate SQL Error — Diagnosis

## 1. Observed behaviour

The deliberately faulty query executed successfully but returned an incorrect customer-product breakdown.

Observed output:

| customer_name | item_name | total_units | total_spending |
|---|---|---:|---:|
| Adam | Huawei | 16 | 8000 |
| Ibrahim | Tecno | 3 | 900 |
| Moses | Nokia | 4 | 2150 |
| Yusuf | Samsung | 4 | 1300 |

Although the customer-level spending totals were preserved, the product associations were incorrect. Each customer appeared with only one product instead of the complete list of products purchased.

## 2. Expected behaviour

The intended result was a breakdown of purchases by both customer and product.

The corrected query returned:

| customer_name | item_name | total_units | total_spending |
|---|---|---:|---:|
| Adam | Huawei | 4 | 2600 |
| Adam | Itel | 8 | 2000 |
| Adam | Samsung | 4 | 3400 |
| Ibrahim | Tecno | 3 | 900 |
| Moses | Huawei | 1 | 650 |
| Moses | Nokia | 1 | 350 |
| Moses | Samsung | 1 | 850 |
| Moses | Tecno | 1 | 300 |
| Yusuf | Nokia | 2 | 700 |
| Yusuf | Tecno | 2 | 600 |

The expected result contains ten customer-product combinations rather than four customer-level rows.

## 3. Root cause

The root cause was an incorrect JOIN condition in the product relationship:

```sql
ON oi.id = o.customer_id
```

This compared the product table's primary key (`oi.id`) with the customer foreign key (`o.customer_id`).

The correct relationship uses the order's product foreign key:

```sql
ON oi.id = o.item_id
```

The faulty condition associated order records with products whose identifiers happened to match the corresponding customer identifiers.

## 4. Why the query still executed

The query was syntactically valid. Both columns used in the incorrect JOIN condition existed, and SQLite could evaluate the comparison.

SQL does not automatically determine whether a JOIN expresses the intended business relationship. Consequently, a query can execute without a syntax error and still return semantically incorrect results.

## 5. Impact

The incorrect JOIN caused:

- Incorrect associations between customers and products.
- Missing customer-product combinations.
- Product-level quantities and spending to be aggregated against the wrong product labels.

The customer-level totals happened to remain correct because the faulty JOIN matched each customer's order records to a single product record rather than excluding those orders.

This made the output particularly misleading: the overall spending figures looked plausible even though the product breakdown was wrong.

## 6. Correction

The product JOIN was corrected by changing:

```sql
ON oi.id = o.customer_id
```

to:

```sql
ON oi.id = o.item_id
```

The corrected query also groups by the customer and product identifiers and their corresponding names, ensuring that each customer-product combination is reported separately.

The corrected implementation is preserved in:

`06_corrected_bug.sql`

## 7. Verification

The corrected query was executed against the canonical cleaned database and returned ten customer-product combinations.

An independent product-level aggregate verification produced:

| Metric | Result |
|---|---:|
| Total units | 27 |
| Total spending | 12,350 |

These results agreed with the customer-level and customer-product aggregate checks performed earlier.

The original faulty query and corrected query are preserved separately in:

- `05_deliberate_bug.sql`
- `06_corrected_bug.sql`

The independent aggregate verification is preserved in:

- `08_verify_aggregate_totals.sql`

## 8. Conclusion

This exercise demonstrated that a SQL query can execute successfully while producing incorrect results because of a logically incorrect JOIN condition.

The investigation involved examining table relationships, identifying the incorrect key comparison, correcting the JOIN, and independently verifying the resulting aggregates.

It reinforced the importance of understanding relational keys and validating query results rather than relying solely on successful execution.
