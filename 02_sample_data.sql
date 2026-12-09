USE retail_sales_db;

INSERT INTO categories (category_name) VALUES
('Electronics'),('Home Appliances'),('Books'),('Fashion'),('Grocery');

INSERT INTO suppliers (supplier_name, contact_email, city) VALUES
('TechSource India','sales@techsource.example','Bengaluru'),
('HomeNeeds Wholesale','contact@homeneeds.example','Mysuru'),
('ReadMore Distributors','orders@readmore.example','Chennai'),
('StyleHub Supply','hello@stylehub.example','Mumbai');

INSERT INTO customers (first_name,last_name,email,phone,address,city) VALUES
('Aarav','Sharma','aarav.sharma@example.com','9000000001','12 MG Road','Bengaluru'),
('Diya','Rao','diya.rao@example.com','9000000002','22 Main Street','Mysuru'),
('Rohan','Kumar','rohan.kumar@example.com','9000000003','8 Park Road','Chennai'),
('Ananya','Patil','ananya.patil@example.com','9000000004','14 Lake View','Pune'),
('Vikram','Nair','vikram.nair@example.com','9000000005','5 Residency Road','Bengaluru'),
('Meera','Joshi','meera.joshi@example.com','9000000006','19 Jubilee Hills','Hyderabad'),
('Kabir','Das','kabir.das@example.com','9000000007','4 Salt Lake','Kolkata'),
('Isha','Reddy','isha.reddy@example.com','9000000008','7 Kuvempu Nagar','Mysuru');

INSERT INTO products (product_name,description,category_id,supplier_id,unit_price,stock_quantity,reorder_level) VALUES
('Wireless Mouse','Ergonomic wireless mouse',1,1,599.00,45,10),
('Mechanical Keyboard','RGB mechanical keyboard',1,1,2499.00,18,5),
('Bluetooth Speaker','Portable Bluetooth speaker',1,1,1799.00,8,10),
('Mixer Grinder','Three-jar mixer grinder',2,2,3299.00,12,4),
('Electric Kettle','1.5 litre electric kettle',2,2,1299.00,25,8),
('SQL Fundamentals Book','Introductory SQL textbook',3,3,650.00,30,10),
('Python Programming Book','Python programming guide',3,3,799.00,6,8),
('Cotton T-Shirt','Regular fit cotton T-shirt',4,4,499.00,60,15),
('Running Shoes','Lightweight running shoes',4,4,2199.00,14,6),
('Coffee 500g','Ground coffee pack',5,NULL,350.00,40,12);

INSERT INTO orders (customer_id,order_date,order_status) VALUES
(1,'2026-01-05 10:15:00','DELIVERED'),
(2,'2026-01-08 14:30:00','DELIVERED'),
(3,'2026-01-12 11:00:00','SHIPPED'),
(1,'2026-02-02 09:20:00','DELIVERED'),
(4,'2026-02-10 16:45:00','PAID'),
(5,'2026-02-15 12:10:00','DELIVERED'),
(6,'2026-03-01 13:00:00','PLACED'),
(7,'2026-03-03 17:25:00','CANCELLED'),
(8,'2026-03-07 10:05:00','DELIVERED'),
(2,'2026-03-10 18:00:00','PAID');

INSERT INTO order_items (order_id,product_id,quantity,unit_price) VALUES
(1,1,2,599.00),(1,6,1,650.00),
(2,4,1,3299.00),(2,10,2,350.00),
(3,2,1,2499.00),(3,3,1,1799.00),
(4,7,2,799.00),(4,5,1,1299.00),
(5,9,1,2199.00),(5,8,2,499.00),
(6,1,1,599.00),(6,3,1,1799.00),
(7,4,1,3299.00),(7,6,1,650.00),
(8,8,3,499.00),
(9,2,1,2499.00),(9,10,1,350.00),
(10,5,2,1299.00),(10,1,1,599.00);

INSERT INTO payments (order_id,amount,payment_method,payment_status) VALUES
(1,1848.00,'UPI','SUCCESS'),
(2,3999.00,'CARD','SUCCESS'),
(3,4298.00,'UPI','SUCCESS'),
(4,2897.00,'NETBANKING','SUCCESS'),
(5,3197.00,'CARD','SUCCESS'),
(6,2398.00,'UPI','SUCCESS'),
(7,3949.00,'CASH','SUCCESS'),
(8,1497.00,'UPI','REFUNDED'),
(9,2849.00,'CARD','SUCCESS'),
(10,3197.00,'UPI','SUCCESS');

INSERT INTO inventory_movements (product_id,movement_type,quantity,remarks) VALUES
(1,'IN',20,'Opening stock replenishment'),
(2,'IN',10,'Supplier delivery'),
(3,'IN',5,'Supplier delivery'),
(7,'ADJUSTMENT',2,'Damaged stock recorded');
