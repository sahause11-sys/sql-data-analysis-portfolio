CREATE DATABASE amul;
USE amul;

-- Create main sales table
CREATE TABLE sales (
    sale_id INT PRIMARY KEY,
    sale_date DATE,
    region VARCHAR(50),
    distributor_name VARCHAR(100),
    product_category VARCHAR(50),
    product_name VARCHAR(100),
    unit_price_inr DECIMAL(10, 2),
    units_sold INT,
    discount_percent DECIMAL(5, 2),
    payment_mode VARCHAR(50)
);

-- Insert sales records
INSERT INTO sales VALUES
(101, '2024-01-05', 'West', 'Anand Dairy Union', 'Milk', 'Amul Gold 1L', 66.00, 500, 2.0, 'UPI'),
(102, '2024-01-08', 'North', 'Delhi Milk Scheme', 'Butter', 'Amul Butter 500g', 275.00, 120, 5.0, 'Net Banking'),
(103, '2024-01-12', 'East', 'Kolkata Co-op', 'Ice Cream', 'Amul Cassatta 1L', 300.00, 80, 0.0, 'Cash'),
(104, '2024-01-15', 'South', 'Chennai Dairy Agency', 'Milk', 'Amul Taaza 500ml', 27.00, 1200, 3.5, 'UPI'),
(105, '2024-01-20', 'West', 'Gujarat Dist Corp', 'Cheese', 'Amul Cheese Slices 200g', 135.00, 350, 4.0, 'Credit Card'),
(106, '2024-02-02', 'North', 'Punjab Wholesale', 'Milk', 'Amul Gold 1L', 66.00, 800, 0.0, 'UPI'),
(107, '2024-02-10', 'East', 'Kolkata Co-op', 'Butter', 'Amul Butter 500g', 275.00, 200, 5.0, 'Cash'),
(108, '2024-02-14', 'South', 'Bengaluru Foods', 'Ice Cream', 'Amul Vanilla 1.2L', 210.00, 150, 10.0, 'Net Banking'),
(109, '2024-02-18', 'West', 'Anand Dairy Union', 'Beverage', 'Amul Kool Kesar 200ml', 30.00, 900, 2.0, 'UPI'),
(110, '2024-03-01', 'North', 'Delhi Milk Scheme', 'Cheese', 'Amul Processed Cheese 1kg', 510.00, 60, 8.0, 'Credit Card');

-- Create targets table
CREATE TABLE targets (
    region VARCHAR(50) PRIMARY KEY,
    regional_manager VARCHAR(100),
    quarterly_target_inr DECIMAL(12, 2),
    target_year INT
);

-- Insert region targets
INSERT INTO targets VALUES
('West', 'Rajesh Mehta', 150000.00, 2024),
('North', 'Sunita Sharma', 180000.00, 2024),
('East', 'Anirban Mukherjee', 120000.00, 2024),
('South', 'K. Ramanathan', 140000.00, 2024),
('Central', 'Amit Verma', 90000.00, 2024);

-- //
-- PRACTISE
SET SQL_SAFE_UPDATES = 0; 
-- sales
SELECT * FROM sales ;
-- targets
SELECT * FROM targets ;
-- Q1 : Write a SQL query to retrieve all columns from sales where product_category = 'Milk'.
SELECT * FROM sales WHERE product_category = 'Milk'; 
-- Q2 : Write a SQL query to select product_name, unit_price_inr, and units_sold from sales where units_sold > 300.
select product_name , unit_price_inr , units_sold from sales where units_sold > 300;
-- Q3 : Write a SQL query to select all columns from sales where region is in ('West', 'North') AND payment_mode = 'UPI'.
select * from sales WHERE region  IN('West','North' ) AND payment_mode ='UPI';
-- Q4 : Write a SQL query to select sale_id, product_name, unit_price_inr, and units_sold from sales, ordered by units_sold DESC.
select sale_id,product_name ,unit_price_inr ,units_sold from sales ORDER BY units_sold DESC; 

-- Q5: Select sale_id, product_name, unit_price_inr, units_sold, and calculated column total_revenue (unit_price_inr * units_sold) from sales table.
select sale_id, product_name , unit_price_inr , units_sold, (unit_price_inr * units_sold) AS total_revenue from sales ;
-- Q6: Update units_sold to 100 for sale_id 103 in sales table.
UPDATE  sales SET units_sold = 100 WHERE sale_id = 103;
-- Q7: Add a new column 'remarks' of type VARCHAR(100) to the sales table using ALTER TABLE.
ALTER TABLE sales ADD COLUMN remarks VARCHAR(100) ;
-- Q8: Calculate total units sold (total_units) and average unit price (avg_price) across all sales.
select sum(units_sold) as total_units , AVG(unit_price_inr) as avg_price from sales ;
-- Q9: Select product_category and total units sold (as total_units_sold) grouped by product_category.
select product_category , sum(units_sold) as total_units_sold from sales GROUP BY product_category;
-- Q10: Select region and total units sold (as total_units) grouped by region, showing only regions with total_units > 1000.
select region , sum(units_sold) as total_units from sales GROUP BY region HAVING total_units  > 1000;
-- Q11: Perform an INNER JOIN between sales and targets on region. Display sale_id, product_name, region, regional_manager, and quarterly_target_inr.
select  a.sale_id, a.product_name, a.region, b.regional_manager,  b.quarterly_target_inr from sales a JOIN targets b on a.region = b.region;
-- Q12: Perform a RIGHT JOIN between sales and targets on region to select regional_manager, region, and total units sold (as total_units) grouped by regional_manager and region.
select  b.region, coalesce(sum(units_sold),0) AS total_units  from sales a RIGHT JOIN targets b on b.region = a.region GROUP BY b.region;
-- Q13: Select sale_id, product_name, units_sold, unit_price_inr from sales where unit_price_inr is greater than the average unit_price_inr across all rows using a subquery.
select sale_id , product_name , units_sold, unit_price_inr from sales WHERE unit_price_inr > ( SELECT AVG(unit_price_inr) from sales );
-- Q14: Use DENSE_RANK() OVER (ORDER BY units_sold DESC) to display sale_id, product_name, units_sold, and sales_rank from sales table.
select sale_id, product_name, units_sold , DENSE_RANK() OVER( ORDER BY units_sold  DESC ) AS sales_rank FROM sales ; 
-- Q15: Display sale_id, product_category, product_name, units_sold, and category_rank using DENSE_RANK() partitioned by product_category.
SELECT sale_id, product_category,product_name,units_sold , DENSE_RANK() OVER(PARTITION BY product_category ORDER BY units_sold DESC) AS category_rank FROM sales;
-- Q16: Display distributor_name and a new column distributor_abbreviation extracting the first 3 letters of distributor_name.
select distributor_name , LEFT(distributor_name,3) AS distributor_abbreviation FROM sales ;
-- Q17: Select sale_id, sale_date, product_name, and extract the month name as sale_month from sale_date.
SELECT sale_id , sale_date,product_name,monthname(sale_date) AS sale_month FROM sales ;
-- Q18: Select sale_id, sale_date, product_name, and extract month name (sale_month), dayname (sale_dayname) , week number (sale_week), and year (sale_year) from sale_date.
select sale_id, sale_date, product_name ,dayname(sale_date) as sale_dayname ,  monthname(sale_date) AS sale_month , weekofyear(sale_date) as sale_week , year(sale_date) as sale_year from sales ;
-- Q19: Categorize units_sold into 'High', 'Medium', or 'Low' using a CASE expression.
select sale_id, product_name, units_sold, (CASE WHEN units_sold > 500 THEN 'High' WHEN units_sold >= 200 And units_sold<= 500 THEN 'Medium' ELSE 'Low' END ) AS sales_volume_category FROM sales;
-- Q20: Create a CTE to aggregate total revenue by region, then join it with targets table.
with regional_sales AS ( select region , SUM(a.units_sold * a.unit_price_inr) AS total_revenue  FROM sales a GROUP BY a.region ) select b.region , regional_sales.total_revenue , b.quarterly_target_inr , b.regional_manager from regional_sales join targets b on regional_sales.region = b.region ; 
-- Q21: Build CTE regional_performance, RIGHT JOIN with targets, and calculate target_status ('Met' / 'Missed').
with regional_performance AS (select region , SUM(units_sold * unit_price_inr) AS total_revenue  FROM sales GROUP BY region ) SELECT b.region , b.regional_manager , b.quarterly_target_inr , COALESCE(regional_performance.total_revenue , 0.00) AS t_revenue , (CASE WHEN COALESCE(regional_performance.total_revenue , 0.00) >= b.quarterly_target_inr THEN 'Met' ELSE 'Missed' END ) AS target_status FROM regional_performance RIGHT JOIN targets b ON regional_performance. region = b.region ;
-- Q22: Calculate running total of revenue ordered by sale_date using SUM() OVER (ORDER BY sale_date).
select sale_id, sale_date, product_name , (units_sold * unit_price_inr) AS revenue , SUM(units_sold * unit_price_inr) OVER( ORDER BY sale_date) AS running_total_revenue FROM sales ;
-- Q23: Select sale_id, sale_date, units_sold, and LAG(units_sold) OVER (ORDER BY sale_date) AS prev_units_sold from sales.
select sale_id, sale_date, units_sold , LAG(units_sold,1) OVER(ORDER BY sale_date ) AS prev_units_sold from sales ;
-- Q24: Select sale_id, sale_date, units_sold, and LEAD(units_sold, 1) OVER (ORDER BY sale_date) AS next_units_sold from sales.
select sale_id,sale_date,units_sold,LEAD(units_sold,1) OVER(ORDER BY sale_date) AS next_units_sold FROM sales;
-- Q25: Calculate net_revenue considering discount_percent for each row in sales. ((units_sold * unit_price_inr) * (1 - discount_percent / 100))
select sale_id, product_name, units_sold, unit_price_inr, discount_percent , ROUND(((units_sold * unit_price_inr) * ( 1 - (discount_percent/100))),2) AS net_revenue FROM sales ;
-- Q26: Use GROUP BY product_category and a HAVING clause containing a subquery for average category volume.
SELECT product_category from sales GROUP BY product_category HAVING SUM(units_sold) > ( SELECT SUM(units_sold)/COUNT(DISTINCT product_category) FROM sales );
-- Q27: Calculate each sale's percentage contribution to total units sold using SUM() OVER().
select sale_id, product_name, units_sold , ROUND(units_sold/SUM(units_sold) OVER() *100 ,2) AS pct_of_total_units  FROM sales ;
-- Q28: Calculate each sale's percentage contribution to its category total using PARTITION BY.
select sale_id, product_category, product_name, units_sold , ROUND( (units_sold/SUM(units_sold) OVER(PARTITION BY product_category) * 100 ) , 2) AS pct_of_category_units FROM sales;
-- Q29: Display highest_sale_in_category using FIRST_VALUE() OVER(PARTITION BY product_category ORDER BY units_sold DESC).
select sale_id, product_category, product_name, units_sold , FIRST_VALUE(units_sold ) OVER(PARTITION BY product_category ORDER BY units_sold DESC) AS highest_sale_in_category FROM sales ;
-- Q30: Display highest_sale_in_category using MAX() OVER(PARTITION BY product_category).
select sale_id, product_category, product_name, units_sold , MAX(units_sold) OVER(PARTITION BY product_category ORDER BY units_sold DESC) AS highest_sale_in_category FROM sales ;
-- Q31: Display lowest_sale_in_category using FIRST_VALUE().
 select sale_id, product_category, product_name, units_sold , FIRST_VALUE(units_sold) OVER ( PARTITION BY product_category ORDER BY units_sold ASC) AS lowest_sale_in_category FROM sales;
 -- Q32: Display lowest_sale_in_category using LAST_VALUE().
 select sale_id, product_category, product_name, units_sold , LAST_VALUE(units_sold) OVER ( PARTITION BY product_category ORDER BY units_sold DESC ROWS BETWEEN UNBOUNDED PRECEDING AND UNBOUNDED FOLLOWING  ) AS lowest_sale_in_category FROM sales;
-- Q33: Group by a CASE statement to summarize high vs regular volume sales performance.
select (CASE WHEN units_sold >= 500 THEN 'High Volume' ELSE 'Regular Volume' END) AS volume_category , COUNT(DISTINCT sale_id) AS total_sales_count , SUM(units_sold) AS  total_units_sold FROM sales GROUP BY volume_category;
-- Q34: Write a SQL query using ROW_NUMBER() to assign a unique row number (named row_num) to each transaction within its product_category, ordered by units_sold from highest to lowest. Display sale_id, product_category, product_name, units_sold, and row_num.
SELECT sale_id, product_category, product_name, units_sold, ROW_NUMBER() OVER (PARTITION BY product_category ORDER BY units_sold DESC) AS row_num FROM sales;
-- Q35: Rank products within product_category by units_sold DESC using DENSE_RANK() as rank_num. Display sale_id, product_category, product_name, units_sold, and rank_num.
SELECT sale_id, product_category, product_name, units_sold, DENSE_RANK() OVER( PARTITION BY product_category ORDER BY units_sold DESC) AS rank_num FROM sales ;
-- Q36: INNER JOIN sales and targets on region to display regional_manager, region, total_units_sold, and quarterly_target_inr grouped by manager.
select b.regional_manager,a.region, SUM(a.units_sold) AS total_units_sold , b.quarterly_target_inr FROM sales a JOIN  targets b ON a.region = b.region GROUP BY b.regional_manager , a.region , b.quarterly_target_inr ; 
-- Q37: LEFT JOIN targets to sales on region. Display region, regional_manager, and total_transactions using COUNT(sale_id), grouped by region and regional_manager.
select b.region , b.regional_manager,COUNT(DISTINCT a.sale_id) AS total_transactions FROM targets b LEFT JOIN sales a ON b.region = a.region GROUP BY b.region ,b.regional_manager;
-- Q38: Write a SQL query to display sale_id, sale_date, product_name, and units_sold for all transactions that occurred in February 2024.
select  sale_id, sale_date, product_name, units_sold from sales where year(sale_date)= '2024' and monthname(sale_date) = 'February';
-- Q39: Write a SQL query to calculate the total revenue generated by each distributor (where revenue = units_sold * unit_price_inr * (1 - discount_percent/100)). Display distributor_name and total_revenue, rounded to 2 decimal places, showing only distributors whose total_revenue exceeds 50000.
SELECT distributor_name ,ROUND(SUM( (units_sold * unit_price_inr) * (1-(discount_percent/100))),2) AS total_net_revenue 
FROM sales
WHERE  distributor_name  LIKE '%Gujarat%' 
GROUP BY distributor_name HAVING  SUM( (units_sold * unit_price_inr) * (1-(discount_percent/100))) > 10000 ;
-- Q40: Write a SQL query using a CTE named regional_sales that calculates the total units_sold and total revenue_inr for each region. In the main query, join regional_sales with the targets table on region to display region, regional_manager, quarterly_target_inr, revenue_inr, and a CASE WHEN column named target_status that displays 'Target Achieved' if revenue_inr >= quarterly_target_inr, otherwise 'Below Target'.
with regional_sales AS (select region, SUM(units_sold) AS total , SUM( (units_sold * unit_price_inr) * (1- (discount_percent/100.0))) AS total_revenue FROM sales GROUP BY region ) SELECT b.region, b. regional_manager , b.quarterly_target_inr , COALESCE(regional_sales.total_revenue ,0) AS revenue_inr , ( CASE WHEN COALESCE(regional_sales.total_revenue ,0) >= b.quarterly_target_inr THEN 'Target Achieved' ELSE 'Below Target' END) as target_status FROM targets b LEFT JOIN regional_sales ON b.region = regional_sales.region ; 

