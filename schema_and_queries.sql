-- ==========================================
-- E-Commerce Sales & Inventory Database (ANSI SQL)
-- ==========================================

-- 1. Normalized Schema Design (DDL)
CREATE TABLE Customers (
    customer_id INT PRIMARY KEY,
    full_name VARCHAR(100) NOT NULL,
    email VARCHAR(120) UNIQUE NOT NULL,
    city VARCHAR(60),
    created_at DATE DEFAULT CURRENT_DATE
);

CREATE TABLE Products (
    product_id INT PRIMARY KEY,
    product_name VARCHAR(120) NOT NULL,
    category VARCHAR(60) NOT NULL,
    unit_price DECIMAL(10, 2) NOT NULL CHECK (unit_price > 0),
    stock_qty INT NOT NULL CHECK (stock_qty >= 0)
);

CREATE TABLE Orders (
    order_id INT PRIMARY KEY,
    customer_id INT NOT NULL,
    order_date DATE NOT NULL,
    status VARCHAR(30) DEFAULT 'Completed',
    FOREIGN KEY (customer_id) REFERENCES Customers(customer_id)
);

CREATE TABLE Order_Items (
    item_id INT PRIMARY KEY,
    order_id INT NOT NULL,
    product_id INT NOT NULL,
    quantity INT NOT NULL CHECK (quantity > 0),
    FOREIGN KEY (order_id) REFERENCES Orders(order_id),
    FOREIGN KEY (product_id) REFERENCES Products(product_id)
);

-- 2. Sample Data Population (DML)
INSERT INTO Customers VALUES
(1, 'Aarav Sharma', 'aarav@example.com', 'Bengaluru', '2026-01-15'),
(2, 'Priya Verma', 'priya@example.com', 'Pune', '2026-02-10'),
(3, 'Rohan Mehta', 'rohan@example.com', 'Delhi', '2026-03-05');

INSERT INTO Products VALUES
(101, 'Wireless Mechanical Keyboard', 'Electronics', 4500.00, 25),
(102, 'USB-C Docking Station', 'Accessories', 3200.00, 15),
(103, 'Ergonomic Laptop Stand', 'Accessories', 1800.00, 40),
(104, '27-inch IPS Monitor', 'Electronics', 18500.00, 10);

INSERT INTO Orders VALUES
(1001, 1, '2026-04-02', 'Completed'),
(1002, 2, '2026-04-05', 'Completed'),
(1003, 1, '2026-04-12', 'Completed');

INSERT INTO Order_Items VALUES
(1, 1001, 101, 1),
(2, 1001, 103, 2),
(3, 1002, 104, 1),
(4, 1003, 102, 1);

-- 3. Analytical & Reporting Queries (Joins, Aggregations, CTEs, Window Functions)

-- A. Total Revenue & Order Count per Customer (INNER JOIN + GROUP BY)
SELECT 
    c.customer_id,
    c.full_name,
    c.city,
    COUNT(DISTINCT o.order_id) AS total_orders,
    SUM(oi.quantity * p.unit_price) AS total_spent
FROM Customers c
INNER JOIN Orders o ON c.customer_id = o.customer_id
INNER JOIN Order_Items oi ON o.order_id = oi.order_id
INNER JOIN Products p ON oi.product_id = p.product_id
WHERE o.status = 'Completed'
GROUP BY c.customer_id, c.full_name, c.city
ORDER BY total_spent DESC;

-- B. Top-Selling Products Ranked Within Each Category (CTE + Window Function)
WITH CategorySales AS (
    SELECT 
        p.category,
        p.product_name,
        SUM(oi.quantity) AS units_sold,
        SUM(oi.quantity * p.unit_price) AS revenue
    FROM Products p
    LEFT JOIN Order_Items oi ON p.product_id = oi.product_id
    GROUP BY p.category, p.product_name
)
SELECT 
    category,
    product_name,
    COALESCE(units_sold, 0) AS units_sold,
    COALESCE(revenue, 0.00) AS revenue,
    RANK() OVER (PARTITION BY category ORDER BY COALESCE(revenue, 0) DESC) AS category_rank
FROM CategorySales;

-- C. High-Value Customers Above Average Order Spend (Subquery + HAVING)
SELECT 
    c.full_name,
    SUM(oi.quantity * p.unit_price) AS customer_revenue
FROM Customers c
JOIN Orders o ON c.customer_id = o.customer_id
JOIN Order_Items oi ON o.order_id = oi.order_id
JOIN Products p ON oi.product_id = p.product_id
GROUP BY c.customer_id, c.full_name
HAVING SUM(oi.quantity * p.unit_price) > (
    SELECT AVG(order_total)
    FROM (
        SELECT SUM(oi2.quantity * p2.unit_price) AS order_total
        FROM Order_Items oi2
        JOIN Products p2 ON oi2.product_id = p2.product_id
        GROUP BY oi2.order_id
    ) sub
);
