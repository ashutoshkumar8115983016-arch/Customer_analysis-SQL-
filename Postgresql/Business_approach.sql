-- Business Questions

-- 1  Count of Customers in the table
SELECT COUNT(DISTINCT customer_id) AS customer_count
FROM customers

-- 2 Total Order Amount (in Crores) placed by users

SELECT
	CONCAT(ROUND(SUM(total_order_amount)/10000000,2),' ','CR') AS total_order_amount
FROM customers ;

-- 3  Customer whose name starts with Letter "A"

SELECT *
FROM customers
WHERE customer_name LIKE 'A%'

-- 4 Customer whose name contains  Letter "A"

SELECT *
FROM customers
WHERE customer_name LIKE '%A%'

-- 5 How many Different Brands are there in the customer data

SELECT
	DISTINCT brand AS different_brand
FROM customers

-- 6 Customers who have Brand as 'Electronics' and order amount more than 1 lakh

SELECT *
	FROM customers
WHERE brand = 'Electronics' AND total_order_amount > 100000

-- 7 Customer data if Brands are either Electronics or GiftCards
SELECT *
	FROM customers
WHERE brand IN('Electronics','GiftCards')

-- 8 Top 10 Customers based on order amount

SELECT
    customer_id,
    customer_name,
    total_order_amount
FROM customers
ORDER BY total_order_amount DESC
LIMIT 10;

-- 9 Find the Maximum, Mininum, Sum, Average of total order amount

SELECT
	MAX(total_order_amount) AS Maximum_amount,
	MIN(total_order_amount) AS Minimum_amount,
	SUM(total_order_amount) AS total_amount,
	AVG(total_order_amount) AS Avg_amount
FROM customers



-- 10 Customer's detail who has Maximum Order Amount in the datset.

SELECT * 
	FROM customers
WHERE total_order_amount = (SELECT MAX(total_order_amount) FROM customers)

-- 11 Customers with order amount more than average of total_order_amount

SELECT * 
	FROM customers
WHERE total_order_amount > (SELECT AVG(total_order_amount) FROM customers)

-- 12 Customers with order amount between 1 lakh and 2 lakh

SELECT *
	FROM customers
WHERE total_order_amount BETWEEN 100000 AND 200000
ORDER BY total_order_amount DESC

-- 13 Brand wise total sales amount in crores

SELECT
	brand,
	CONCAT(ROUND(SUM(total_order_amount)/10000000,2),' ','CR') AS sales_amount
FROM customers
GROUP BY brand

-- 14 Which Brand has the highest Avg order amount

WITH Avg_table AS (
    SELECT
        brand,
        AVG(total_order_amount) AS avg_amount
    FROM customers
    GROUP BY brand
)
SELECT *
FROM Avg_table
ORDER BY avg_amount DESC
LIMIT 1;

-- 15 Total Customers Called and Average calls per customer

SELECT COUNT(DISTINCT customer_id) as total_customers,
       COUNT(*) / COUNT(DISTINCT customer_id) as avg_call_per_customer

FROM customer_calls;


-- 16 Date wise Count of Calls Made 

SELECT
    SUBSTR(created_date::TEXT, 1, 10) AS call_date,
    COUNT(*) AS total_calls
FROM customer_calls
GROUP BY SUBSTR(created_date::TEXT, 1, 10)
ORDER BY call_date;

-- 17 Call Result wise count of calls 

SELECT call_result, 
	COUNT(*) as total_calls
FROM customer_calls

GROUP BY call_result ;
	
-- 18 List of Customers who have call duration more than 10 mins

SELECT
    customer_id,
    SUM(duration) / 60 AS call_duration_minutes
FROM customer_calls
GROUP BY customer_id
HAVING SUM(duration) / 60 >10
	
-- 19  Customers who are called everyday present in database

SELECT
    customer_id,

    COUNT(DISTINCT SUBSTR(created_date::TEXT,1,10))
        AS unique_dates

FROM customer_calls

GROUP BY customer_id

HAVING COUNT(DISTINCT SUBSTR(created_date::TEXT,1,10))
    = (
        SELECT COUNT(
            DISTINCT SUBSTR(created_date::TEXT,1,10)
        )
        FROM customer_calls
    );

-- 20 Customers who have not Answered ANY calls in the dataset

SELECT DISTINCT cc.customer_id
FROM customer_calls cc
WHERE NOT EXISTS (
    SELECT 1
    FROM customer_calls c
    WHERE c.customer_id = cc.customer_id
      AND c.call_result = 'Answered'
);

-- 21  Find the Top 3 Customers based on total order amount

SELECT * 
 FROM(
 SELECT
	 customer_id,
	 customer_name,
	 SUM(total_order_amount) AS order_amount,
	 DENSE_RANK()OVER(ORDER BY SUM(total_order_amount) DESC)AS rankings
	 FROM customers
	 GROUP BY customer_id,customer_name
 )t
WHERE rankings <=3
ORDER BY rankings 

-- 22 Find the Top customer from each Brand 

WITH cust_ AS (
    SELECT
        brand,
        customer_name,
        SUM(total_order_amount) AS orders,
        DENSE_RANK() OVER(
            PARTITION BY brand
            ORDER BY SUM(total_order_amount) DESC
        ) AS ranking
    FROM customers
    GROUP BY brand, customer_name
)
SELECT *
FROM cust_
WHERE ranking <= 3
ORDER BY brand, ranking;

-- 23 Find Date wise Best 3 Caller (based on total calls made by each caller) 
SELECT * FROM(
SELECT 
	SUBSTR(created_date::TEXT,1,10)AS call_date,
	caller,
	COUNT(*) AS calls_made,
	DENSE_RANK()OVER(PARTITION BY SUBSTR(created_date::TEXT,1,10)ORDER BY COUNT(*) DESC) as Ranking
	FROM customer_calls
	GROUP BY SUBSTR(created_date::TEXT,1,10),caller
)t
WHERE Ranking <=3

-- 24 FIND TOP 5 Callers for Date '2026-05-27'

WITH dates_ AS(
SELECT
	caller,
	SUBSTR(created_date::TEXT,1,10)AS call_date,
	COUNT(*) AS count_call
FROM customer_calls
GROUP BY caller,SUBSTR(created_date::TEXT,1,10)
),
fnl_dte AS(
	SELECT
		caller,
	    count_call
	FROM dates_
	WHERE call_date = '2026-05-27'
	ORDER BY COUNT(*) DESC
	LIMIT 5
)
SELECT * FROM fnl_dte

-- 25 Find the date where the total cumulative calls crossed 30k

WITH dates_ AS(
SELECT
	caller,
	SUBSTR(created_date::TEXT,1,10)AS call_date,
	COUNT(*) AS count_call
FROM customer_calls
GROUP BY caller,SUBSTR(created_date::TEXT,1,10)
),
cumulative_data AS(
	SELECT
		call_date,
		SUM(count_call)OVER(ORDER BY call_date) AS cumulative_calls
	FROM dates_
	)
SELECT * FROM cumulative_data
WHERE cumulative_calls > 30000

-- 26 Find the jump in call numbers each day compared to avg of last 3 days

WITH Cte_1 AS(
	SELECT
	SUBSTR(created_date::TEXT,1,10)AS call_date,
	COUNT(*) AS count_call
	FROM customer_calls
	GROUP BY SUBSTR(created_date::TEXT,1,10)
),
Cte_2 AS(
	SELECT
		call_date,
		AVG(count_call)OVER(ORDER BY call_date ROWS BETWEEN 3 PRECEDING AND 1 PRECEDING
						   ) as avg_total_3_orders,
		count_call - AVG(count_call)OVER(ORDER BY call_date ROWS BETWEEN 3 PRECEDING AND 1 PRECEDING
						   ) as difference
FROM Cte_1	
)
SELECT * FROM Cte_2

-- 27 Find the difference of call number from last day numbers

WITH CTE_1 AS(
	SELECT
		SUBSTR(created_date::TEXT,1,10)AS call_date,
		COUNT(*) AS total_count
	FROM customer_calls
	GROUP BY SUBSTR(created_date::TEXT,1,10)
),
CTE_2 AS(
SELECT
	call_date,
	total_count AS Current_count,
	LAG(total_count)OVER(
	ORDER BY call_date
	),
	total_count -  LAG(total_count)OVER(
	ORDER BY call_date
	)
	FROM CTE_1
)
SELECT * FROM CTE_2	

-- 28 Segment customers into 5 spending tiers and calculate summary metrics for each segment.

WITH CTE as (

SELECT *,
NTILE(5) OVER (order by total_order_amount desc) as cluster

FROM customers )


SELECT cluster,
       SUM(total_order_amount) AS cluster_order_amount,
       COUNT(*) AS cluster_customer_count,
       SUM(total_order_amount)/ COUNT(*) AS avg_order_amont 
       
FROM CTE

GROUP BY cluster 


 -- 29 Identify high-value customers who belong to the top 5% of spenders

WITH CTE AS (
SELECT *,
PERCENT_RANK() OVER (ORDER BY total_order_amount DESC ) AS percentile_customers
FROM customers )
 
SELECT COUNT(*) AS customer_count
FROM CTE
 
WHERE percentile_customers <= 0.05 ;


-- 30 Based on below condition, categories the customers into below 3 segments 

  -- High Value - If Total Order Amount > 10 Lakhs.
  -- Medium Value -  If the Total Order Amount is Between 1 Lakhs AND 10 Lakhs.
  -- Low Value  - If the Total Order Amount is less than 1 Lakhs.
  -- Non Transacting - If No orders has been placed

SELECT
	CASE
		WHEN total_order_amount > 0 AND total_order_amount < 100000 THEN 'Low Value'
		WHEN total_order_amount BETWEEN 100000 AND 1000000 THEN 'Medium Value'
		WHEN total_order_amount > 1000000 THEN 'High Value'
		ELSE 'Non Transacting' END AS Order_categories,
		count(*) as customer_count
FROM customers
GROUP BY CASE
		WHEN total_order_amount > 0 AND total_order_amount < 100000 THEN 'Low Value'
		WHEN total_order_amount BETWEEN 100000 AND 1000000 THEN 'Medium Value'
		WHEN total_order_amount > 1000000 THEN 'High Value'
		ELSE 'Non Transacting' END 



SELECT * FROM customers
SELECT * FROM customer_calls























































































































































































































































































































































