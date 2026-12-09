USE retail_sales_db;

DELIMITER //

-- Validate stock before any order item is inserted.
DROP TRIGGER IF EXISTS trg_check_stock//
CREATE TRIGGER trg_check_stock
BEFORE INSERT ON order_items
FOR EACH ROW
BEGIN
    DECLARE available_stock INT;
    SELECT stock_quantity INTO available_stock
    FROM products
    WHERE product_id = NEW.product_id
    FOR UPDATE;

    IF available_stock IS NULL THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Product does not exist';
    ELSEIF available_stock < NEW.quantity THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Insufficient stock for this product';
    END IF;
END//

-- Deduct stock and write an inventory audit record after an item is inserted.
DROP TRIGGER IF EXISTS trg_reduce_stock//
CREATE TRIGGER trg_reduce_stock
AFTER INSERT ON order_items
FOR EACH ROW
BEGIN
    UPDATE products
    SET stock_quantity = stock_quantity - NEW.quantity
    WHERE product_id = NEW.product_id;

    INSERT INTO inventory_movements (product_id, movement_type, quantity, remarks)
    VALUES (NEW.product_id, 'OUT', NEW.quantity,
            CONCAT('Sale for order #', NEW.order_id));
END//

-- List a customer's orders and totals.
DROP PROCEDURE IF EXISTS GetCustomerOrders//
CREATE PROCEDURE GetCustomerOrders(IN p_customer_id INT)
BEGIN
    SELECT o.order_id, o.order_date, o.order_status,
           SUM(oi.quantity * oi.unit_price) - o.discount_amount AS order_total
    FROM orders o
    JOIN order_items oi ON oi.order_id = o.order_id
    WHERE o.customer_id = p_customer_id
    GROUP BY o.order_id, o.order_date, o.order_status, o.discount_amount
    ORDER BY o.order_date DESC;
END//

-- Place a single-product order safely.
-- All changes are committed together, or rolled back if any step fails.
DROP PROCEDURE IF EXISTS PlaceOrder//
CREATE PROCEDURE PlaceOrder(
    IN p_customer_id INT,
    IN p_product_id INT,
    IN p_quantity INT,
    IN p_payment_method VARCHAR(20),
    IN p_discount DECIMAL(10,2)
)
BEGIN
    DECLARE v_price DECIMAL(10,2);
    DECLARE v_stock INT;
    DECLARE v_order_id INT;
    DECLARE v_total DECIMAL(10,2);

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;

    IF p_quantity <= 0 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Quantity must be greater than zero';
    END IF;

    IF p_discount IS NULL OR p_discount < 0 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Discount cannot be negative or NULL';
    END IF;

    START TRANSACTION;

    SELECT unit_price, stock_quantity
      INTO v_price, v_stock
    FROM products
    WHERE product_id = p_product_id AND active = TRUE
    FOR UPDATE;

    IF v_price IS NULL THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Product not found or inactive';
    END IF;

    IF v_stock < p_quantity THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Insufficient stock';
    END IF;

    SET v_total = (v_price * p_quantity) - p_discount;

    IF v_total < 0 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Discount cannot exceed order subtotal';
    END IF;

    INSERT INTO orders (customer_id, order_status, discount_amount)
    VALUES (p_customer_id, 'PLACED', p_discount);

    SET v_order_id = LAST_INSERT_ID();

    INSERT INTO order_items (order_id, product_id, quantity, unit_price)
    VALUES (v_order_id, p_product_id, p_quantity, v_price);

    INSERT INTO payments (order_id, amount, payment_method, payment_status)
    VALUES (v_order_id, v_total, p_payment_method, 'SUCCESS');

    UPDATE orders SET order_status = 'PAID' WHERE order_id = v_order_id;

    COMMIT;

    SELECT v_order_id AS new_order_id, v_total AS amount_paid,
           'Order placed successfully' AS result_message;
END//

DELIMITER ;

-- Examples (run manually after loading all files):
-- CALL GetCustomerOrders(1);
-- CALL PlaceOrder(1, 1, 2, 'UPI', 50.00);
-- Check stock: SELECT product_name, stock_quantity FROM products WHERE product_id = 1;
-- Test insufficient stock by requesting more than available; the transaction should roll back.
