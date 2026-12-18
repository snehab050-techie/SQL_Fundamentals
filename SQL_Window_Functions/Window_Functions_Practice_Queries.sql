
CREATE DATABASE WINDOW_FUNCTIONS;

USE WINDOW_FUNCTIONS;

SHOW TABLES;

-- CUSTOMER TABLE

CREATE TABLE customer(
	customer_id INT,
    customer_name VARCHAR(50),
    city VARCHAR(50)
);

DESC customer;

INSERT INTO CUSTOMER
VALUES
(101,'Asha','Bengaluru'),
(102,'Ravi','Mysuru'),
(103,'Priya','Bengaluru'),
(104,'Kiran','Chennai'),
(105,'Neha','Bengaluru'),
(106,'Aman','Mysuru');

-- SALES TABLE

CREATE TABLE sales(
	sale_id INT,
    salesperson VARCHAR(50),
    region VARCHAR(50),
    sale_amount INT
);

INSERT INTO sales
VALUES
(1,'Anu','South', 5000),
(2,'Ravi','South',8000),
(3,'Maya','South',8000),
(4,'John','North',4000),
(5,'Priya','North',7000),
(6,'Kiran','North',6000);

SELECT * from SALES;

#1. Write an SQL query to rank salespeople within each region based on 
# their sale amount, from highest to lowest.

# Requirements

#Show salesperson, region, sale_amount, and the rank.
#The highest sale should receive rank 1.
#Salespeople with the same sale amount should receive the same rank.
#The next rank should skip a number after a tie.

SELECT salesperson,region,sale_amount,
	   RANK() 
       OVER(PARTITION BY region ORDER BY sale_amount DESC) as sale_rank 
FROM sales;

CREATE TABLE ORDERS(
	order_id INT,
    customer_id INT,
    order_date DATE,
    amount INT
);

INSERT INTO orders 
(order_id, customer_id, order_date, amount) 
VALUES 
(101, 'C1', '2026-01-10', 500),
(102, 'C2', '2026-02-15', 800),
(103, 'C3', '2026-01-20', 300),
(104, 'C4', '2026-03-05', 600),
(105, 'C5', '2026-02-01', 450),
(106, 'C6', '2026-03-12', 900);

ALTER TABLE ORDERS
MODIFY COLUMN customer_id VARCHAR(10);

SELECT * FROM orders;

#2. Write a SQL query that returns only the latest order for each customer, showing:
#- order_id
#- customer_id
#- order_date
#- amount
#If a customer has multiple orders, only their most recent order should appear.

SELECT order_id, customer_id, order_date, amount,
	   ROW_NUMBER() OVER(PARTITION BY customer_id ORDER BY ORDER_DATE DESC) AS cust_ord
FROM orders;

# to fetch only the latest order for each customer

WITH result
AS
(SELECT *,
		ROW_NUMBER() OVER(PARTITION BY customer_id ORDER BY order_date DESC) AS latest_order
FROM orders)
SELECT *
FROM result
WHERE latest_order = 1;

#Write a query to find the "Top N per Group" (e.g., Top 2 highest-paid employees per department).

#Top 2 highest-paid employees per department

WITH result
AS
(SELECT *,
		DENSE_RANK() OVER(PARTITION BY dept_id ORDER BY salary DESC) sal_rank_dept
FROM employees)
SELECT *
FROM result
WHERE sal_rabk_dept <= 2;

-- Without CTE

SELECT*
FROM (SELECT *,
		DENSE_RANK() OVER(PARTITION BY dept_id ORDER BY salary DESC) AS dept_sal_rank
FROM employee) AS res
WHERE dept_sal_rank <=2;

-- Products Table
CREATE TABLE products (
    product_id INT PRIMARY KEY,
    product_name VARCHAR(50),
    category VARCHAR(50),
    price DECIMAL(10, 2)
);

USE window_functions;

INSERT INTO products (product_id, product_name, category, price)
VALUES
    (1, 'Mouse', 'Electronics', 500),
    (2, 'Keyboard', 'Electronics', 1200),
    (3, 'Monitor', 'Electronics', 8000),
    (4, 'Shirt', 'Clothing', 700),
    (5, 'Jeans', 'Clothing', 1500),
    (6, 'Jacket', 'Clothing', 1500);
    
#1. Write a query displaying product_name, category, price, and row_num.
#- Number products separately within each category.
#- Sort by price from lowest to highest.
#- Keep all six product rows.

SELECT * FROM products;

SELECT product_name, category, price,
	   ROW_NUMBER() OVER(PARTITION BY category ORDER BY price) AS prod_row_num
FROM products;

#2. Write a query that displays product_name, category, price, and price_rank.

#Requirements:
#- Rank products within each category.
#- Highest price gets rank 1.
#- Products with the same price must share the same rank.
#- After a tie, the next rank must skip a number.

SELECT product_name, category, price,
	   RANK() OVER(PARTITION BY category ORDER BY price DESC) AS price_rank
FROM products;

#3. Write a query displaying product_name, category, price, and price_rank, with these requirements:
#- Rank products separately within each category.
#- Highest price gets rank 1.
#- Products with the same price share a rank.
#- The next rank after a tie must not skip a number.

SELECT product_name, category, price,
	   DENSE_RANK() OVER(PARTITION BY category ORDER BY price DESC) AS price_rank
FROM products;

#4. Find the most expensive product in each category

#Task: Write a SQL query that returns only the most expensive product or products 
#in each category.

#Display:
#- product_name
#- category
#- price

#Important: if multiple products tie for the highest price in a category, 
#return all tied products.

WITH hpc AS
(SELECT product_name, category, price,
	   DENSE_RANK() OVER(PARTITION BY category ORDER BY price DESC) AS price_rank
FROM products)
SELECT product_name, category, price
FROM hpc
WHERE hpc.price_rank = 1;

#5. Find the second-highest distinct price

#Task: Write a SQL query to find the second-highest distinct price in each category, 
#returning every product that has that price.

#Display product_name, category, and price.

#For example, in Clothing, the distinct prices are 1500 and 700. 
#The second-highest distinct price is 700.

#Important: Rank distinct price levels, not individual products. 
#If multiple products share the second-highest price, return all of them.

WITH prod_rank
AS
(SELECT product_name, category, price,
	    DENSE_RANK() OVER(PARTITION BY category ORDER BY price DESC) as price_rank 
FROM products)
SELECT product_name, category, price
FROM prod_rank
WHERE price_rank = 2;

#6. Find the top 2 distinct price levels in each category and 
#return every product belonging to those price levels.

#For example, in Clothing, return Jeans, Jacket, and Shirt.
WITH prod_rank
AS
(SELECT product_name, category, price,
		DENSE_RANK() OVER(PARTITION BY category ORDER BY price DESC) AS price_rank
FROM products)
SELECT product_name, category, price
FROM prod_rank
WHERE price_rank <=2;

#7. Find the most expensive product in each category, 
#but return exactly one product per category, 
#even when multiple products have the same price.
WITH prod_rank
AS
(SELECT product_name, category, price,
       ROW_NUMBER() OVER(PARTITION BY category ORDER BY price DESC, product_id) AS price_rank
FROM products)
SELECT product_name, category, price
FROM prod_rank
WHERE price_rank = 1;

#start from -- > 

#8. Find the difference between a row and a group
#Using the same products table, find the second most expensive product in each category, 
#returning exactly one product per category. If two products tie on price, choose the one with the smaller product_id.

WITH prod_rank
AS
(
SELECT product_id, product_name, category, price,
	   ROW_NUMBER() OVER(PARTITION BY category ORDER BY price DESC, product_id ASC) AS prod_num
FROM products)
SELECT product_id, product_name, category, price
FROM prod_rank
WHERE prod_num = 2;

-- LAG() - helps compare a row with the previous row without joining a table to itself.

#9. Using the existing products table, write a query that displays:
#- product_name
#- category
#- price
#- previous_price — the price of the previous product in the same category

# LAG(price) can access the previous row's price.

SELECT product_name, category, price,
	   LAG(price) OVER(PARTITION BY category ORDER BY price ASC) AS previous_price
FROM products;

-- 10. Using the same products table, display:
-- - product_name
-- - category
-- - price
-- - previous_price
-- - price_difference — current price minus previous price - for each category
-- Your task: Write the complete query.
SELECT product_name, category, price,
       LAG(price) OVER(PARTITION BY category ORDER BY price ASC, product_id ASC) AS previous_price,
       (price - LAG(price) OVER(PARTITION BY category ORDER BY price ASC, product_id ASC)) AS price_difference
FROM products;

-- LEAD() - helps compare a row with the next row without joining a table to itself.

-- 11. Using the same products table, write a query to display:
-- - product_name
-- - category
-- - price
-- - next_price — the next product's price within the same category, ordered from cheapest to most expensive.
SELECT product_name, category, price,
       LEAD(price) OVER(PARTITION BY category ORDER BY price ASC, product_id ASC) AS next_price 
FROM products;

-- 12. calculate the running total of each product within category
SELECT *,
		SUM(price) OVER(partition by category ORDER BY product_id) AS running_total
FROM products;

-- 13. FIRST_VALUE()

-- Using the existing products table, write a query displaying:
-- - product_name
-- - category
-- - price
-- - cheapest_price — the cheapest price in that product's category, repeated on every row.

SELECT *,
	   FIRST_VALUE(price) OVER(PARTITION BY category ORDER BY price ASC, product_id ASC) AS cheapest_price
FROM products;

-- 14. Using the same products table, display all the columns plus most_expensive_price, 
-- showing the most expensive price in each category on every row.

SELECT *,
		LAST_VALUE(price) OVER(
        PARTITION BY category 
        ORDER BY price ASC, product_id ASC
        ROWS BETWEEN UNBOUNDED PRECEDING AND UNBOUNDED FOLLOWING) AS most_expensive_price 
FROM products;

-- simple alternative using first_value() function

SELECT *,
	  FIRST_VALUE(price) OVER(PARTITION BY category ORDER BY price DESC) AS most_exp_prd
FROM products;

-- Other important questions

USE practice_joins;

SHOW tables;

SELECT * FROM employees;

-- 1) Rank employees by salary within each department.
SELECT name, salary, department_id,
       DENSE_RANK() OVER(PARTITION BY department_id ORDER BY salary DESC) AS sal_rank
FROM employees;

-- 2) Find the second-highest distinct salary within each category
-- using ROW_NUMBER() as to fetch only distinct salary
WITH result
AS
(SELECT name, salary, department_id,
	   ROW_NUMBER() OVER(PARTITION BY department_id ORDER BY salary DESC, employee_id ASC) AS sal_rank
FROM employees)
SELECT *
FROM result
WHERE sal_rank = 2;

-- 3) Find the highest-paid employee in each department.
WITH result
AS
(SELECT name, salary, city, department_id,
	   DENSE_RANK() OVER(PARTITION BY department_id ORDER BY salary DESC) AS sal_rank
FROM employees)
SELECT *
FROM result
WHERE sal_rank = 1;

-- 4) Find the top 3 employees by salary in each department

WITH result
AS
(SELECT name, salary,department_id,
		DENSE_RANK() OVER(PARTITION BY department_id ORDER BY salary DESC) AS sal_rank
FROM employees)
SELECT *
FROM result
WHERE sal_rank <= 3;

-- 5) Find the second-highest salary in each department, including ties.
WITH result
AS
(SELECT name, salary, department_id,
	   DENSE_RANK() OVER(PARTITION BY department_id ORDER BY salary DESC) AS sal_rank 
FROM employees)
SELECT *
FROM result
WHERE sal_rank = 2;

-- 6) Find the latest order or record for each customer.

USE window_functions;

SHOW TABLES;

SELECT * FROM ORDERS;

WITH result
AS
(SELECT order_id, customer_id, order_date,
		ROW_NUMBER() OVER(PARTITION BY customer_id ORDER BY order_date DESC) AS ord_num
FROM orders)
SELECT order_id, customer_id, order_date, ord_num
FROM result
WHERE ord_num = 1;

-- 7) Remove duplicate records while keeping the latest one.

USE practice_sql;

SHOW TABLES;

SELECT * FROM cars;

INSERT INTO cars
VALUES(104,'slavia','yellow','skoda');

DELETE FROM cars
WHERE model_id IN
(SELECT model_id
FROM(SELECT *,
		ROW_NUMBER() OVER(PARTITION BY model_name, brand ORDER BY model_id ASC) AS dupli_rec 
FROM cars) AS result
WHERE dupli_rec >= 2);

-- Find duplicate rows using ROW_NUMBER()

USE practice_sql;

SHOW tables;

SELECT * from employees;

INSERT INTO employees
VALUES(114,'Sneha','HR',89000,'agd',7,2025);

WITH result
AS
(SELECT *,
	   ROW_NUMBER() OVER(PARTITION BY name, salary ORDER BY employee_id ASC) AS row_num
FROM employees)
SELECT employee_id, name, department, salary, row_num
FROM result
WHERE row_num >= 2;

-- Calculate a running total using SUM() OVER()

USE window_functions;
SELECT * FROM products;

SELECT *,
		SUM(price) OVER(ORDER BY product_id ASC) AS running_total
FROM products;

-- within each category

SELECT *,
		SUM(price) OVER(PARTITION BY category ORDER BY product_id) AS running_total
FROM products;

-- Find department-wise total and average salary without losing employee rows.
USE practice_sql;
SELECT * FROM employees;

SELECT name, department, salary, city,
	   SUM(salary) OVER(PARTITION BY department) AS dept_total_sal,
       AVG(salary) OVER(PARTITION BY department) AS dept_avg_sal
FROM employees;

-- Use LAG() to compare an employee's salary with their previous month's salary.
USE practice_sql;
SHOW TABLES;
SELECT * FROM employees;
SELECT *,
	   LAG(salary) OVER(PARTITION BY employee_id ORDER BY employee_id ASC) AS prev_mon_sal
FROM employees;

-- Use LEAD() to find the next order date for each customer.

USE window_functions;
SELECT * FROM orders;

SELECT *,
		LEAD(order_date) OVER(PARTITION BY customer_id ORDER BY ORDER_ID ASC) AS next_order_date
FROM orders;

SELECT *,
		LAG(order_date) OVER(PARTITION BY customer_id ORDER BY order_id ASC) AS prev_order_date
FROM orders;

-- Calculate the difference between consecutive transactions.

-- Find employees earning more than their department's average salary.
SELECT *
FROM employees AS e
WHERE e.salary >
(SELECT AVG(salary)
FROM employees
WHERE department = e.department);

-- using window functions - employees earning more than their own department avg salary
WITH result
AS
(SELECT *,
	   AVG(salary) OVER(PARTITION BY department) AS dept_avg_sal
FROM employees)
SELECT *
FROM result
WHERE salary > dept_avg_sal;

-- Find each department's highest and lowest salary alongside every employee.
SELECT *,
		MAX(salary) OVER(PARTITION BY department) AS max_sal,
        MIN(salary) OVER(PARTITION BY department) AS min_sal
FROM employees;

-- Calculate a cumulative total or a moving average.

-- Calculating the cumulative total (running total) for each product

SELECT *,
	   SUM(price) OVER(ORDER BY product_id) AS cumulative_total
FROM products;

-- Calculating the cumulative total (running total) for each product within thier own category

SELECT *,
		SUM(price) OVER(PARTITION BY category ORDER BY product_id) AS running_total
FROM products;

-- Explain why a window-function result usually needs a CTE or subquery before filtering.
Window functions are calculated after the WHERE clause is executed, so we cannot directly filter their results using WHERE. 
We use a CTE or subquery to calculate the window function first and then filter the result in the outer query.

Example:
	
WITH ranked AS (
    SELECT emp_name, salary,
           RANK() OVER (ORDER BY salary DESC) AS rnk
    FROM employees
)
SELECT *
FROM ranked
WHERE rnk = 1;

Here, the CTE calculates the rank first, and the outer query filters employees with rank 1.

-- Explain window frames and why LAST_VALUE() can produce unexpected results.

A window frame defines which rows are considered within a window function for the current row. 
By default, LAST_VALUE() may return the current row's value or the last value within the default frame, rather than the last value of the entire partition, which can be unexpected.

To get the actual last value of the entire partition, we explicitly define the window frame using "ROWS BETWEEN UNBOUNDED PRECEDING AND UNBOUNDED FOLLOWING".

Example:
	
SELECT emp_name, salary,
       LAST_VALUE(salary) OVER (
           ORDER BY salary
           ROWS BETWEEN UNBOUNDED PRECEDING AND UNBOUNDED FOLLOWING
       ) AS last_salary
FROM employees;

This ensures the window frame includes all rows, so LAST_VALUE() returns the actual last salary in the window.

-- Find employees who earn more than their own dept avg salary without using corelated subquery - use window function

WITH result
AS
(SELECT *,
		AVG(salary) OVER(PARTITION BY department) AS dept_avg_sal
FROM employees)
SELECT *
FROM result
WHERE salary > dept_avg_sal;
