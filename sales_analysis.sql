-- create table

create table sql_sales (
    transaction_id varchar(15),
    customer_id varchar(30),
    customer_name varchar(50),
    customer_age int,
    gender varchar(15),
    product_id varchar(15),
    product_name varchar(50),
    product_category varchar(30),
    quantity int,
    price decimal(10,2),
    payment_mode varchar(15),
    purchase_date varchar(20),
    time_of_purchase time,
    status varchar(15)
);

-- import data

bulk insert sql_sales
from 'C:\Users\HP\Downloads\archive10\sql_sales.csv'
with (
    format = 'CSV',
    firstrow = 2,
    fieldterminator=',',
    rowterminator='\n',
    fieldquote = '"',
    tablock
);

select * into sales from sql_sales;


-- check duplicates

select 
    count(*) as total_rows,
    count(distinct transaction_id) as unique_transactions
from sales;

select transaction_id, count(*) as cnt
from sales
group by transaction_id
having count(*) > 1;


-- find duplicate rows

with cte as (
select *,
row_number() over (
partition by transaction_id,customer_id,customer_name,customer_age,gender,product_id,product_name,product_category
order by transaction_id
) as row_num
from sales
)
select count(*) as duplicate_rows
from cte
where row_num > 1;


-- remove duplicate rows

with cte as (
select *,
row_number() over (
partition by transaction_id,customer_id,customer_name,customer_age,gender,product_id,product_name,product_category
order by transaction_id
) as row_num
from sales
)
delete from cte
where row_num > 1;


-- check null values

select 
count(*) as total_rows,
count(transaction_id) as transaction_ids,
count(customer_id) as customer_ids,
count(product_id) as product_ids
from dbo.sales;

declare @sql nvarchar(max) = '';

select @sql = @sql + 
'select ''' + column_name + ''' as column_name, count(*) as null_count
from dbo.sales
where [' + column_name + '] is null
union all '
from information_schema.columns
where table_name='sales';

set @sql = left(@sql,len(@sql)-10);

exec sp_executesql @sql;


-- remove null transaction ids

delete from dbo.sales
where transaction_id is null;


-- check missing customer information

select *
from dbo.sales
where customer_name is null
or customer_age is null
or gender is null;


-- fix missing customer information

update dbo.sales
set
customer_name='Mahika Saini',
customer_age=35,
gender='Male'
where transaction_id='TXN432798';


-- fix missing customer ids

update sales
set customer_id='CUST9494'
where transaction_id='TXN977900';

update sales
set customer_id='CUST1401'
where transaction_id='TXN985663';


-- standardize gender

select distinct gender
from sales;

update sales
set gender='M'
where gender='male';

update sales
set gender='F'
where gender='Female';


-- standardize payment mode

select distinct payment_mode
from sales;

update sales
set payment_mode='Credit Card'
where payment_mode='cc';


-- check status

select distinct status
from sales;


-- top 5 delivered products

select top 5 product_name, sum(quantity) as total_quantity_sold
from sales
where status='delivered'
group by product_name
order by total_quantity_sold desc;


-- top 5 cancelled products

select top 5 product_name, count(*) as total_cancelled
from sales
where status='cancelled'
group by product_name
order by total_cancelled desc;


-- sales by time of day

select 
case
when datepart(hour,time_of_purchase) between 0 and 5 then 'NIGHT'
when datepart(hour,time_of_purchase) between 6 and 11 then 'MORNING'
when datepart(hour,time_of_purchase) between 12 and 17 then 'AFTERNOON'
when datepart(hour,time_of_purchase) between 18 and 23 then 'EVENING'
end as time_of_day,
count(*) as total_orders
from sales
group by
case
when datepart(hour,time_of_purchase) between 0 and 5 then 'NIGHT'
when datepart(hour,time_of_purchase) between 6 and 11 then 'MORNING'
when datepart(hour,time_of_purchase) between 12 and 17 then 'AFTERNOON'
when datepart(hour,time_of_purchase) between 18 and 23 then 'EVENING'
end
order by total_orders desc;


-- top 5 customers by spending

select top 5 customer_name,
format(sum(price*quantity),'c0','en-IN') as total_spend
from sales
group by customer_name
order by sum(price*quantity) desc;


-- top 5 product categories by revenue

select top 5 product_category,
format(sum(price*quantity),'c0','en-IN') as revenue
from sales
group by product_category
order by sum(price*quantity) desc;


-- cancellation percentage by category

select product_category,
format(count(case when status='cancelled' then 1 end)*100.0/count(*),'N3')+' %' as cancelled_percent
from sales
group by product_category
order by cancelled_percent desc;


-- return percentage by category

select product_category,
format(count(case when status='returned' then 1 end)*100.0/count(*),'N3')+' %' as returned_percent
from sales
group by product_category
order by returned_percent desc;


-- payment mode analysis

select payment_mode,count(payment_mode) as total_count
from sales
group by payment_mode
order by total_count desc;


-- customer age range

select min(customer_age),max(customer_age)
from sales;


-- sales by customer age group

select 
case 
when customer_age between 18 and 25 then '18-25'
when customer_age between 26 and 35 then '26-35'
when customer_age between 36 and 50 then '36-50'
else '51+'
end as customer_age,
format(sum(price*quantity),'C0','en-IN') as total_purchase
from sales
group by case 
when customer_age between 18 and 25 then '18-25'
when customer_age between 26 and 35 then '26-35'
when customer_age between 36 and 50 then '36-50'
else '51+'
end
order by total_purchase desc;


-- monthly sales analysis

select
format(try_convert(date,purchase_date,103),'yyyy-MM') as month_year,
sum(price*quantity) as total_sales,
sum(quantity) as total_quantity
from sales
group by format(try_convert(date,purchase_date,103),'yyyy-MM')
order by month_year;


-- overall project kpis

select
count(*) as total_transactions,
sum(quantity) as total_quantity_sold,
sum(price*quantity) as total_revenue,
avg(price) as average_product_price,
count(distinct customer_id) as unique_customers,
count(distinct product_id) as unique_products
from dbo.sales;


-- product category analysis

select product_category,
sum(quantity) as total_totalquantity,
sum(price*quantity) as total_revenue
from sales
group by product_category
order by total_revenue desc;


-- top 10 products by revenue

select top 10 product_name,
sum(price*quantity) as total_revenue,
sum(quantity) as total_quantity
from sales
group by product_name
order by total_revenue desc;


-- payment mode revenue

select payment_mode,
count(*) as total_transactions,
sum(price*quantity) as total_revenue
from sales
group by payment_mode
order by total_revenue desc;


-- gender analysis

select gender,
count(*) as total_transactions,
sum(quantity) as total_quantity,
sum(price*quantity) as total_revenue
from sales
group by gender
order by total_quantity desc;


-- status analysis

select status,
count(*) as total_transactions,
sum(price*quantity) as total_revenue
from sales
group by status
order by total_revenue desc;


-- average order value

select avg(price*quantity) as avg_order_value
from sales;


-- top 10 customers

select top 10 customer_id,customer_name,
nchar(8377)+format(sum(price*quantity),'#,##0.00') as total_spent,
count(*) as total_transactions
from sales
group by customer_name,customer_id
order by sum(price*quantity) desc;


-- age group analysis

select 
case 
when customer_age between 18 and 25 then '18-25'
when customer_age between 26 and 35 then '26-35'
when customer_age between 36 and 50 then '36-50'
else '51+'
end as age_group,
count(*) as total_transactions,
sum(quantity) as total_quantity,
nchar(8377)+format(sum(price*quantity),'#,##0.00') as total_purchase
from sales
group by 
case 
when customer_age between 18 and 25 then '18-25'
when customer_age between 26 and 35 then '26-35'
when customer_age between 36 and 50 then '36-50'
else '51+'
end
order by total_purchase desc;


-- category and status analysis

select
product_category,
status,
count(*) as total_transactions,
sum(quantity) as total_quantity
from dbo.sales
group by product_category,status
order by product_category,total_transactions desc;