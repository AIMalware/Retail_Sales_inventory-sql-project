# Retail Sales & Inventory Management System (MySQL)

## Project summary
A relational database project for a retail store. It manages customers, product categories, suppliers, products, orders, order items, payments and inventory movements. It also provides sales reports and a safe order-processing procedure.

## Technology
- MySQL 8.0+
- MySQL Workbench

## Project structure
- `01_schema.sql` — creates the database, tables, constraints and indexes.
- `02_sample_data.sql` — inserts sample records.
- `03_queries.sql` — joins, grouping, HAVING, subqueries, CTEs, window functions and views.
- `04_procedures_triggers.sql` — stock validation, inventory update triggers, customer-order procedure and transaction-safe order procedure.

## Run instructions
1. Install MySQL Server 8.0+ and open MySQL Workbench.
2. Run the files in this order:
   1. `01_schema.sql`
   2. `02_sample_data.sql`
   3. `03_queries.sql`
   4. `04_procedures_triggers.sql`
3. Refresh the Schemas panel and open `retail_sales_db`.
4. To test order placement, run:
   `CALL PlaceOrder(1, 1, 2, 'UPI', 50.00);`
5. Check the new order, payment, stock and inventory movement records.

## Key features
- Relational schema with primary keys, foreign keys, unique constraints and CHECK constraints.
- Customer, product, supplier, order and payment records.
- Sales analysis using JOIN, GROUP BY, HAVING, subqueries, CTEs and window functions.
- Views for monthly sales and low-stock reporting.
- Stock validation before inserting an order item.
- Inventory deduction and audit movement after a sale.
- `PlaceOrder` uses a transaction so the order, item, payment and stock update succeed or roll back together.

## Important notes
- The sample data is loaded before the triggers are created. Therefore sample order rows do not deduct stock again.
- The stock trigger applies to newly inserted order items after the trigger is created.
- `PlaceOrder` is a demonstration procedure for one product per order. A production application would normally support multiple items, payment gateway confirmation, refunds, role-based access and additional concurrency/error handling.
- The supplied records are fictional sample data.

## Before submitting
Run the scripts, test the procedure, take screenshots of the schema and query outputs, and make sure you can explain the tables, relationships, joins, window functions, triggers and transaction handling. Describe honestly which parts you personally changed and tested.
