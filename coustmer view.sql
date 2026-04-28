create TABLE Customers (​
    customer_id INT PRIMARY KEY,​
    name VARCHAR(100),​
    city VARCHAR(100)​
);
INSERT INTO Customers VALUES​
(1, 'Amit', 'Bangalore'),​
(2, 'Neha', 'Delhi'),​
(3, 'Rahul', 'Mumbai'),​
(4, 'Sneha', 'Chennai'); 
CREATE TABLE Orders (​
    order_id INT PRIMARY KEY,​
    customer_id INT,​
    order_date DATE,​
    total_amount DECIMAL(10,2),​
    FOREIGN KEY (customer_id) REFERENCES Customers(customer_id)​
); 
INSERT INTO Orders VALUES​
(101, 1, '2024-01-10', 5000),​
(102, 1, '2024-02-15', 7000),​
(103, 2, '2024-03-05', 3000),​
(104, 3, '2024-03-20', 2000); 
CREATE TABLE Categories (​
    category_id INT PRIMARY KEY,​
    category_name VARCHAR(100)​
);
INSERT INTO Categories VALUES​
(1, 'Electronics'),​
(2, 'Clothing'),​
(3, 'Books'); 
CREATE TABLE Products (​
    product_id INT PRIMARY KEY,​
    product_name VARCHAR(100),​
    category_id INT,​
    FOREIGN KEY (category_id) REFERENCES Categories(category_id)​
);
INSERT INTO Products VALUES​
(1, 'Laptop', 1),​
(2, 'Mobile', 1),​
(3, 'T-Shirt', 2),​
(4, 'Jeans', 2),​
(5, 'Novel', 3); 
CREATE TABLE OrderItems (​
    order_item_id INT PRIMARY KEY,​
    order_id INT,​
    product_id INT,​
    quantity INT,​
    price DECIMAL(10,2),​
    FOREIGN KEY (order_id) REFERENCES Orders(order_id),​
    FOREIGN KEY (product_id) REFERENCES Products(product_id)​
); 
INSERT INTO OrderItems VALUES​
(1, 101, 1, 1, 5000),​
(2, 102, 2, 2, 3500),​
(3, 103, 3, 3, 1000),​
(4, 104, 5, 2, 1000);   
select *from customers
select *from orders
select *from categories
select *from products
select *from orderitems
select *from vw_customer_summary


CREATE VIEW vw_customer_summary AS
SELECT 
    c.customer_id,
    c.name,
    c.city,

    -- Order Stats
    ISNULL((
        SELECT COUNT(*)
        FROM Orders o
        WHERE o.customer_id = c.customer_id
    ), 0) AS total_orders,

    ISNULL((
        SELECT SUM(oi.quantity * oi.price)
        FROM Orders o
        JOIN OrderItems oi ON o.order_id = oi.order_id
        WHERE o.customer_id = c.customer_id
    ), 0) AS total_revenue,

    ISNULL((
        SELECT AVG(order_total)
        FROM (
            SELECT 
                o.order_id,
                SUM(oi.quantity * oi.price) AS order_total
            FROM Orders o
            JOIN OrderItems oi ON o.order_id = oi.order_id
            WHERE o.customer_id = c.customer_id
            GROUP BY o.order_id
        ) t
    ), 0) AS avg_order_value,

    -- Product Stats
    ISNULL((
        SELECT SUM(oi.quantity)
        FROM Orders o
        JOIN OrderItems oi ON o.order_id = oi.order_id
        WHERE o.customer_id = c.customer_id
    ), 0) AS total_items_purchased,

    -- Most Purchased Category
    (
        SELECT TOP 1 c2.category_name
        FROM Orders o
        JOIN OrderItems oi ON o.order_id = oi.order_id
        JOIN Products p ON oi.product_id = p.product_id
        JOIN Categories c2 ON p.category_id = c2.category_id
        WHERE o.customer_id = c.customer_id
        GROUP BY c2.category_name
        ORDER BY SUM(oi.quantity) DESC
    ) AS most_purchased_category

FROM Customers c;

