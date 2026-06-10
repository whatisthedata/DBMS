CREATE DATABASE DeliveryService;
USE DeliveryService;

CREATE TABLE Customers (
    customer_id INT PRIMARY KEY AUTO_INCREMENT,
    full_name VARCHAR(100) NOT NULL,
    email VARCHAR(100) UNIQUE NOT NULL,
    phone VARCHAR(20),
    address VARCHAR(300),
    registration_date DATE
);

CREATE TABLE Restaurants (
    restaurant_id INT PRIMARY KEY AUTO_INCREMENT,
    restaurant_name VARCHAR(50) NOT NULL,
    cuisine_type VARCHAR(20),
    location VARCHAR(50),
    contact_number VARCHAR(20)
);

CREATE TABLE Couriers (
    courier_id INT PRIMARY KEY AUTO_INCREMENT,
    courier_name VARCHAR(50) NOT NULL,
    vehicle_type VARCHAR(50),
    phone_number VARCHAR(20)
);

CREATE TABLE Orders (
    order_id INT PRIMARY KEY AUTO_INCREMENT,
    customer_id INT,
    restaurant_id INT,
    order_date DATETIME,
    order_status VARCHAR(50),
    total_amount DECIMAL(10,2),
    FOREIGN KEY (customer_id) REFERENCES Customers(customer_id),
    FOREIGN KEY (restaurant_id) REFERENCES Restaurants(restaurant_id)
);

CREATE TABLE Products (
    product_id INT PRIMARY KEY AUTO_INCREMENT,
    restaurant_id INT,
    product_name VARCHAR(100) NOT NULL,
    category VARCHAR(50),
    unit_price DECIMAL(10,2),
    FOREIGN KEY (restaurant_id) REFERENCES Restaurants(restaurant_id)
);

CREATE TABLE OrderProducts (
    order_product_id INT PRIMARY KEY AUTO_INCREMENT,
    order_id INT,
    product_id INT,
    quantity INT,
    product_price DECIMAL(10,2),
    FOREIGN KEY (order_id) REFERENCES Orders(order_id),
    FOREIGN KEY (product_id) REFERENCES Products(product_id)
);

CREATE TABLE Deliveries (
    delivery_id INT PRIMARY KEY AUTO_INCREMENT,
    order_id INT,
    courier_id INT,
    pickup_time DATETIME,
    delivery_time DATETIME,
    delivery_status VARCHAR(50),
    FOREIGN KEY (order_id) REFERENCES Orders(order_id),
    FOREIGN KEY (courier_id) REFERENCES Couriers(courier_id)
);

CREATE TABLE Payments (
    payment_id INT PRIMARY KEY AUTO_INCREMENT,
    order_id INT,
    payment_method VARCHAR(50),
    payment_status VARCHAR(50),
    payment_date DATETIME,
    amount_paid DECIMAL(10,2),
    FOREIGN KEY (order_id) REFERENCES Orders(order_id)
);

INSERT INTO Customers (customer_id, full_name, email, phone, address, registration_date)
VALUES
(1, 'Burak Karakan', 'bkarakan2@gmail.com', '111111111', 'Berlin', '2026-01-10'),
(2, 'John Wick', 'john1@gmail.com', '222222222', 'Munich', '2026-01-18'),
(3, 'Agent Smith', 'agent1@gmail.com', '333333333', 'Matrix', '2026-02-06');

INSERT INTO Restaurants (restaurant_id, restaurant_name, cuisine_type, location, contact_number)
VALUES
(1, 'Burgermeister', 'German', 'Berlin', '222111'),
(2, 'Umami', 'Vietnamese', 'Vietnam', '555666'),
(3, 'Doner', 'Turkish', 'Istanbul', '555333');

INSERT INTO Couriers (courier_id, courier_name, vehicle_type, phone_number)
VALUES
(987, 'Michael Zone', 'Bike', '777888'),
(876, 'Kevin Jones', 'Scooter', '777555'),
(765, 'Clark Kent', 'Car', '444333');

INSERT INTO Orders (
    order_id, customer_id, restaurant_id, order_date, order_status, total_amount)
VALUES
(123, 1, 1, '2026-03-01 12:00:00', 'Delivered', 42.00),
(234, 2, 1, '2026-03-03 15:00:00', 'Delivered', 36.00),
(345, 3, 2, '2026-03-08 20:00:00', 'Pending', 55.00);

INSERT INTO Products (product_id, restaurant_id, product_name, category, unit_price)
VALUES
(11, 1, 'Cheese Burger', 'Burger', 8.00),
(22, 1, 'Soft Drink', 'Beverage', 4.00),
(33, 2, 'Duck with Rice', 'Duck', 15.00);

INSERT INTO OrderProducts (order_id, product_id, quantity, product_price)
VALUES
(123, 11, 1, 8.00),
(123, 22, 2, 4.00),
(234, 33, 2, 15.00);

INSERT INTO Deliveries (order_id, courier_id, pickup_time, delivery_time, delivery_status)
VALUES
(123, 987, '2026-03-01 12:20:00', '2026-03-01 13:02:00', 'Completed'),
(234, 876, '2026-03-03 13:20:00', '2026-03-03 13:56:00', 'Completed'),
(345, 765, '2026-03-08 18:15:00', NULL, 'In Progress');

INSERT INTO Payments (order_id, payment_method, payment_status, payment_date, amount_paid)
VALUES
(123, 'Credit Card', 'Paid', '2026-03-01 12:00:00', 42.00),
(234, 'ApplePay', 'Paid', '2026-03-03 15:00:00', 36.00),
(345, 'Cash', 'Pending', '2026-03-08 20:00:00', 55.00);

CREATE VIEW Customer_Order_Summary AS
SELECT
    c.customer_id,
    c.full_name,
    COUNT(o.order_id) AS total_orders,
    SUM(o.total_amount) AS total_spending,
    AVG(o.total_amount) AS average_order_value
FROM Customers c
JOIN Orders o ON c.customer_id = o.customer_id
GROUP BY c.customer_id, c.full_name;

CREATE VIEW Restaurant_Performance AS
SELECT
    r.restaurant_id,
    r.restaurant_name,
    COUNT(o.order_id) AS total_orders,
    SUM(o.total_amount) AS total_revenue
FROM Restaurants r
JOIN Orders o
ON r.restaurant_id = o.restaurant_id
GROUP BY r.restaurant_id, r.restaurant_name;

SHOW CREATE VIEW Customer_Order_Summary;
SHOW CREATE VIEW Restaurant_Performance;
SELECT * FROM Restaurant_Performance;
DESCRIBE Orders;

SELECT * FROM Orders;

DROP TABLE Orders, OrderProducts, Deliveries, Payments;

SELECT COUNT(*)‚
FROM Customers;


#Query - 1 BEFORE OPTIMIZATION: Courier Performance Query (JOIN + GROUP BY)
DELIMITER //
CREATE PROCEDURE GetCourierPerformance1()
BEGIN
    SELECT
        c.courier_id,
        c.courier_name,
        COUNT(d.delivery_id) AS total_completed_deliveries,
        AVG(TIMESTAMPDIFF(MINUTE, d.pickup_time, d.delivery_time)) AS avg_delivery_minutes
    FROM Couriers c
    JOIN Deliveries d
        ON c.courier_id = d.courier_id
    WHERE d.delivery_status = 'Completed'
    GROUP BY c.courier_id, c.courier_name;
END //

DELIMITER ;

CALL GetCourierPerformance1();

EXPLAIN
SELECT
    c.courier_name,
    COUNT(d.delivery_id) AS total_completed_deliveries,
    AVG(TIMESTAMPDIFF(MINUTE,
        d.pickup_time,
        d.delivery_time))
FROM Couriers c
JOIN Deliveries d
ON c.courier_id = d.courier_id
WHERE d.delivery_status = 'Completed'
GROUP BY c.courier_name;

CREATE INDEX idx_deliveries_courier_status
ON Deliveries(courier_id, delivery_status);

EXPLAIN
SELECT
    c.courier_name,
    COUNT(d.delivery_id) AS total_completed_deliveries,
    AVG(TIMESTAMPDIFF(MINUTE,
        d.pickup_time,
        d.delivery_time))
FROM Couriers c
JOIN Deliveries d
ON c.courier_id = d.courier_id
WHERE d.delivery_status = 'Completed'
GROUP BY c.courier_name;


#Query - 1 AFTER OPTIMIZATION: Courier Performance Query (JOIN + GROUP BY)
DELIMITER //

CREATE PROCEDURE GetCourierPerformance()
BEGIN
    SELECT
        c.courier_id,
        c.courier_name,
        COUNT(d.delivery_id) AS total_completed_deliveries,
        AVG(TIMESTAMPDIFF(MINUTE, d.pickup_time, d.delivery_time)) AS avg_delivery_minutes
    FROM Couriers c
    JOIN Deliveries d
        ON c.courier_id = d.courier_id
    WHERE d.delivery_status = 'Completed'
    GROUP BY c.courier_id, c.courier_name
    ORDER BY total_completed_deliveries DESC, avg_delivery_minutes ASC;
END //

DELIMITER ;

CALL GetCourierPerformance();


EXPLAIN
SELECT
    c.courier_id,
    c.courier_name,
    COUNT(d.delivery_id) AS total_completed_deliveries,
    AVG(TIMESTAMPDIFF(MINUTE, d.pickup_time, d.delivery_time)) AS avg_delivery_minutes
FROM Deliveries d
JOIN Couriers c
    ON d.courier_id = c.courier_id
WHERE d.delivery_status = 'Completed'
GROUP BY c.courier_id, c.courier_name
ORDER BY avg_delivery_minutes ASC;



#Query - 2: Courier Performance Query (CASE)

DELIMITER //
CREATE PROCEDURE GetCustomerClassification()
BEGIN
    SELECT
        c.customer_id,
        c.full_name,
        SUM(o.total_amount) AS total_spending,
        CASE
            WHEN SUM(o.total_amount) >= 50 THEN 'High Value'
            WHEN SUM(o.total_amount) >= 40 THEN 'Medium Value'
            ELSE 'Low Value'
        END AS customer_category
    FROM Customers c
    JOIN Orders o
        ON c.customer_id = o.customer_id
    GROUP BY c.customer_id, c.full_name
    ORDER BY total_spending DESC;
END //
DELIMITER ;

CALL GetCustomerClassification();


#Query - 3: Daily Performance Revenues (WINDOW)
DELIMITER //

CREATE PROCEDURE GetRestaurantRevenueRanking()
BEGIN
    SELECT
        r.restaurant_id,
        r.restaurant_name,
        SUM(o.total_amount) AS total_order_value,
        RANK() OVER (
            ORDER BY SUM(o.total_amount) DESC
        ) AS restaurant_rank
    FROM Restaurants r
    JOIN Orders o
        ON r.restaurant_id = o.restaurant_id
    GROUP BY r.restaurant_id, r.restaurant_name;
END //

DELIMITER ;

CALL GetRestaurantRevenueRanking();                     