# sql-ecommerce-analytics
# E-Commerce Sales & Inventory Relational Database (ANSI SQL)

A normalized relational database schema and analytical query suite written in standard **ANSI SQL** to model customer orders, product inventory, and revenue reporting.

## Key SQL Concepts Demonstrated
- **Schema Design & Data Integrity (DDL):** Normalized 3NF tables (`Customers`, `Products`, `Orders`, `Order_Items`) enforced with `PRIMARY KEY`, `FOREIGN KEY`, `UNIQUE`, `NOT NULL`, and `CHECK` constraints.
- **Multi-Table Joins & Aggregations:** Complex `INNER JOIN` and `LEFT JOIN` queries combined with `GROUP BY`, `HAVING`, `SUM()`, `COUNT(DISTINCT ...)`, and `COALESCE()`.
- **CTEs & Window Functions:** Common Table Expressions (`WITH`) paired with `RANK() OVER (PARTITION BY ...)` to rank top-performing products per category.
- **Subqueries:** Nested scalar and derived-table subqueries to identify high-value customers exceeding average order spend.
