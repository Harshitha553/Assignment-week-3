create database superstore_db;
use superstore_db;
select * from `sample-superstore` limit 10;

-- create customers table
create table customers(customer_id varchar(50) primary key,customer_name varchar(100));
describe `sample-superstore`;
insert into customers(customer_id,customer_name) select distinct `Customer ID`,`Customer Name` from `sample-superstore`;

-- create products table
create table products(product_id varchar(50) primary key,product_name varchar(250),category varchar(100));
INSERT INTO products(product_id, product_name, category) SELECT `Product ID`, MIN(`Product Name`),MIN(`Category`) FROM `sample-superstore` GROUP BY `Product ID`;

-- create orders table
create table orders(order_id varchar(50),order_date DATE,customer_id VARCHAR(50),product_id VARCHAR(50),sales decimal(10,2),quantity int,profit decimal(10,2));
insert into orders(order_id,order_date,customer_id,product_id,sales,quantity,profit)select `Order ID`,str_to_date(`Order Date`,'%m/%d/%Y'),`Customer ID`,`Product ID`,`Sales`,`Quantity`,`Profit` from `sample-superstore`;
select * from orders where sales>(select avg(sales) from orders);

-- A.Subqueries
-- 1. Customers with Above Average sales
select * from orders where sales>(select avg(sales) from orders);
-- 2. Highest order Value per Cuatomer
select * from orders o where sales=(select max(sales) from orders where customer_id=o.customer_id);

-- B.CTEs
-- 1. Total Sales per Customer
with customer_sales as ( select customer_id,sum(sales) as total_sales from orders group by customer_id) select * from customer_sales;
-- 2. Customers Above Average Total Sales
with customer_sales as (select customer_id,sum(sales) as total_sales from orders group by customer_id)select * from customer_sales where total_sales>(select avg(total_sales) from customer_sales);

-- C.Window Functions
-- 1. Row Number based on Sales
select customer_id,sales,row_number() over(order by sales desc) as row_num from orders;
-- 2. Rank order by sales
select customer_id,sales,RANK() OVER ( order by sales desc) as sales_rank from orders;
-- 3. Dense Rank Orders
select customer_id,sales,DENSE_RANK() OVER ( order by sales desc) as dense_rnk from orders;

-- D. Join + CTE + Window Function
with customer_sales as(select customer_id,sum(sales) as total_sales from orders group by customer_id)select c.customer_name,cs.total_sales,RANK() OVER ( order by cs.total_sales desc) as sales_rank from customer_sales cs join customers c on cs.customer_id=c.customer_id;

-- Business Queries
-- 1. Top 10 customers
with customer_sales as(select customer_id,sum(sales) as total_sales from orders group by customer_id) select customer_id,total_sales from customer_sales order by total_sales desc limit 10;
-- 2. Lowest 10 customers
with customer_sales as(select customer_id,sum(sales) as total_sales from orders group by customer_id) select customer_id,total_sales from customer_sales order by total_sales asc limit 10;
-- 3. Single order customers
select customer_id,count(order_id) as total_orders from orders group by customer_id having count(order_id)=1;
-- 4. Customers above average sales
with customer_sales as(select customer_id,sum(sales) as total_sales from orders group by customer_id) select * from customer_sales where total_sales>(select avg(total_sales) from customer_sales);