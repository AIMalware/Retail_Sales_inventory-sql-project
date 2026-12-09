USE retail_sales_db;

-- 1. Product catalogue with category and supplier.
SELECT p.product_id, p.product_name, c.category_name, s.supplier_name,
       p.unit_price, p.stock_quantity
FROM products p
JOIN categories c ON c.category_id = p.category_id
LEFT JOIN suppliers s ON s.supplier_id = p.supplier_id;

-- 2. Order totals after discount.
SELECT o.order_id, CONCAT(c.first_name,' ',c.last_name) AS customer_name,
       SUM(oi.quantity * oi.unit_price) AS subtotal,
       o.discount_amount,
       SUM(oi.quantity * oi.unit_price) - o.discount_amount AS final_total
FROM orders o
JOIN customers c ON c.customer_id = o.customer_id
JOIN order_items oi ON oi.order_id = o.order_id
GROUP BY o.order_id, customer_name, o.discount_amount
ORDER BY final_total DESC;

-- 3. Customers with more than one order.
SELECT c.customer_id, c.first_name, c.last_name, COUNT(*) AS order_count
FROM customers c JOIN orders o ON o.customer_id = c.customer_id
GROUP BY c.customer_id, c.first_name, c.last_name
HAVING COUNT(*) > 1;

-- 4. Products priced above average.
SELECT product_name, unit_price
FROM products
WHERE unit_price > (SELECT AVG(unit_price) FROM products);

-- 5. Monthly successful payment revenue and previous month comparison.
WITH monthly_revenue AS (
    SELECT DATE_FORMAT(payment_date,'%Y-%m') AS sales_month, SUM(amount) AS revenue
    FROM payments
    WHERE payment_status = 'SUCCESS'
    GROUP BY DATE_FORMAT(payment_date,'%Y-%m')
)
SELECT sales_month, revenue,
       LAG(revenue) OVER (ORDER BY sales_month) AS previous_month_revenue
FROM monthly_revenue
ORDER BY sales_month;

-- 6. Rank products by sales revenue.
WITH product_revenue AS (
    SELECT p.product_id, p.product_name,
           SUM(oi.quantity * oi.unit_price) AS revenue
    FROM products p
    JOIN order_items oi ON oi.product_id = p.product_id
    JOIN orders o ON o.order_id = oi.order_id
    WHERE o.order_status <> 'CANCELLED'
    GROUP BY p.product_id, p.product_name
)
SELECT product_name, revenue,
       DENSE_RANK() OVER (ORDER BY revenue DESC) AS revenue_rank
FROM product_revenue;

-- 7. Top five customers by successful payment amount.
SELECT c.customer_id, CONCAT(c.first_name,' ',c.last_name) AS customer_name,
       SUM(pay.amount) AS total_paid
FROM customers c
JOIN orders o ON o.customer_id = c.customer_id
JOIN payments pay ON pay.order_id = o.order_id
WHERE pay.payment_status = 'SUCCESS'
GROUP BY c.customer_id, customer_name
ORDER BY total_paid DESC
LIMIT 5;

-- 8. Low-stock alert.
SELECT product_name, stock_quantity, reorder_level
FROM products
WHERE stock_quantity <= reorder_level
ORDER BY stock_quantity;

-- 9. Category-wise units sold (excluding cancelled orders).
SELECT c.category_name, SUM(oi.quantity) AS units_sold
FROM categories c
JOIN products p ON p.category_id = c.category_id
JOIN order_items oi ON oi.product_id = p.product_id
JOIN orders o ON o.order_id = oi.order_id
WHERE o.order_status <> 'CANCELLED'
GROUP BY c.category_name
ORDER BY units_sold DESC;

-- 10. Customers who have never ordered.
SELECT c.customer_id, c.first_name, c.last_name
FROM customers c
LEFT JOIN orders o ON o.customer_id = c.customer_id
WHERE o.order_id IS NULL;

-- 11. Views for reusable reporting.
CREATE OR REPLACE VIEW vw_low_stock AS
SELECT product_id, product_name, stock_quantity, reorder_level
FROM products
WHERE stock_quantity <= reorder_level;

CREATE OR REPLACE VIEW vw_monthly_sales AS
SELECT DATE_FORMAT(o.order_date,'%Y-%m') AS sales_month,
       SUM(oi.quantity * oi.unit_price) AS gross_sales
FROM orders o
JOIN order_items oi ON oi.order_id = o.order_id
WHERE o.order_status <> 'CANCELLED'
GROUP BY DATE_FORMAT(o.order_date,'%Y-%m');

SELECT * FROM vw_low_stock;
SELECT * FROM vw_monthly_sales ORDER BY sales_month;

-- 12. ROW_NUMBER example: most recent order per customer.
WITH ranked_orders AS (
    SELECT order_id, customer_id, order_date,
           ROW_NUMBER() OVER (PARTITION BY customer_id ORDER BY order_date DESC) AS rn
    FROM orders
)
SELECT * FROM ranked_orders WHERE rn = 1;
