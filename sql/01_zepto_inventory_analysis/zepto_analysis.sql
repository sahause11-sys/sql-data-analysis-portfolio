CREATE DATABASE logistics;
USE logistics;
SET SQL_SAFE_UPDATES = 0 ;
-- Table
SELECT * FROM zepto;

-- Changing the Coloumn name 
ALTER TABLE zepto CHANGE ï»¿Category Category VARCHAR(120) FIRST;
-- Adding sku_id
ALTER TABLE zepto ADD  sku_id INT AUTO_INCREMENT PRIMARY KEY FIRST;

-- // Data Exploration

-- Write a SQL query to count the total number of records in the zepto table.
SELECT COUNT(*) FROM zepto;
-- Write a SQL query to view a sample of 10 rows from the dataset to understand its structure and content.
SELECT * FROM zepto LIMIT 10;
-- Write a SQL query to check for null values across all columns in the dataset.
SELECT * FROM zepto WHERE sku_id IS NULL OR Category IS NULL OR name  IS NULL OR mrp IS NULL OR discountPercent IS NULL OR availableQuantity IS NULL OR discountedSellingPrice IS  NULL OR weightInGms IS NULL OR outOfStock IS NULL OR quantity  IS NULL;
-- Write a SQL query to count all distinct product categories available in the dataset.
SELECT COUNT(DISTINCT Category) AS new FROM zepto  ;
-- Write a SQL query to identify all distinct product categories available in the dataset.
SELECT DISTINCT Category FROM zepto;
-- Write a SQL query to list all distinct product categories along with a sequential row number (s_no).
SELECT  ROW_NUMBER() OVER(ORDER BY Category) AS s_no , Category    FROM zepto GROUP BY Category;
-- Write a SQL query to compare in-stock vs out-of-stock product counts.
SELECT COUNT(sku_id) AS total_count , COUNT(CASE WHEN outOfStock != 'False' THEN 1 END ) AS count_outOfStock , (COUNT(sku_id) -COUNT(CASE WHEN outOfStock != 'False' THEN 1 END )  ) AS count_inStock  FROM zepto;  
-- OR 
SELECT outOfStock , COUNT(sku_id ) AS total FROM zepto GROUP BY outOfStock;
-- Write a SQL query to detect products present multiple times in the dataset (representing different SKUs for the same product name) along with their total occurrence count.
select  name , COUNT(sku_id) AS m_count FROM zepto GROUP BY name HAVING m_count > 1 ORDER BY m_count DESC;
--  Write SQL query to find the minimum and maximum MRP available in the dataset.
SELECT MAX(mrp) AS max_mrp , MIN(mrp) AS min_mrp From zepto;
-- Write a SQL query to list the total number of products available under each category (product_count), ordered from highest to lowest.
SELECT category , COUNT(name ) AS product_count FROM zepto GROUP BY category ORDER BY product_count DESC;
-- Write a SQL query to find all distinct discount percentages (discountPercent) offered across products, sorted in ascending order.
SELECT DISTINCT discountPercent  FROM zepto  ORDER BY discountPercent ASC;

-- // Data Cleaning
-- Write a SQL query to check how many records have invalid prices (mrp = 0 OR discountedSellingPrice = 0), and then delete those invalid records from the zepto table.
SELECT * FROM zepto WHERE discountedSellingPrice = 0 OR mrp = 0;
DELETE FROM zepto WHERE mrp =0 OR discountedSellingPrice  = 0;
-- Converted mrp and discountedSellingPrice from paise to rupees for consistency and readability
UPDATE zepto SET mrp = mrp / 100.00 , discountedSellingPrice = discountedSellingPrice / 100.00 ;
-- Write a SQL query to check if there are any missing (NULL) values in the Category or name columns.
SELECT * FROM zepto WHERE category IS NULL OR name IS NULL;
-- Write a SQL query to select all unique category names converted to uppercase to check for casing inconsistencies.
SELECT DISTINCT UPPER(category) FROM zepto;
UPDATE zepto SET category = UPPER(category) ; 
SELECT DISTINCT category FROM zepto;
-- Write an UPDATE query to trim any leading or trailing extra spaces from the name column using standard SQL text functions.
SELECT name , TRIM(name) FROM zepto ;
UPDATE zepto SET name = TRIM(name) ;
SELECT DISTINCT name FROM zepto;

-- // Product & Pricing Analytics
-- Write a SQL query to find the top 5 most expensive products based on their original price
select name , category , mrp from zepto ORDER BY mrp DESC LIMIT 5;
--  Write a SQL query to calculate the average discount percentage across the entire zepto dataset, as well as the total savings amount (difference between total MRP and total discounted selling price) for all available products (outOfStock = 'FALSE').
select name ,Category, AVG(discountPercent) AS avg_discountpercent , (SUM(mrp - discountedSellingPrice) ) as diff from zepto WHERE outOfStock = 'FALSE' GROUP BY name , Category  ;
-- Write a SQL query to find the minimum, maximum, and average original price (mrp) across each category.
select Category , min(mrp) , max(mrp),avg(mrp) from zepto group by Category ; 
-- OR
select DISTINCT Category , min(mrp) OVER(PARTITION BY Category) , max(mrp)  OVER(PARTITION BY Category) , avg(mrp)  OVER(PARTITION BY Category) from zepto;
  -- Write a SQL query to list all products where the discountedSellingPrice is lower than ₹50, but the original mrp is greater than ₹100. 
  select DISTINCT name , Category  from zepto where discountedSellingPrice < 50 AND mrp > 100 group by  name , Category ; 
  -- Write a SQL query to calculate the total available inventory quantity (availableQuantity) for each category. Sort the results so the category with the highest total quantity comes first.
  SELECT  Category , SUM(availableQuantity) AS total_sum  from zepto GROUP BY Category ORDER BY total_sum DESC;
--  Write a SQL query to find all products that are out of stock  along with their name, Category, and mrp. Sort them by mrp from highest to lowest.
SELECT name , Category , mrp from zepto WHERE outOfStock = 'True' GROUP BY name , Category , mrp  ORDER BY mrp DESC;
-- Write a SQL query to find all products where the effective discount amount ( mrp - discountedSellingPrice) is greater than ₹100.
select name, Category, mrp, discountedSellingPrice , (mrp - discountedSellingPrice) AS effective_discount_amount from zepto group by name , category ,  mrp, discountedSellingPrice   having effective_discount_amount > 100 order by effective_discount_amount desc ;

-- // Business Insights
-- Top 10 best-value products based on discount percentage)
select name , Category, discountPercent from zepto order by discountPercent DESC LIMIT 10;
-- Write a SQL query to identify high-MRP products (MRP > ₹500) that are currently out of stock (outOfStock = 'TRUE').
select name , Category , mrp from zepto where mrp > 500 AND outOfStock = 'TRUE' GROUP BY  name , Category , mrp ORDER BY mrp DESC; 
-- Write a SQL query to estimate the potential revenue for each product category.
select Category , SUM( discountedSellingPrice * availableQuantity) AS t_revenue from zepto group by Category ORDER BY t_revenue DESC;
-- Write a SQL query to filter expensive products (MRP > ₹500) that have a minimal discount (discountPercent < 10).
select  name , Category , mrp , discountPercent from zepto WHERE mrp > 500 and discountPercent < 10 GROUP BY name , Category , mrp , discountPercent ORDER BY mrp DESC ;
-- Write a SQL query to rank the top 5 categories offering the highest average discount percentage.
select Category , ROUND(AVG(discountPercent),2) as avg_dis_per from zepto group by Category ORDER BY avg_dis_per DESC LIMIT 5 ;
-- OR 
 WITH new AS (select DISTINCT Category , AVG(discountPercent) OVER (PARTITION BY Category) AS avg_new from zepto ) , new_1 AS (SELECT DISTINCT Category ,avg_new , DENSE_RANK() OVER(ORDER BY avg_new DESC) AS rnk from new ) SELECT DISTINCT Category , avg_new , rnk from new_1 WHERE rnk <= 5 ;
 -- Write a SQL query to calculate the price per gram (or unit) for products to identify the best value-for-money items.
 select name , Category , discountedSellingPrice , weightInGms ,  ROUND( (discountedSellingPrice / weightInGms),2) AS price_per_gram from zepto group by name , Category ,  discountedSellingPrice , weightInGms ORDER BY price_per_gram ASC ; 
 -- to prevent the null value for the above query 
-- Write a SQL query to group products into weight categories based on weightInGms: 'Low': weightInGms < 200 ,'Medium': weightInGms BETWEEN 200 AND 1000 ,'Bulk': weightInGms > 1000
select DISTINCT  Category , weightInGms , (CASE WHEN weightInGms=0 THEN 'NULL' WHEN   weightInGms < 200 THEN 'Low' WHEN weightInGms >= 200 AND weightInGms <= 1000 THEN 'Medium' ELSE 'Bulk' END ) AS weight_bucket from zepto ORDER By weightInGms ASC ;
-- Write a SQL query to measure the total inventory weight  per product category.
select  Category , SUM( weightInGms * availableQuantity) AS total_in_weight from zepto group by Category ORDER BY total_in_weight DESC;
-- Write a SQL query to measure the total inventory weight in kilograms per product category.
select  Category ,ROUND(SUM( (weightInGms * availableQuantity)/1000.00),2) AS total_in_weight_inkg from zepto group by Category ORDER BY total_in_weight_inkg DESC;
-- Write a SQL query to calculate Category, total_products, out_of_stock_count, and out_of_stock_pct
select Category , COUNT(sku_id) as total , COUNT(CASE when outOfStock = 'TRUE' THEN 1 END) AS out_of_stock_count , CONCAT (ROUND((( COUNT(CASE when outOfStock = 'TRUE' THEN 1 END) / COUNT(sku_id)) * 100 ),2) ,' ', "%") AS out_of_stock_pct from zepto group by Category ;
--  Write a SQL query to calculate Category, total_products, out_of_stock_count, and out_of_stock_pct, ordered by out-of-stock percentage descending.
-- Write a SQL query to find top revenue-generating categories by calculating total potential revenue (discountedSellingPrice * availableQuantity), total discount given, and average discount percentage per category
-- FORMULA FOR total discount : SUM((mrp - discountedSellingPrice) * availableQuantity)
select Category ,SUM(discountedSellingPrice * availableQuantity) AS total_revenue , SUM( (mrp -discountedSellingPrice) * availableQuantity ) AS total_discount , AVG(discountPercent) as avg_dis from zepto GROUP BY Category ;
-- Write a SQL query to find top brands (brands with at least 5 products), calculating their total product count, total potential revenue (discountedSellingPrice * availableQuantity), and average discount percentage. Order by total potential revenue descending. 
select  name , SUBSTRING_INDEX(name, ' ', 1) as brand , COUNT(sku_id) AS count  , AVG(discountPercent) as avg_dis , SUM(discountedSellingPrice * availableQuantity) AS total_revenue FROM zepto GROUP BY name , SUBSTRING_INDEX(name, ' ', 1) HAVING COUNT(sku_id) >= 5 ORDER BY total_revenue DESC;
-- Write a SQL query to identify high-value products that are running low on inventory. Find all products where: discountedSellingPrice is greater than 500 , availableQuantity is less than 10
select DISTINCT name , Category , discountedSellingPrice , availableQuantity from zepto  WHERE discountedSellingPrice > 500 AND availableQuantity < 10 ORDER BY discountedSellingPrice DESC;
-- Write a SQL query  to compute the total revenue  and product count per Category, and  (ranked_products) to rank products by discountedSellingPrice descending within each Category using DENSE_RANK()—then select the category, product name, price, available quantity, category total revenue, and price rank for only the top 2 highest-priced products per category.
with new as ( select DISTINCT Category ,  COUNT(sku_id) as count  , SUM(discountedSellingPrice * availableQuantity) AS total_revenue from zepto GROUP BY  Category  ) , new_1 as ( select DISTINCT z.Category ,b.count , z.name , z.mrp , b.total_revenue , z.availableQuantity ,  z.discountedSellingPrice , DENSE_RANK() OVER ( PARTITION BY Category ORDER BY discountedSellingPrice DESC) AS rnk from zepto z JOIN new b ON b.Category = z.Category  ) SELECT * from new_1 WHERE rnk <= 2;
-- OR 
with new as ( select DISTINCT Category ,  COUNT(sku_id) OVER(PARTITION BY Category) as count  , name , mrp ,availableQuantity ,SUM(discountedSellingPrice * availableQuantity) OVER(PARTITION BY Category) AS total_revenue ,discountedSellingPrice, DENSE_RANK() OVER (PARTITION BY Category ORDER BY discountedSellingPrice DESC ) AS rnk FROM zepto ) SELECT Category , count ,name ,mrp ,total_revenue ,availableQuantity ,discountedSellingPrice ,rnk FROM new WHERE rnk <= 2 ;
