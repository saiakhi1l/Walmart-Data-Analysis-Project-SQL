
USE walmart;  -- This selects the database

SELECT * FROM walmartnew;  -- This selects all records from the table 'walmartnew'


select count(invoice_id) as no_of_records from walmartnew;

#How many branches present?
select count(distinct branch)  from walmart.walmartnew;

# 1) Find different paymmnet method and number of transactions, number of qty sold?
select payment_method, 
count(invoice_id) as no_of_users_used,
sum(quantity) as quantity_sold from walmart.walmartnew
group by payment_method;

# 2) select the Top rated Category in each branch, displaying the branch, category
with cte1 as(select branch, category, avg(rating) as Average_rating,
rank() over (partition by branch order by avg(rating) desc) as rank_ from walmart.walmartnew
group by branch, category)
select branch, category, average_rating,rank_ from cte1
 where rank_=1
 Order by average_rating desc;
 
 # 3) Identify the busiest date for each branch based on the number of transactions.
SELECT *
FROM (
    SELECT 
        branch, 
        Date AS busiest_date, 
        COUNT(*) AS no_of_transactions,
        RANK() OVER (PARTITION BY branch ORDER BY COUNT(*) DESC) AS rank_
    FROM walmart.walmartnew
    GROUP BY branch, Date
) AS ranked_data
WHERE rank_ = 1;

 ###### changing data type ##############
 
 SET SQL_SAFE_UPDATES = 0;
 
 

UPDATE walmart.walmartnew
SET 
    date = STR_TO_DATE(date, '%d/%m/%y'), 
    time = TIME_FORMAT(TIME(time), '%H:%i:%s');

SELECT `date` FROM walmartnew LIMIT 10;

ALTER TABLE walmartnew MODIFY `date` DATE;

alter table walmartnew
 modify time time;
 
 desc walmartnew;
 
#3 Identify the busiest day for each branch based on the number of transactions.
SELECT *
FROM (
    SELECT
        branch,
        DATE_FORMAT(date, '%W') AS day_name,
        COUNT(*) AS no_transactions,
        RANK() OVER (PARTITION BY branch ORDER BY COUNT(*) DESC) AS rank_
    FROM walmart.walmartnew
    GROUP BY branch, DATE_FORMAT(date, '%W')
) subquery
WHERE rank_ = 1
order by no_transactions desc;

# 4) calculate the total quantity of items sold per payment. list payment_method and total quantity
select payment_method, 
count(invoice_id) as no_of_users_used,
sum(quantity) as quantity_sold from walmart.walmartnew
group by payment_method;


#5) Determine the average , minimum and maximum rating of category for each city
#list the city, average rating, min rating and max rating
select city, category,
min(rating) as minimum_rating,
max(rating) as max_rating,
avg(rating) as avg_rating
from walmart.walmartnew
group by city, category
order by city;

#6) calculate the total pofit for each category . list the category and total profit, orderd from highr=est to lowest profit
select category, round(sum(unit_price*quantity*profit_margin)) as profit
from walmart.walmartnew 
group by category
order by profit desc;

#7)  Determine the most common payment method for each branch
# Dispaly branch and the preffered payment method 
with cte1 as(select branch, payment_method, count(payment_method) as no_of_users from walmart.walmartnew
 group by branch, payment_method),
 
 cte2 as (select branch, payment_method, no_of_users,
 rank() over (partition by branch order by no_of_users desc) as rank_
 from cte1)
 select branch, payment_method  as most_common_payment_method from cte2 where rank_=1; 
 ###### changing data type ##############
 desc walmartnew;
 
 SET SQL_SAFE_UPDATES = 0;
 
 

UPDATE walmart.walmartnew 
SET date = STR_TO_DATE(date, '%d/%m/%y'), 
    time = TIME_FORMAT(time, '%H:%i:%s');
SELECT `date` FROM walmart.walmartnew LIMIT 10;

ALTER TABLE walmartnew MODIFY `date` DATE;

alter table walmart.walmartnew
 modify time time;
 
 desc walmartnew;
 
 #8) Categorize sales into 3 groups MORNING, AFTERNOON, EVENING
 # FIND OUT EACH OF THE SHIFT AND NUMBER OF INVOICES
 
 SELECT branch, 
    CASE WHEN HOUR(`time`) < 12 THEN 'MORNING'
        WHEN HOUR(`time`) BETWEEN 12 AND 17 THEN 'AFTERNOON'
        ELSE 'EVENING'
    END AS day_time,
    COUNT(*) AS total_transactions
FROM walmart.walmartnew
GROUP BY branch, day_time
order by total_transactions desc;

#9 Identify 5 branch with highest decrease raio in revenue compare to the last year(CURRENT=2023)
with y2023 as (select branch, sum(unit_price*quantity) as revenue_2023 from walmart.walmartnew
where year(date)=2023
group by branch),
y2022 as (select branch, sum(unit_price*quantity) as revenue_2022 from walmart.walmartnew
where year(date)=2022
group by branch)
SELECT 
    y2023.branch,
    y2023.revenue_2023,
    y2022.revenue_2022
FROM y2023
JOIN y2022 ON y2023.branch = y2022.branch
WHERE y2023.revenue_2023 < y2022.revenue_2022
order by revenue_2023 desc
LIMIT 5;


# 10 Filter transactions for the year 2023.Calculate total profit margin for each branch in each city.
#Identify the branch with the highest profit margin for each city.Calculate the average rating for the identified branch in each city.

WITH margin AS (
    SELECT 
        city, 
        branch, 
        round(SUM(profit_margin * quantity)) AS total_profit_margin
    FROM walmart.walmartnew
    WHERE YEAR(date) = 2023
    GROUP BY city, branch
),
h_margin AS (
    SELECT 
        city, 
        branch, 
        total_profit_margin 
    FROM margin
    WHERE total_profit_margin = (
        SELECT MAX(total_profit_margin) 
        FROM margin AS m 
        WHERE m.city = margin.city
    )
)
SELECT 
    h_margin.city, 
    h_margin.branch, 
    h_margin.total_profit_margin AS highest_profit_margin, 
round(AVG(walmartnew.rating)) AS average_rating 
FROM h_margin
JOIN walmart.walmartnew 
    ON h_margin.city = walmart.walmartnew.city 
   AND h_margin.branch = walmart.walmartnew.branch
WHERE YEAR(walmart.walmartnew.date) = 2023
GROUP BY h_margin.city, h_margin.branch, h_margin.total_profit_margin
ORDER BY highest_profit_margin DESC;
--------------------------------------------------------------------------------
select * from walmart.walmartnew;
select * from walmart.walmartnew where invoice_id=28;
select * from walmart.walmartnew where invoice_id<>1;
select * from walmart.walmartnew where invoice_id between 3 and 7;

select invoice_id from wlamart.walmartnew group by payment_method;
