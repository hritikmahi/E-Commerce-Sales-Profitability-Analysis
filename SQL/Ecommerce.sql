create database ecommerce_project;

use ecommerce_project;

show tables;

rename table clean_superstore_dataset to superstore;

select * from superstore;

select count(*) from superstore;


#                                                                        Product Analysis

# Q1 – Total Revenue (Total Sales)

select round(sum(Sales),2) as total_revenue from superstore;


# Q2 – Total Profit

select round(sum(Profit),2) as total_profit from superstore;


# Q3 – Total Orders

select count(distinct OrderID) as total_orders
from superstore;


#  Q4 – Average Order Value (AOV)

select round(sum(sales)/count(distinct OrderID),2) as avg_order_value from superstore;


# Q5-Profit Margin

select round((sum(Profit)/sum(Sales))*100,2) as Profit_margin_percent from superstore;


# Q6-Revenue by Category

select Category,round(sum(Sales),2) as Total_sales
from superstore
group by Category
order by Total_sales desc;


# Q7-Profit by Category

select Category,round(sum(Profit)) as Total_profit
from superstore
group by Category
order by Total_profit desc;

# Q8-Profit Margin by Category

select Category,round((sum(Profit)/sum(Sales))*100,2) as profit_marging_percentage
from superstore
group by Category
order by profit_marging_percentage desc;


# Q9-Discount Impact

select Category,round(avg(Discount)*100,2) as avg_discount_percentage
from superstore
group by Category
order by avg_discount_percentage desc;


# Q10-Top Loss-Making Products


select ProductName,Category,
round(sum(Profit),2) as Total_Profit
from superstore
where Category="Furniture"
group by ProductName,Category
order by Total_Profit asc
limit 10;


# Q11-Confirm Hypothesis

-- Ab hume check karna hai:

-- Kya in loss products pe average discount zyada hai?

select ProductName,Category,
round(avg(discount)*100,2) as avg_dicount_percentage,
round(sum(Profit),2) as total_profit
from superstore
where Category="Furniture"
group by ProductName,Category
order by total_profit asc
limit 10;


# Q12-now we will check if loss making some specific region or all regions


select Region,round(sum(Profit),2) as total_profit
from superstore
where Category="Furniture"
group by Region
order by total_profit asc
limit 10;


#Q13-Ab logical next question:
-- 👉 Central region me Furniture ka average discount kitna hai

select round(avg(Discount)*100,2) as avg_discount_percentage,
round(sum(Profit),2) as total_profit
from superstore
where Category="Furniture" 
and Region="Central";

#                                                            Customer Analysis

# Q1-Total Customers

select * from superstore;
select count(distinct CustomerID) as total_customer
from superstore;


# Q2-Identify Repeat Customers

select * from superstore;

select CustomerID,
count(distinct OrderID) as total_orders
from superstore
group by CustomerID
having count(distinct OrderID)>1;

#-Q3-Count the repeated customer

select count(*) as repeated_customer
from (
select CustomerID
from superstore
group by CustomerID
having count(distinct OrderID)>1
) as sub;


# Repeat Customer Count

select count(*) as total_Count
from (select CustomerID
from superstore
group by CustomerID
having count(distinct OrderID)>1
) as sub;

# Q5-Repeat Customer Rate %

select round((780.0/793)*100,2) as repeat_customer_rate;

# Q6-Top 10 Customers by Revenue

select CustomerID,round(sum(Sales),2) as total_sales
from superstore
group by CustomerID
order by total_sales desc
limit 10;

# Q7-Top 10 customers milke total revenue ka kitna % contribute karte hain?

select round((sum(total_sales)*100)/(select sum(Sales) from superstore),2) as top10_revenue_percent
from (
select CustomerID,sum(Sales) as total_sales
from superstore
group by CustomerID
order by total_sales desc
limit 10
) as top10;


# Q8-Monthly Revenue Trend

select * from superstore;

select OrderDate from superstore;

select OrderDate,str_to_date(OrderDate, '%d-%m-%Y') as converted_date from superstore limit 5;


# New Temporary Column
alter table superstore
add column order_date_clean date;

# Converted Date Insert Karo
update superstore
set order_date_clean=str_to_date(OrderDate,'%d-%m-%Y');

select OrderDate,order_date_clean from superstore;

# Old Column Drop
alter table superstore
drop column OrderDate;

# rename the clean column
alter table superstore
change order_date_clean OrderDate Date;


select year(OrderDate) as OrderYear,
month(OrderDate) as OrderMonth,
round(sum(Sales),2) as MonthlySales
from superstore
group by year(OrderDate),Month(OrderDate);


# Q9-Yearly Revenue

select year(OrderDate) as OrderYear,
round(sum(Sales),2) as YearlyRevenue
from superstore
group by Year(OrderDate)
order by OrderYear;


# Q10-Proper Growth % Calculate

-- 2015 Growth

select
(460137.86-464590.96)/464590.96*100 as 2015_growth;

-- 2016 Growth

select (600227.39-460137.86)/460137.86*100 as 2016a_growth;

-- 2017 Growth

select (728036.71-600227.39)/600227.39*100 as 2017_growth;



-- Objective: Retrieve yearly revenue and compare it with previous year's revenue
-- Purpose: To analyze year-over-year growth using window function (LAG)


select  OrderYear,YearlyRevenue,
lag(YearlyRevenue) over (Order by OrderYear) as PrevioudRevenue
from (
select
year(OrderDate) as OrderYear,
sum(Sales) as YearlyRevenue
from superstore
group by Year(OrderDate)
) as Yearly;   


-- Objective: Calculate Year-over-Year Growth using LAG window function


select OrderYear,
round(YearlyRevenue,2) as YearlyRevenue,
round(
((YearlyRevenue-lag(YearlyRevenue) over (order by OrderYear))/lag(YearlyRevenue) over (order by OrderYear))*100,2) as GrowthPercent
from(
select Year(OrderDate) as OrderYear,
sum(Sales) as YearlyRevenue
from superstore
group by Year(OrderDate)
) as Yearly;


# Top 5 customers by revenue nikaalo with ranking.

select CustomerID,
round(sum(Sales),2) as TotalSales,
rank() over (order by sum(Sales) desc) as CustomerRank
from superstore
group by CustomerID limit 5;


# Revenue Per Customer Per Region

select * from superstore;

select Region,CustomerId,sum(Sales) as total_sales
from superstore 
group by Region,CustomerId;


# Ranking Add 

select * 
from (select Region,CustomerID,sum(Sales) as total_sales,
row_number() over (partition by Region order by sum(Sales) desc) as RegionRank
from superstore
group by Region,CustomerID) as ranked
where RegionRank<=3
order by Region,RegionRank;


-- Objective: Calculate monthly sales revenue grouped by year and month
-- Purpose: To analyze monthly revenue trends before applying running total

select 
year(OrderDate) as OrderYear,
month(OrderDate) as OrderMonth,
sum(Sales) as Monthlysales
from superstore
group by Year(OrderDate),month(OrderDate)
order by OrderYear,OrderMonth;


-- Objective: Calculate running total of monthly sales within each year
-- Purpose: To analyze cumulative revenue growth over months


select 
OrderYear,
OrderMonth,
MonthlySales,
sum(MonthlySales) over (
partition by OrderYear
order by OrderMonth
) as RunningTotal
from(
select year(OrderDate) as OrderYear,
month(OrderDate) as OrderMonth,
sum(Sales) as MonthlySales
from superstore
group by year(OrderDate),Month(OrderDate)
) as Monthly
order by OrderYear,OrderMonth;


-- Objective: Categorize orders based on profitability

select OrderId,Sales,Profit,
case when Profit<0 then 'Loss'
when Profit between 0 and 100 then 'Low Profit'
else 'High Profit'
end as ProfitCategory
from superstore;


# Heavy discount identify

select * from superstore;

select ProductName,Discount,
case
	when Discount>0.3 then 'Heavy Discount'
    else 'Normal Discount'
end as DiscountFlag
from superstore;


select 
sum(
case
when Discount>0.3 then 1
else 0
end
) as HeavyDiscountCount
from superstore;



--  ====================================================================================================================================================================
--                                                                                   KPI
-- =====================================================================================================================================================================



-- KPI 1: Total Revenue

select 
round(sum(Sales),2) as TotalRevenue
from superstore;


-- KPI 2: Total Profit

select 
round(sum(Profit),2) as TotalProfit
from superstore;



-- KPI 3: Overall Profit Margin %

select 
round((sum(Profit)/sum(Sales))*100,2)as ProfitMarginPercent
from superstore;


-- KPI 4: Average Order Value (AOV)

select 
sum(Sales)/count(distinct OrderID) as AOV
from superstore;



-- KPI 5: Repeat Customer Rate

select 
sum(
case
when count(CustomerID)>1 then 1
else 0
end
) as repeatCustomer
from superstore;

select * from superstore;


-- KPI 6:Total Customer

select count(Distinct CustomerID) as totalCustomer
from superstore;


-- KPI 7: Repeat Customers

select count(*)
from(
select CustomerID
from superstore
group by CustomerID
having count(distinct OrderID)>1
) as_repeat;



SELECT 
SUM(CASE WHEN OrderCount > 1 THEN 1 ELSE 0 END) AS RepeatCustomers,
SUM(CASE WHEN OrderCount = 1 THEN 1 ELSE 0 END) AS OneTimeCustomers
FROM (
    SELECT 
        CustomerID,
        COUNT(DISTINCT OrderID) AS OrderCount
    FROM superstore
    GROUP BY CustomerID
) AS customer_orders;


-- KPI 7: Repeat Customer Rate


SELECT 
ROUND(
(
    (SELECT COUNT(*) 
     FROM (
        SELECT CustomerID
        FROM superstore
        GROUP BY CustomerID
        HAVING COUNT(DISTINCT OrderID) > 1
     ) AS repeated
    )
    /
    COUNT(DISTINCT CustomerID)
) * 100, 2) AS RepeatCustomerRatePercent
FROM superstore;



-- KPI 6: Category-wise Profit Margin
-- Objective: Calculate profit margin percentage for each product category

select Category,
round(sum(Sales),2) as TotalSales,
round(sum(Profit),2) as TotalProfit,
round(sum(Profit)/sum(Sales)*100,2) as ProfitMarginPercent
from superstore
group by Category
order by ProfitMarginPercent desc;



-- KPI 7: Impact of Heavy Discount on Profit
-- Objective: Compare profit between heavy discount and normal discount orders

select 
case 
when Discount>0.3 then 'High Discount'
else 'Normal Discount'
end as DiscountType,
round(sum(Sales),2) as TotalSales,
round(sum(Profit),2) as TotalProfit,
round((sum(Profit)/sum(Sales))*100,2) as ProfitMarginPercent
from superstore
group by DiscountType
order by ProfitMarginPercent;


select * from superstore;
