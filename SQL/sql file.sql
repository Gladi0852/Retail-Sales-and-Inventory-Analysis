

select count(*) from fact_sales;	--51290
select count(*) from fact_inventory;	--73100

select * from fact_sales where order_id is null or customer_id is null or product_id is null;	--no null
select * from fact_inventory where product_id is null or store_id is null;	--no null

select order_id, product_id, count(*) from fact_sales group by order_id, product_id having count(*) > 1; --38 duplicate rows
select date,store_id,product_id, count(*) from fact_inventory group by date,store_id,product_id having count(*) > 1; --no duplicate

select order_id,customer_id,product_id from fact_sales where sales < 0 or profit < 0 or quantity < 0; --many -ve in profit column

--delete duplicate
with fact_sales_duplicate as (
select *,ctid, row_number() over(partition by order_id,product_id) as rn from fact_sales
)
delete from fact_sales where ctid in (select ctid from fact_sales_duplicate where rn > 1);

--same work, shorter code but previous is best at industry level, ctid is unique physical row identifier in PostgreSQL
--delete from fact_sales where ctid not in (SELECT MIN(ctid) FROM fact_sales GROUP BY order_id, product_id)

--total sales
select sum(sales) as total_sales from fact_sales;

--total_profit
select round(sum(profit),2) as total_profit from fact_sales;

--inventory stocks and sold units
select sum(inventory_level) as total_stocks, sum(units_sold) as total_sold_units from fact_inventory;

--monthly sales trend
select to_char(order_date,'YYYY-MM') as year_month, round(sum(sales),0) from fact_sales group by year_month order by year_month desc;

--top n products by sales
with top_products as (
select p.product_name,sum(s.sales) as total_sales, dense_rank() over(order by sum(s.sales) desc) as ranking from fact_sales s join products p 
on s.product_id = p.product_id group by p.product_name
)
select product_name,total_sales from top_products where ranking <= 10;

--top n customer by sales
with top_customer as (
select c.customer_name,sum(s.sales) as total_sales, dense_rank() over(order by sum(s.sales) desc) as ranking from fact_sales s join customer c 
on s.customer_id = c.customer_id group by c.customer_name
)
select customer_name,total_sales from top_customer where ranking <= 10;

--sales by category
select p.category, sum(s.sales) as total_sales from fact_sales s join products p on s.product_id = p.product_id group by p.category;

--profit by category
select p.category, round(sum(s.profit),2) as total_profit from fact_sales s join products p on s.product_id = p.product_id group by p.category;

--loss-making products
select p.product_name, round(sum(s.profit),2) as total_profit from fact_sales s join products p 
on s.product_id = p.product_id group by p.product_name having sum(s.profit) < 0 order by total_profit;

--dead stock products (no dead stock means no products that didn't sold, so we found low selling products that sold less than 50% of inventory)
select product_id, sum(inventory_level) as stock_left, sum(units_sold) as total_sold from fact_inventory 
group by product_id having sum(units_sold) < (50*sum(inventory_level))/100;

--inventory turnover month wise (null if used to avoid error, if avg returns 0 then to escape division error used it)
select product_id, to_char(date,'YYYY-MM') as year_month, round(sum(units_sold) / nullif(avg(inventory_level),0),2) as inventory_turnover 
from fact_inventory group by product_id, year_month order by inventory_turnover desc;

--region wise revenue
select region, sum(sales) as revenue from fact_sales group by region order by revenue desc;

--city wise sales lowest 3 
select city, sum(sales) as revenue from fact_sales group by city order by revenue limit 3;

-- most used ship mode
select ship_mode, count(*) as used_times from fact_sales group by ship_mode order by used_times desc;

--highest discounted products
select p.product_name, s.discount as highest_discount from fact_sales s join products p on s.product_id = p.product_id 
where s.discount = (select max(discount) from fact_sales);

--high sales, low profit products
select p.product_name, sum(s.sales) as total_sales, round(sum(s.profit),2) as total_profit from fact_sales s join products p
on s.product_id = p.product_id group by p.product_name having
sum(s.sales) > avg(s.sales) and sum(s.profit) < avg(s.profit) ORDER BY total_sales DESC;

--year over year sales growth
with year_wise_sales as (
select extract(year from order_date) as order_year, sum(sales) as total_sales from fact_sales group by order_year
)
select order_year, total_sales as current_year_sale, 
coalesce (
lag(total_sales) over (order by order_year)::text , 'No Prev Record'	--lag returning a numeric value and message is text, so we need same type of data type
) as prev_year_sale
from year_wise_sales;

-- profit margin by category
select p.category, round((round(sum(s.profit),2) / sum(s.sales) ) * 100 , 2) as "profit_margin(%)"
from fact_sales s join products p on s.product_id = p.product_id group by p.category

--most buys segment
select c.segment, count(*) as total_order, sum(s.sales) as total_sale
from customer c join fact_sales s on c.customer_id = s.customer_id group by c.segment order by total_order desc;

--repeat vs one-time customer
with customer_repetetion_count as (
select customer_id, count(*) as total_order from fact_sales group by customer_id
)
select 
	count(case when total_order = 1 then 1 end) as one_time_customer,
	count(case when total_order > 1 then 1 end) as repeated_customer
from customer_repetetion_count;

--average order value per customer
select c.customer_name, round(avg(s.sales),2) as avg_order_value from fact_sales s join customer c 
on s.customer_id = c.customer_id group by c.customer_name order by avg_order_value desc;

--customer contribution percentage
select c.customer_name, round((sum(s.sales) / (select sum(sales) from fact_sales)) * 100,2) as "contribution %" from fact_sales s join customer c 
on s.customer_id = c.customer_id group by c.customer_name order by "contribution %" desc;

--customers with frequent orders
with date_gap as (
select c.customer_name, s.order_date, s.order_date - lag(s.order_date) over(partition by c.customer_name order by s.order_date) as gap_days
from fact_sales s join customer c on s.customer_id = c.customer_id
)
select customer_name, round(avg(gap_days),2) as avg_gap_days_between_orders from date_gap where gap_days is not null group by customer_name 
order by avg_gap_days_between_orders;

--low stocks products
select p.product_id, sum(i.inventory_level) - sum(i.units_sold) as total_stock from fact_inventory i join inventory_products p on i.product_id = p.product_id 
group by p.product_id order by total_stock;

--most unit sold by stores
select store_id, sum(units_sold) as sold_units from fact_inventory group by store_id order by sold_units desc;

--total sales
select sum(sales) as total_sales from fact_sales;

--total profit
select sum(profit) as total_profit from fact_sales;

--profit-margin %
select round((sum(profit) / sum(sales)) * 100,2) as "profit_margin %" from fact_sales;

--avg order value
select round(avg(sales),2) as avg_order_value from fact_sales;

--inventory turnover
select round(sum(units_sold)::numeric / sum(inventory_level) * 100,2) as "inventory_turnover %" from fact_inventory;

--repeat customer rate 
with repeated_customers as (
select customer_id from fact_sales group by customer_id having count(*) > 1
)
select round(count(customer_id)::numeric / (select count(distinct customer_id) from fact_sales)*100,2) as "repeat customer rate %" from repeated_customers

--month growth rate
with monthly_sales as(
select to_char(order_date,'YYYY-MM') as year_month, sum(sales) as total_sale from fact_sales group by year_month
)
select year_month,total_sale as current_month_sale, lag(total_sale) over(order by year_month) as prev_month_sale,
round(((total_sale - lag(total_sale) over(order by year_month)) / lag(total_sale) over(order by year_month)) * 100,2) as monthlygrowth
from monthly_sales




