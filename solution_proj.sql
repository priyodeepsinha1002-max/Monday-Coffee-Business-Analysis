select * from city;
select * from customers;
select * from products;
select * from sales;


-- Data Analysis

-- How many people in each city are estimated to consume coffee, given that 25% of the population does?

select 
city_name,
round( (population * 0.25)/1000000, 2) as coffee_consumers_in_millions,
city_rank
from city
order by 2 desc;


-- What is the total revenue generated from coffee sales across all cities in the last quarter of 2023?

select * from sales;
select * from city;



select *,
extract (year from sale_date) as year,
extract (quarter from sale_date) as qtr
from sales
where
extract (year from sale_date)= 2023
and
extract (quarter from sale_date) = 4;



select sum(total)
from sales
where
extract (year from sale_date)= 2023
and
extract (quarter from sale_date) = 4;


select 
ci.city_name,
sum(s.total) as total_revenue
from sales as s
join customers as c
on s.customer_id= c.customer_id
join city as ci
on ci.city_id=c.city_id
where 
extract(year from sale_date)= 2023
and
extract (quarter from sale_date)= 4
group by 1
order by 2 desc
limit 5;

-- How many units of each coffee product have been sold?

select * from products;
select * from sales;

select
p.product_name,
p.price,
count(s.sale_id) as total_units
from products as p
join sales as s
on p.product_id= s.product_id
group by 1, 2
order by 3 desc;

-- What is the average sales amount per customer in each city?


select * from customers;
select * from city;


select * from sales;

select
cu.customer_name,
ci.city_name,
avg(s.total) as average_sales
from city as ci
join customers as cu
on ci.city_id= cu.city_id
join sales as s
on cu.customer_id= s.customer_id
group by 1,2
order by 3 desc;

SELECT 
	cu.customer_name,
    ci.city_name,
    SUM(s.total) / COUNT(DISTINCT s.customer_id) AS avg_spend_per_customer
FROM city AS ci
JOIN customers AS cu ON ci.city_id = cu.city_id
JOIN sales AS s ON cu.customer_id = s.customer_id
GROUP BY cu.customer_name, ci.city_name;

--OR

SELECT 
	ci.city_name,
	SUM(s.total) as total_revenue,
	COUNT(DISTINCT s.customer_id) as total_cx,
	ROUND(
			SUM(s.total)::numeric/
				COUNT(DISTINCT s.customer_id)::numeric
			,2) as avg_sale_pr_cx
	
FROM sales as s
JOIN customers as c
ON s.customer_id = c.customer_id
JOIN city as ci
ON ci.city_id = c.city_id
GROUP BY 1
ORDER BY 2 DESC


	-- Provide a list of cities along with their populations and estimated coffee consumers.
	
	
	select * from city;
	select * from customers;
	select * from products;
	select * from sales;
	
	with city_table as 
	(select 
	city_name,
	round((population * 0.25)/1000000, 2) as coffee_consumers
	from city), 
	
	
	customers_table
	as
	(select ci.city_name,
	count(distinct c.customer_id) as unique_cx
	from sales as s
	join customers as c
	on c.customer_id= s.customer_id
	join city as ci
	on ci.city_id= c.city_id
	group by 1)
	
	select 
	cii.city_name,	
	cii.coffee_consumers,
	cit.unique_cx
	from city_table as cii
	join customers_table as cit
	on
	cit.city_name= cii.city_name
		

SELECT 
    ci.city_name,
    ci.population,
    -- Calculation: 25% of population as coffee consumers
    ROUND((ci.population * 0.25) / 1000000, 2) AS coffee_consumers_in_millions,
    COUNT(DISTINCT cu.customer_id) AS unique_cx
FROM city AS ci
LEFT JOIN customers AS cu ON ci.city_id = cu.city_id
GROUP BY ci.city_id, ci.city_name, ci.population;


-- What are the top 3 selling products in each city based on sales volume?

select * from products;
select * from sales;
select * from city;
select * from customers;


SELECT *
from
(select 
p.product_name,
ci.city_name,
count(s.sale_id),
dense_rank() over(partition by ci.city_name order by count(s.sale_id)desc ) as ranking

from sales as s
join products as p
on s.product_id= p.product_id
join customers as c
on c.customer_id= s.customer_id
join city as ci
on ci.city_id= c.city_id
group by 1,2
-- order by 2, 3 desc
) 
as t1
where ranking<=3;
--

-- How many unique customers are there in each city who have purchased coffee products?
select * from city;
select * from customers;
select * from products;
select * from sales;


select 
ci.city_name,
count (distinct cu.customer_name),
pd.product_name
from 
customers as cu
join city as ci
on
cu.city_id= ci.city_id
join sales as sa
on 
cu.customer_id=sa.customer_id
join products as pd
on
sa.product_id=pd.product_id
group by 1, 3
order by 2 desc;





-- Find each city and their average sale per customer and avg rent per customer

WITH city_table
AS
(
	SELECT 
		ci.city_name,
		SUM(s.total) as total_revenue,
		COUNT(DISTINCT s.customer_id) as total_cx,
		ROUND(
				SUM(s.total)::numeric/
					COUNT(DISTINCT s.customer_id)::numeric
				,2) as avg_sale_pr_cx
		
	FROM sales as s
	JOIN customers as c
	ON s.customer_id = c.customer_id
	JOIN city as ci
	ON ci.city_id = c.city_id
	GROUP BY 1
	ORDER BY 2 DESC
),
city_rent
AS
(SELECT 
	city_name, 
	estimated_rent
FROM city
)
SELECT 
	cr.city_name,
	cr.estimated_rent,
	ct.total_cx,
	ct.avg_sale_pr_cx,
	ROUND(
		cr.estimated_rent::numeric/
									ct.total_cx::numeric
		, 2) as avg_rent_per_cx
FROM city_rent as cr
JOIN city_table as ct
ON cr.city_name = ct.city_name
ORDER BY 4 DESC



-- Sales growth rate: Calculate the percentage growth (or decline) in sales over different time periods (monthly).


WITH
monthly_sales
AS
(
	SELECT 
		ci.city_name,
		EXTRACT(MONTH FROM sale_date) as month,
		EXTRACT(YEAR FROM sale_date) as YEAR,
		SUM(s.total) as total_sale
	FROM sales as s
	JOIN customers as c
	ON c.customer_id = s.customer_id
	JOIN city as ci
	ON ci.city_id = c.city_id
	GROUP BY 1, 2, 3
	ORDER BY 1, 3, 2
),
growth_ratio
AS
(
		SELECT
			city_name,
			month,
			year,
			total_sale as cr_month_sale,
			LAG(total_sale, 1) OVER(PARTITION BY city_name ORDER BY year, month) as last_month_sale
		FROM monthly_sales
)

SELECT
	city_name,
	month,
	year,
	cr_month_sale,
	last_month_sale,
	ROUND(
		(cr_month_sale-last_month_sale)::numeric/last_month_sale::numeric * 100
		, 2
		) as growth_ratio

FROM growth_ratio
WHERE 
	last_month_sale IS NOT NULL	







-- Identify top 3 city based on highest sales, return city name, total sale, total rent, total customers, 
-- estimated coffee consumer
WITH city_table
AS
(
	SELECT 
		ci.city_name,
		SUM(s.total) as total_revenue,
		COUNT(DISTINCT s.customer_id) as total_cx,
		ROUND(
				SUM(s.total)::numeric/
					COUNT(DISTINCT s.customer_id)::numeric
				,2) as avg_sale_pr_cx
		
	FROM sales as s
	JOIN customers as c
	ON s.customer_id = c.customer_id
	JOIN city as ci
	ON ci.city_id = c.city_id
	GROUP BY 1
	ORDER BY 2 DESC
),
city_rent
AS
(
	SELECT 
		city_name, 
		estimated_rent,
		ROUND((population * 0.25)/1000000, 3) as estimated_coffee_consumer_in_millions
	FROM city
)
SELECT 
	cr.city_name,
	total_revenue,
	cr.estimated_rent as total_rent,
	ct.total_cx,
	estimated_coffee_consumer_in_millions,
	ct.avg_sale_pr_cx,
	ROUND(
		cr.estimated_rent::numeric/
									ct.total_cx::numeric
		, 2) as avg_rent_per_cx
FROM city_rent as cr
JOIN city_table as ct
ON cr.city_name = ct.city_name
ORDER BY 2 DESC;

-- -- Recomendation
-- City 1: Pune
-- 	1.Average rent per customer is very low.
-- 	2.Highest total revenue.
-- 	3.Average sales per customer is also high.

-- City 2: Delhi
-- 	1.Highest estimated coffee consumers at 7.7 million.
-- 	2.Highest total number of customers, which is 68.
-- 	3.Average rent per customer is 330 (still under 500).

-- City 3: Jaipur
-- 	1.Highest number of customers, which is 69.
-- 	2.Average rent per customer is very low at 156.
-- 	3.Average sales per customer is better at 11.6k.









